-- The focus pattern matches the window class, which can differ from the executable.
o.rebind("SUPER + SHIFT + O", "Obsidian", { launch = "obsidian", focus = "^md\\.obsidian\\.Obsidian$" })
o.rebind("SUPER + SHIFT + G", "WhatsApp", { launch = "whatsapp-linux-desktop", focus = "^WhatsApp Desktop$" })
o.rebind("SUPER + SHIFT + H", "Telegram", { launch = "Telegram", focus = "^org\\.telegram\\.desktop$" })
o.rebind("SUPER + SHIFT + A", "ChatGPT", { launch = "chatgpt", focus = "^Chatgpt$" })
o.rebind("SUPER + SHIFT + E", "Thunderbird", { launch = "thunderbird", focus = "^thunderbird$" })
o.rebind("SUPER + SHIFT + V", "VSCodium", { launch = "codium", focus = "^codium$" })
o.rebind("SUPER + SHIFT + L", "LocalSend", { launch = "localsend", focus = "^LocalSend$" })

-- Set these to the profile names shown by Firefox on your machine.
local personal = "Personal"
local work = "Work"
local function firefox(profile, private)
	return { launch = "firefox -P " .. o.shell_quote(profile) .. (private and " --private-window" or "") }
end

o.rebind("SUPER + SHIFT + B", "Firefox Personal", firefox(personal))
o.rebind("SUPER + SHIFT + RETURN", "Firefox Work", firefox(work))
o.rebind("SUPER + SHIFT + ALT + B", "Firefox Personal (private)", firefox(personal, true))
