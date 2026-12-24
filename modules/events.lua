local appList = {
	"wpaperd -d",
	"quickshell",
}

local localAppList
local desktopAppList = {
	-- No password on wayvnc, so this machine only: reach it with `ssh -L 5900:localhost:5900 station01`
	"wayvnc 127.0.0.1",
	-- Locks the screen after 5 minutes (/etc/xdg/hypr/hypridle.conf, from nixconf)
	"hypridle",
	-- Clipboard history, read by SUPER + v
	"wl-paste --type text --watch cliphist store",
	"wl-paste --type image --watch cliphist store",
	-- Syncthing is a system service here (nixconf hosts/station01/state.nix); a second copy would fight over its database
}
local laptopApplist = {
	"way-edges",
	"syncthing --home=$HOME/.config/syncthing --no-browser",
}

if string.find(Hostname, "station") ~= nil then
	-- If on desktop do desktop things
	localAppList = desktopAppList
elseif string.find(Hostname, "mobile") ~= nil then
	-- If on laptop, do laptop things
	localAppList = laptopApplist
else
	-- Prevents null errors
	localAppList = { "echo placeholder" }
end

for _, command in ipairs(localAppList) do
	table.insert(appList, command)
end

-- For everything in the applist run it on startup
hl.on("hyprland.start", function()
	for _, command in ipairs(appList) do
		hl.exec_cmd(command)
	end
end)
