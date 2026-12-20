function network(raw, showDetails) {
  var fields = String(raw || "").replace(/\r?\n+$/, "").split("\t")
  if (fields[0] === "ethernet")
    return {kind: "ethernet", name: "Ethernet", strength: -1}
  if (fields[0] !== "wifi")
    return {kind: "disconnected", name: "Offline", strength: -1}

  var strength = Number(fields[2])
  return {
    kind: "wifi",
    name: showDetails && fields[1] ? fields[1] : "Wi-Fi",
    strength: fields[2] && strength >= 0 && strength <= 100 ? strength : -1
  }
}

function tasks(raw) {
  var lines = String(raw || "").split(/\r?\n/)
  var items = []
  for (var i = 0; i < lines.length; i++) {
    var separator = lines[i].indexOf("\t")
    if (separator < 0) continue
    var priority = lines[i].slice(0, separator)
    var description = lines[i].slice(separator + 1).trim()
    if (!description) continue
    items.push({priority: /^[0-9]$/.test(priority) ? Number(priority) : "–",
                description: description})
  }
  return items
}
