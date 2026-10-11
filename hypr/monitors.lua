-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

local omarchy_gdk_scale = 2
local omarchy_monitor_scale = 2

hl.env("GDK_SCALE", tostring(omarchy_gdk_scale))
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = omarchy_monitor_scale })

-- Configure a specific monitor.
hl.monitor({ output = "eDP-1", mode = "preferred", position = "304x0", scale = omarchy_monitor_scale })
hl.monitor({ output = "DP-1", mode = "2560x1440@144", position = "0x-1152", scale = 1.25 })
-- Dell U3423WE ultrawide (matched by EDID description; same port name as the other monitor)
hl.monitor({ output = "desc:Dell Inc. DELL U3423WE 1TYTMP3", mode = "3440x1440@60", position = "auto-center-up", scale = 1.25 })

-- Portrait/rotated secondary monitor (transform: 1 = 90°, 3 = 270°).
-- hl.monitor({ output = "DP-2", mode = "preferred", position = "auto", scale = 1, transform = 1 })
