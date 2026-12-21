const assert = require("node:assert/strict")
const fs = require("node:fs")
const path = require("node:path")
const test = require("node:test")
const plugin = path.resolve(process.argv[2] || path.join(__dirname, "build/io.github.maajix.spotlight"))
const entries = require(path.join(plugin, "lib/Commands.js")).commands()
const fuzzy = require(path.join(plugin, "lib/Fuzzy.js"))
const menu = fs.readFileSync("/usr/share/omarchy/default/omarchy/omarchy-menu.jsonc", "utf8")

// Only inspect the catalogue. Never invoke a power command or installer.
for (const [route, query] of Object.entries({
  system: "power options", install: "install options", "install.style": "install style",
  "install.service": "install services", "install.development": "install development",
  "install.editor": "install editors", "install.terminal": "install terminals",
  "install.browser": "install browsers", "install.ai": "install ai", "install.gaming": "install gaming"
})) {
  test(query + " opens the matching submenu", () => {
    const key = route === "system" ? "menu.power" : "menu." + route
    const hit = fuzzy.rank(entries, query, 1)[0]
    assert.equal(hit?.key, key)
    assert.equal(hit.kind, "shell")
    assert.deepEqual(hit.argv, ["omarchy", "menu", "summon", route])
    const line = menu.split("\n").find(row => row.trimStart().startsWith(JSON.stringify(route) + ":"))
    assert.ok(line, "Missing Omarchy route " + route)
    assert.doesNotMatch(line, /"(action|target)"\s*:/)
  })
}
