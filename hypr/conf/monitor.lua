-- Monitor Layout Configuration
-- See https://wiki.hypr.land/Configuring/Basics/Monitors/

-- Load monitor layout saved by nwg-displays (writes ~/.config/hypr/monitors.lua natively)
pcall(require, "monitors")

-- Default fallback rule for any unconfigured / newly attached displays
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = "1",
})
