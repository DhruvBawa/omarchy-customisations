local M = {}
local pending = {}

local function python_in(dir)
  for _, name in ipairs({ ".venv", "venv" }) do
    local python = dir .. "/" .. name .. "/bin/python"
    if vim.fn.executable(python) == 1 then
      return python
    end
  end
end

local function activate(buf, python)
  if vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_get_current_buf() == buf then
    vim.api.nvim_buf_call(buf, function()
      if require("venv-selector").python() ~= python then
        require("venv-selector").activate_from_path(python, "venv")
      end
    end)
  end
end

local function setup_for_file(buf)
  if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= "" then
    return
  end

  local file = vim.api.nvim_buf_get_name(buf)
  if file == "" or not file:match("%.py$") then
    return
  end

  local dir = vim.fs.dirname(file)
  if dir:match("/%.venv/") or dir:match("/venv/") then
    return
  end

  local cwd = vim.fn.getcwd()
  local boundary = (dir == cwd or dir:sub(1, #cwd + 1) == cwd .. "/") and cwd or dir
  local project = dir
  local current = dir
  while true do
    local python = python_in(current)
    if python then
      if not vim.b[buf].venv_selector_last_python then
        activate(buf, python)
      end
      return
    end
    if vim.fn.filereadable(current .. "/pyproject.toml") == 1 then
      project = current
      break
    end
    if current == boundary then
      break
    end
    current = vim.fs.dirname(current)
  end

  if vim.fn.isdirectory(project .. "/.venv") == 1 or vim.fn.isdirectory(project .. "/venv") == 1 then
    vim.notify("Existing Python environment in " .. project .. " has no interpreter", vim.log.levels.WARN)
    return
  end
  if pending[project] or vim.fn.filewritable(project) ~= 2 then
    return
  end
  if vim.fn.executable("uv") ~= 1 then
    vim.notify("Install uv to create Python environments automatically", vim.log.levels.ERROR)
    return
  end

  pending[project] = true
  local env_dir = project .. "/.venv"
  vim.system({ "uv", "venv", env_dir }, { text = true }, function(result)
    vim.schedule(function()
      pending[project] = nil
      if result.code ~= 0 then
        vim.notify(result.stderr or "Could not create Python environment", vim.log.levels.ERROR)
        return
      end
      vim.notify("Created " .. env_dir, vim.log.levels.INFO)
      activate(buf, env_dir .. "/bin/python")
    end)
  end)
end

function M.setup()
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("auto_python_environment", { clear = true }),
    pattern = "python",
    callback = function(event)
      vim.schedule(function()
        setup_for_file(event.buf)
      end)
    end,
  })
end

return M
