// Glyphs adapted from LocalSend/workspace.jsonc. Keys are normalized to
// lower-case before lookup so XWayland and native Wayland app IDs behave
// consistently.
var appIcons = {
    "kitty": "",
    "org.omarchy.agent": "",
    "org.omarchy.terminal": "",
    "org.omarchy.herdr": "",
    "onlyoffice": "󰏆",
    "libreoffice": "",
    "soffice": "",
    "libreoffice-startcenter": "",
    "libreoffice-base": "",
    "libreoffice-calc": "",
    "libreoffice-draw": "",
    "libreoffice-impress": "",
    "libreoffice-math": "",
    "libreoffice-writer": "",
    "firefox": "",
    "chromium": "",
    "chrome-calendar.google.com": "",
    "chrome-calendar.google.com__calendar-default": "",
    "org.omarchy.calendar-tui": "",
    "chrome-teams.microsoft.com": "󰊻",
    "chrome-teams.microsoft.com__-default": "󰊻",
    "chrome-canvas.nus.edu.sg": "",
    "chrome-canvas.nus.edu.sg__-default": "",
    "org.omarchy.nvim": "",
    "org.mozilla.thunderbird": "",
    "chatgpt": "󰚩",
    "chrome-chatgpt.com": "󰚩",
    "chrome-chatgpt.com__-default": "󰚩",
    "chrome-github.com": "",
    "chrome-github.com__-default": "",
    "org.localsend.localsend_app": "",
    "chrome-discord.com": "",
    "chrome-youtube.com": "󰗃",
    "chrome-app.zoom.us": "",
    "code": "󰨞",
    "codium": "",
    "azahar": "",
    "obsidian": "",
    "mousepad": "󱓧",
    "org.gnome.papers": "",
    "org.gnome.evince": "",
    "discord": "",
    "spotify": "",
    "org.telegram": "",
    "telegramdesktop": "",
    "chrome-web.whatsapp.com": "",
    "chrome-web.whatsapp.com__-default": "",
    "whatsapp desktop": "",
    "whatsapp-linux-desktop": "",
    "chrome-maps.google.com__-default": "󰍎",
    "chrome-maps.google.com": "󰍎",
    "org.kde.kdeconnect.app": "󰦉",
    "org.qbittorrent.qbittorrent": "󰘿",
    "xdg-desktop-portal-gtk": "",
    "nautilus": "",
    "yazi": "󰇥",
    "folio": "",
    "imv": "󰄄",
    "swappy": "󰄄",
    "org.gnome.fileroller": "",
    "vlc": "󰕼",
    "mpv": "󰕼",
    "blueman-manager": "",
    "pavucontrol": "󱕂",
    "nm-connection-editor": "󰐻",
    "nwg-look": "󰒓",
    "qt5ct": "󰒓",
    "qt6ct": "󰒓",
    "designer": "󰒓",
    "linguist": "󰒓",
    "assistant": "󰒓",
    "pixeltool": "󰒓",
    "qdbusviewer": "󰒓",
    "org.omarchy.btop": "󰍛",
    "typora": "",
    "omawrite": "",
    "omacalc": "",
    "omacut": "󱛿",
    "xfreerdp": "",
    "com-cburch-logisim-main": "󰣥",
    "com.cisco.secureclient.gui": "󰸝"
}

var keys = Object.keys(appIcons)
var defaultAppIcon = "󰊠"
var emptyIcon = ""

function appCandidates(toplevel) {
    if (!toplevel)
        return [];

    var ipc = toplevel.lastIpcObject || ({});
    var waylandId = toplevel.wayland ? toplevel.wayland.appId : "";
    return [ipc["class"], ipc.initialClass, waylandId];
}

function normalizedAppId(value) {
    var result = String(value || "").trim().toLowerCase();
    if (result.slice(-8) === ".desktop")
        result = result.slice(0, -8);
    return result;
}

function iconForToplevel(toplevel) {
    var candidates = appCandidates(toplevel);

    for (var i = 0; i < candidates.length; i++) {
        var candidate = normalizedAppId(candidates[i]);
        if (!candidate)
            continue;
        if (Object.prototype.hasOwnProperty.call(appIcons, candidate))
            return appIcons[candidate];
    }

    for (var i = 0; i < candidates.length; i++) {
        var candidate = normalizedAppId(candidates[i]);
        if (!candidate)
            continue;
        // Some apps prefix or suffix their desktop ID (for example a Flatpak ID).
        for (var j = 0; j < keys.length; j++) {
            var key = keys[j];
            if (candidate === key || candidate.endsWith("." + key) || key.endsWith("." + candidate) || candidate.startsWith(key + "-") || candidate.startsWith(key + "_"))
                return appIcons[key];
        }
    }

    return defaultAppIcon;
}

function workspaceIcons(workspace) {
    if (!workspace)
        return "";

    var icons = [];
    var toplevels = workspace.toplevels.values;
    for (var i = 0; i < toplevels.length; i++)
        icons.push(iconForToplevel(toplevels[i]));

    return icons.join(" ");
}

function appName(toplevel) {
    var candidates = appCandidates(toplevel);
    for (var i = 0; i < candidates.length; i++) {
        var name = String(candidates[i] || "").trim();
        if (name)
            return name;
    }
    return "Application";
}

function workspaceTooltip(workspace, number) {
    if (!workspace || workspace.toplevels.values.length === 0)
        return "Workspace " + number + " · Empty";

    var names = [];
    var toplevels = workspace.toplevels.values;
    for (var i = 0; i < toplevels.length; i++)
        names.push(appName(toplevels[i]));
    return "Workspace " + number + " · " + names.join(", ");
}
