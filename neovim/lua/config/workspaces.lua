-- Named sessions. Buffer contents still belong to files and are never stored here.
local M = { busy = false, active = nil }
local base = vim.fn.stdpath("state") .. "/workspaces"
local registry = base .. "/registry.json"
local function session(id)
  return base .. "/" .. id .. ".vim"
end
local function report(err)
  vim.notify(tostring(err), vim.log.levels.ERROR, { title = "Workspaces" })
end
local function read()
  if vim.fn.filereadable(registry) == 0 then
    return {}
  end
  return vim.json.decode(table.concat(vim.fn.readfile(registry), "\n"))
end
local function write(records)
  vim.fn.mkdir(base, "p")
  local tmp = registry .. "." .. vim.fn.getpid() .. ".tmp"
  vim.fn.writefile({ vim.json.encode(records) }, tmp)
  assert(vim.uv.fs_rename(tmp, registry))
end
function M.list()
  local records = read()
  local items = {}
  for id, entry in pairs(records) do
    entry.id = id
    items[#items + 1] = entry
  end
  table.sort(items, function(a, b)
    return a.name .. a.root < b.name .. b.root
  end)
  return items
end
local function tree_state()
  local trees = {}
  for i, tab in ipairs(vim.api.nvim_list_tabpages()) do
    local state = package.loaded["neo-tree.sources.manager"]
      and require("neo-tree.sources.manager").get_state("filesystem", tab)
    trees[i] = {
      dir = state and state.path or vim.fn.getcwd(-1, i),
      open = state ~= nil and state.winid ~= nil and vim.api.nvim_win_is_valid(state.winid),
    }
  end
  return trees
end
function M.save()
  if not M.active then
    return true
  end
  local options = vim.o.sessionoptions
  local ok, err = pcall(function()
    local records = read()
    -- An externally deleted record must not be resurrected on exit.
    if not records[M.active] then
      M.active = nil
      return
    end
    local entry = records[M.active]
    entry.trees = tree_state()
    vim.fn.mkdir(base, "p")
    vim.o.sessionoptions = "buffers,curdir,tabpages,winsize,folds"
    local tmp = session(M.active) .. "." .. vim.fn.getpid() .. ".tmp"
    vim.cmd("mksession! " .. vim.fn.fnameescape(tmp))
    assert(vim.uv.fs_rename(tmp, session(M.active)))
    write(records)
  end)
  vim.o.sessionoptions = options
  if not ok then
    report(err)
  end
  return ok
end
local function modified()
  return vim.tbl_filter(function(buf)
    return vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].modified
  end, vim.api.nvim_list_bufs())
end
local function save_all(callback)
  local bufs = modified()
  local function save_next(i)
    local buf = bufs[i]
    if not buf then
      if #modified() == 0 then
        callback()
      else
        report("Some buffers still have unsaved edits; staying in the workspace")
      end
      return
    end
    local function save(path)
      local ok, err = pcall(function()
        vim.api.nvim_buf_call(buf, function()
          if path then
            vim.cmd("write " .. vim.fn.fnameescape(vim.fn.expand(path)))
          else
            vim.cmd("write")
          end
        end)
        assert(not vim.bo[buf].modified, "Buffer was not saved")
      end)
      if ok then
        save_next(i + 1)
      else
        report(err)
      end
    end
    if vim.api.nvim_buf_get_name(buf) == "" then
      vim.ui.input({ prompt = "Save unnamed buffer as: ", completion = "file" }, function(path)
        if path and vim.trim(path) ~= "" then
          save(path)
        end
      end)
    else
      save()
    end
  end
  save_next(1)
end
local function protect(callback)
  if #modified() == 0 then
    callback()
    return
  end
  vim.ui.select({ "Save", "Discard", "Cancel" }, { prompt = "Unsaved edits: " }, function(choice)
    if choice == "Discard" then
      callback()
    elseif choice == "Save" then
      save_all(callback)
    end
  end)
end
local function reset()
  if package.loaded["neo-tree.command"] then
    for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
      vim.api.nvim_set_current_tabpage(tab)
      require("neo-tree.command").execute({ action = "close" })
    end
  end
  vim.cmd("silent! tabonly!")
  vim.cmd("silent! only!")
  vim.cmd("enew!")
  local keep = vim.api.nvim_get_current_buf()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if buf ~= keep then
      vim.api.nvim_buf_delete(buf, { force = true })
    end
  end
end
local function transition(callback)
  if M.busy then
    return
  end
  M.busy = true
  local ok, err = xpcall(callback, debug.traceback)
  -- Keep the guard set through scheduled buffer and session callbacks.
  vim.schedule(function()
    M.busy = false
  end)
  if not ok then
    report(err)
  end
end
-- Leaving always preserves the workspace layout; saving files is optional.
function M.leave(save_files)
  if M.busy then
    return
  end
  local id = M.active
  local entry = id and read()[id]
  if not entry then
    vim.notify("No active workspace", vim.log.levels.INFO, { title = "Workspaces" })
    return
  end
  local action = save_files and "Save all and leave" or "Discard edits and leave"
  vim.ui.select({ "Cancel", action }, {
    prompt = action .. " workspace '" .. entry.name .. "'?",
  }, function(choice)
    if choice ~= action or M.active ~= id or M.busy then
      return
    end
    local function leave()
      if M.active ~= id or M.busy or not M.save() then
        return
      end
      transition(function()
        reset()
        M.active = nil
        Snacks.dashboard({ win = vim.api.nvim_get_current_win() })
      end)
    end
    if save_files then
      save_all(leave)
    else
      leave()
    end
  end)
end
local function restore_trees(entry)
  local current = vim.api.nvim_get_current_tabpage()
  for i, tab in ipairs(vim.api.nvim_list_tabpages()) do
    local tree = (entry.trees or {})[i] or { dir = entry.root, open = false }
    local dir = vim.fn.isdirectory(tree.dir) == 1 and tree.dir or entry.root
    vim.api.nvim_set_current_tabpage(tab)
    require("neo-tree").ensure_config()
    local state = require("neo-tree.sources.manager").get_state("filesystem", tab)
    state.path = dir
    if tree.open then
      require("neo-tree.command").execute({ action = "show", source = "filesystem", dir = dir })
    end
  end
  vim.api.nvim_set_current_tabpage(current)
end
function M.open(id)
  local entry = read()[id]
  if not entry or id == M.active or M.busy then
    return
  end
  if vim.fn.isdirectory(entry.root) == 0 or vim.fn.filereadable(session(id)) == 0 then
    report("Workspace folder or session is missing: " .. entry.name)
    return
  end
  protect(function()
    if not M.save() then
      return
    end
    transition(function()
      reset()
      M.active = nil
      vim.cmd("cd " .. vim.fn.fnameescape(entry.root))
      vim.cmd("source " .. vim.fn.fnameescape(session(id)))
      M.active = id
      restore_trees(entry)
    end)
  end)
end
function M.create(root, name)
  root = vim.uv.fs_realpath(vim.fn.expand(root))
  name = vim.trim(name or "")
  if not root or vim.fn.isdirectory(root) == 0 or name == "" then
    report("Choose an existing folder and a nonempty name")
    return
  end
  local id = vim.fn.sha256(root .. "\n" .. name)
  if read()[id] then
    report("That workspace name already exists in this folder")
    return
  end
  protect(function()
    if not M.save() then
      return
    end
    transition(function()
      local records = read()
      assert(not records[id], "That workspace already exists")
      records[id] = { name = name, root = root, trees = { { dir = root, open = true } } }
      write(records)
      reset()
      vim.cmd("cd " .. vim.fn.fnameescape(root))
      M.active = id
      restore_trees(records[id])
      M.save()
    end)
  end)
end
function M.delete(id)
  id = id or M.active
  local entry = id and read()[id]
  if not entry then
    return
  end
  vim.ui.select({ "Cancel", "Delete" }, { prompt = "Delete workspace '" .. entry.name .. "'?" }, function(choice)
    if choice ~= "Delete" then
      return
    end
    local function remove()
      transition(function()
        local records = read()
        records[id] = nil
        write(records)
        if vim.fn.filereadable(session(id)) == 1 then
          assert(vim.fn.delete(session(id)) == 0, "Could not delete workspace session")
        end
        if M.active == id then
          M.active = nil
          reset()
          Snacks.dashboard({ win = vim.api.nvim_get_current_win() })
        end
      end)
    end
    if M.active == id then
      protect(remove)
    else
      remove()
    end
  end)
end
function M.pick()
  local items = {}
  for _, entry in ipairs(M.list()) do
    items[#items + 1] = {
      text = entry.name
        .. "  "
        .. vim.fn.fnamemodify(entry.root, ":~")
        .. (entry.id == M.active and "  [active]" or ""),
      id = entry.id,
    }
  end
  Snacks.picker({
    title = "Workspaces",
    focus = "list",
    items = items,
    format = "text",
    layout = { preset = "select" },
    confirm = function(picker, item)
      picker:close()
      if item then
        vim.schedule(function()
          M.open(item.id)
        end)
      end
    end,
    actions = {
      delete_workspace = function(picker, item)
        if item then
          picker:close()
          vim.schedule(function()
            M.delete(item.id)
          end)
        end
      end,
    },
    win = {
      input = { keys = { ["<C-x>"] = { "delete_workspace", mode = { "n", "i" } } } },
      list = { keys = { ["<C-x>"] = "delete_workspace" } },
    },
  })
end
function M.new(root)
  if vim.fn.executable("yazi") == 0 then
    report("Yazi is not installed")
    return
  end
  if M.folder_picker and vim.api.nvim_win_is_valid(M.folder_picker) then
    vim.api.nvim_set_current_win(M.folder_picker)
    vim.cmd("startinsert")
    return
  end
  root = root or vim.fn.getcwd()
  local cwd_file = vim.fn.tempname()
  local buf = vim.api.nvim_create_buf(false, true)
  local width = math.max(1, math.floor(vim.o.columns * 0.85))
  local height = math.max(1, math.floor((vim.o.lines - vim.o.cmdheight) * 0.8))
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    col = math.floor((vim.o.columns - width) / 2),
    row = math.floor((vim.o.lines - vim.o.cmdheight - height) / 2),
    style = "minimal",
    border = "rounded",
    title = " New Workspace · q: choose current folder · Shift-q: cancel ",
    title_pos = "center",
  })
  M.folder_picker = win
  vim.bo[buf].bufhidden = "wipe"
  local finished = false
  local job
  local function cleanup()
    finished = true
    M.folder_picker = nil
    if vim.api.nvim_get_current_buf() == buf then
      vim.cmd("stopinsert")
    end
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
    if vim.api.nvim_buf_is_valid(buf) then
      vim.api.nvim_buf_delete(buf, { force = true })
    end
    vim.fn.delete(cwd_file)
  end
  vim.api.nvim_create_autocmd("WinClosed", {
    pattern = tostring(win),
    once = true,
    callback = function()
      if not finished then
        finished = true
        M.folder_picker = nil
        if job and job > 0 then
          vim.fn.jobstop(job)
        end
        vim.fn.delete(cwd_file)
      end
    end,
  })
  job = vim.fn.jobstart({ "yazi", "--cwd-file", cwd_file, root }, {
    term = true,
    on_exit = function(_, code)
      vim.schedule(function()
        if finished then
          vim.fn.delete(cwd_file)
          return
        end
        local dir = vim.fn.filereadable(cwd_file) == 1 and vim.fn.readfile(cwd_file)[1] or nil
        cleanup()
        if code ~= 0 then
          report("Yazi exited with code " .. code)
        elseif dir and vim.fn.isdirectory(dir) == 1 then
          vim.ui.input({ prompt = "Workspace name: ", default = vim.fs.basename(dir) }, function(name)
            if name then
              M.create(dir, name)
            end
          end)
        end
      end)
    end,
  })
  if job <= 0 then
    cleanup()
    report("Could not start Yazi")
    return
  end
  vim.cmd("startinsert")
end
function M.setup()
  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = vim.api.nvim_create_augroup("named_workspaces", { clear = true }),
    callback = function()
      if not M.busy then
        M.save()
      end
    end,
  })
end
return M
