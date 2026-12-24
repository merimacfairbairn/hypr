-- station01 only: what the Arch/Sway desktop had and this config did not. Keys that already mean something
-- else here (f, m, s) are left alone.
if string.find(Hostname, "station") == nil then
	return
end

local mod = "SUPER + "

hl.config({
	input = {
		repeat_delay = 300,
		repeat_rate = 40,
		accel_profile = "flat",
	},
})

---- Sway muscle memory
hl.bind(mod .. "RETURN", function()
	if hl.get_windows({ class = "otter" })[1] ~= nil then
		hl.dispatch(hl.dsp.focus({ window = "class:otter" }))
	else
		hl.exec_cmd(
			"kitty --class otter --title otter-launcher -o remember_window_size=no -e sh -c 'sleep 0.05 && otter-launcher'"
		)
	end
end)
hl.bind(mod .. "e", hl.dsp.exec_cmd("kitty"))
hl.bind(mod .. "z", hl.dsp.exec_cmd("hyprlock"))
hl.bind(mod .. "left", hl.dsp.layout("move -col"))
hl.bind(mod .. "right", hl.dsp.layout("move +col"))
hl.bind(mod .. "up", hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. "down", hl.dsp.focus({ direction = "down" }))

---- Game mode by hand (nixconf modules/features/game-mode). Steam games switch it on by themselves
hl.bind(mod .. "g", hl.dsp.exec_cmd("game-mode toggle"))

---- Screenshots: copy a region, or copy it and keep the file
hl.bind(mod .. "Print", hl.dsp.exec_cmd("grimblast copy area"))
hl.bind(
	mod .. "SHIFT + Print",
	hl.dsp.exec_cmd('mkdir -p ~/Pictures/Screenshots && grimblast copysave area ~/Pictures/Screenshots/"$(date +%s)".png')
)

---- Clipboard history (clipman on Sway): pick with fzf in a small floating terminal
hl.bind(
	mod .. "v",
	hl.dsp.exec_cmd("kitty --class clipboard -e sh -c 'cliphist list | fzf --no-sort | cliphist decode | setsid wl-copy >/dev/null 2>&1'")
)
hl.window_rule({
	name = "clipboard history",
	match = { class = "^clipboard$" },
	float = true,
	center = true,
	size = { 800, 500 },
})

---- Volume keys, also while the screen is locked
local sink, source = "@DEFAULT_AUDIO_SINK@", "@DEFAULT_AUDIO_SOURCE@"
local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.5 " .. sink .. " 5%+"), held)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume " .. sink .. " 5%-"), held)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute " .. sink .. " toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute " .. source .. " toggle"), { locked = true })

---- Windows open where they did on Sway
local homes = {
	{ class = "^kitty$", workspace = "4" },
	{ class = "^zen(-beta)?$", workspace = "7" },
	{ class = "^steam$", workspace = "5" },
	{ class = "^org\\.keepassxc\\.KeePassXC$", workspace = "10" },
}
for _, home in ipairs(homes) do
	hl.window_rule({
		name = "workspace " .. home.workspace,
		match = { class = home.class },
		workspace = home.workspace,
	})
end
