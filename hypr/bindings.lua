-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Add a new binding.
-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- Change an existing binding by unbinding it first, then binding the key again.
-- This example changes SUPER+SPACE from the launcher to the Omarchy root menu.
-- hl.unbind("SUPER + SPACE")
-- o.bind("SUPER + SPACE", "Omarchy menu", "omarchy-menu toggle root")

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + SHIFT + S", nil, "omarchy-capture-screenshot")
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, "omarchy-shell shell toggle omarchy.emojis")

hl.unbind("SUPER + SHIFT + E")
o.bind("SUPER + SHIFT + E", "Gmail", { webapp = "https://gmail.com" })

hl.unbind("SUPER + SHIFT + ALT + E")
o.bind("SUPER + SHIFT + ALT + E", "New email", { webapp = "https://mail.google.com/mail/u/0/#inbox?compose=new" })

hl.unbind("SUPER + SHIFT + C")
o.bind("SUPER + SHIFT + C", "Google Calendar", { webapp = "https://calendar.google.com", focus = true })

hl.unbind("SUPER + SHIFT + A")
o.bind("SUPER + SHIFT + A", "Claude", { webapp = "https://claude.ai" })

hl.unbind("SUPER + SHIFT + ALT + A")
o.bind("SUPER + SHIFT + ALT + A", "Grok Bot", "grok-bot")

o.bind("SUPER + SHIFT + ALT + RETURN", "Browser (private)", { omarchy = "browser --private" })

hl.unbind("SUPER + SHIFT + G")
o.bind("SUPER + SHIFT + G", "GitHub", { webapp = "https://github.com" })

o.bind("SUPER + SHIFT + V", "Vercel", { webapp = "https://vercel.com" })

o.bind("SUPER + SHIFT + L", "Linear", { webapp = "https://linear.app" })

-- Swap with Omarchy's default (was: Super+Ctrl+A → Audio).
o.rebind("SUPER + CTRL + A", "Agent usage panel", "omarchy-shell shell toggle omarchy.agents")
o.bind("SUPER + CTRL + ALT + A", "Audio", { panel = "omarchy.audio" })
hl.unbind("SUPER + SHIFT + P")
hl.unbind("SUPER + SHIFT + W")
hl.unbind("SUPER + SHIFT + B")
hl.unbind("SUPER + SHIFT + ALT + B")
hl.unbind("SUPER + SHIFT + CTRL + G")
hl.unbind("SUPER + SHIFT + ALT + G")

-- Split workspaces across monitors: SUPER+1-4 go to the external monitor and
-- SUPER+5-8 to the laptop panel (shown there as its workspaces 1-4). With only
-- one screen connected, the keys keep Omarchy's per-monitor behavior.
local function is_internal(monitor)
  return monitor.name:match("^eDP") or monitor.name:match("^LVDS") or monitor.name:match("^DSI")
end

-- Monitor name and slot for workspace key n, or nil without a laptop+external pair.
local function split_target(n)
  local laptop, external
  for _, monitor in ipairs(hl.get_monitors()) do
    if is_internal(monitor) then
      laptop = laptop or monitor
    else
      external = external or monitor
    end
  end
  if not (laptop and external) then
    return nil, n
  end
  if n <= 4 then
    return external.name, n
  end
  return laptop.name, n - 4
end

local function split_focus(n)
  return function()
    local name, slot = split_target(n)
    o.workspaces.focus(slot, name)()
  end
end

local function split_move_window(n, follow)
  return function()
    local name, slot = split_target(n)
    if not name then
      return o.workspaces.move_window(slot, follow)()
    end

    local window = hl.get_active_window()
    local home = hl.get_active_monitor()
    if not window or not home then
      return
    end

    -- Focus the target first so a new workspace is created on the right monitor.
    o.workspaces.focus(slot, name)()
    local target = hl.get_active_workspace()
    hl.dispatch(hl.dsp.window.move({ workspace = tostring(target.id), follow = follow, window = "address:" .. window.address }))
    if not follow then
      hl.dispatch(hl.dsp.focus({ monitor = home.name }))
    end
  end
end

for n = 1, 8 do
  local key = "code:" .. tostring(n + 9)
  o.rebind("SUPER + " .. key, "Switch to workspace " .. n, split_focus(n))
  o.rebind("SUPER + SHIFT + " .. key, "Move window to workspace " .. n, split_move_window(n, true))
  o.rebind("SUPER + SHIFT + ALT + " .. key, "Move window silently to workspace " .. n, split_move_window(n, false))
end
