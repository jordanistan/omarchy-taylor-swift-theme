-- Taylor Swift: The Eras Collection - optional compositor effects.
--
-- Installed to ~/.config/hypr/taylor-eras.lua and loaded by one line at the end
-- of ~/.config/hypr/hyprland.lua: require("hypr.taylor-eras").
--
-- It only does anything while a taylor-swift* theme is active, so switching to
-- any other theme gives back your own looknfeel.lua untouched.
--
-- Profile comes from ~/.config/taylor-eras/config (FX=max|balanced|performance).
-- Change it with: eras fx <profile>

local home = os.getenv("HOME")
local state = (os.getenv("XDG_STATE_HOME") ~= nil and os.getenv("XDG_STATE_HOME") ~= "")
    and os.getenv("XDG_STATE_HOME") or (home .. "/.local/state")
local config_home = (os.getenv("XDG_CONFIG_HOME") ~= nil and os.getenv("XDG_CONFIG_HOME") ~= "")
    and os.getenv("XDG_CONFIG_HOME") or (home .. "/.config")

local function read(path)
  local f = io.open(path, "r")
  if not f then return nil end
  local s = f:read("*a")
  f:close()
  return s
end

local theme_name = (read(state .. "/omarchy/current/theme.name") or ""):gsub("%s+", "")
if not theme_name:match("^taylor%-swift") then
  return
end

-- Settings ---------------------------------------------------------------
local settings = { FX = "max" }
for line in (read(config_home .. "/taylor-eras/config") or ""):gmatch("[^\n]+") do
  local k, v = line:match("^%s*([A-Z_]+)%s*=%s*\"?([%w_%-]+)\"?")
  if k then settings[k] = v end
end
local fx = (settings.FX or "max"):lower()
if fx ~= "max" and fx ~= "balanced" and fx ~= "performance" then fx = "max" end

-- Colors from the active theme ---------------------------------------------
local theme_dir = state .. "/omarchy/current/theme"
local colors = {}
for line in (read(theme_dir .. "/colors.toml") or ""):gmatch("[^\n]+") do
  local k, v = line:match('^%s*([%w_]+)%s*=%s*"#(%x%x%x%x%x%x)"')
  if k then colors[k] = v end
end
local function rgba(key, alpha, fallback)
  return "rgba(" .. (colors[key] or fallback) .. alpha .. ")"
end

-- Your own looknfeel.lua may set borders after the theme does. While an Era is
-- active, put the theme's gradient border back on top.
local theme_hypr = theme_dir .. "/hyprland.lua"
if read(theme_hypr) then
  dofile(theme_hypr)
end

-- Respect machines that render on the CPU.
if o and o.software_rendering_defaults and o.software_rendering_defaults() then
  fx = "performance"
end

-- Curves ---------------------------------------------------------------------
-- Silky ease-outs with a touch of overshoot for the "stage entrance" feel.
hl.curve("erasSilk", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.curve("erasEncore", { type = "bezier", points = { { 0.34, 1.36 }, { 0.64, 1 } } })
hl.curve("erasCurtain", { type = "bezier", points = { { 0.76, 0 }, { 0.24, 1 } } })
hl.curve("erasFade", { type = "bezier", points = { { 0.4, 0 }, { 0.2, 1 } } })
hl.curve("erasLinear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })

-- Shared look: rounded, spaced, glowing ------------------------------------
local profiles = {
  max = {
    gaps_in = 6, gaps_out = 14, border_size = 3, rounding = 14,
    blur = { enabled = true, size = 7, passes = 3, noise = 0.012, vibrancy = 0.32, contrast = 1.05, brightness = 0.85 },
    shadow = { enabled = true, range = 32, render_power = 3 },
    inactive_opacity = 0.9, dim_inactive = true, dim_strength = 0.06,
    animations = true, border_loop = true, speed = 1.0,
  },
  balanced = {
    gaps_in = 5, gaps_out = 12, border_size = 2, rounding = 12,
    blur = { enabled = true, size = 5, passes = 2, noise = 0.01, vibrancy = 0.25, contrast = 1.0, brightness = 0.85 },
    shadow = { enabled = true, range = 18, render_power = 3 },
    inactive_opacity = 0.94, dim_inactive = false, dim_strength = 0,
    animations = true, border_loop = false, speed = 0.85,
  },
  performance = {
    gaps_in = 4, gaps_out = 10, border_size = 2, rounding = 10,
    blur = { enabled = false },
    shadow = { enabled = false },
    inactive_opacity = 1.0, dim_inactive = false, dim_strength = 0,
    animations = true, border_loop = false, speed = 0.6,
  },
}
local p = profiles[fx]

local blur = { enabled = p.blur.enabled }
if p.blur.enabled then
  blur.size = p.blur.size
  blur.passes = p.blur.passes
  blur.new_optimizations = true
  blur.xray = false
  blur.noise = p.blur.noise
  blur.contrast = p.blur.contrast
  blur.brightness = p.blur.brightness
  blur.vibrancy = p.blur.vibrancy
  blur.vibrancy_darkness = 0.3
  blur.popups = true
end

local shadow = { enabled = p.shadow.enabled }
if p.shadow.enabled then
  shadow.range = p.shadow.range
  shadow.render_power = p.shadow.render_power
  -- Soft lavender/pink stage glow around the focused window.
  shadow.color = rgba("accent", "88", "BA9CF5")
  shadow.color_inactive = rgba("darker_background", "66", "08080C")
end

hl.config({
  general = {
    gaps_in = p.gaps_in,
    gaps_out = p.gaps_out,
    border_size = p.border_size,
  },
  decoration = {
    rounding = p.rounding,
    rounding_power = 2.4,
    active_opacity = 1.0,
    inactive_opacity = p.inactive_opacity,
    -- Fullscreen apps (games, video) stay completely opaque.
    fullscreen_opacity = 1.0,
    dim_inactive = p.dim_inactive,
    dim_strength = p.dim_strength,
    blur = blur,
    shadow = shadow,
  },
  animations = { enabled = p.animations },
})

-- Animations -----------------------------------------------------------------
local function s(v) return v / p.speed end

hl.animation({ leaf = "windowsIn", enabled = true, speed = s(4.2), bezier = "erasEncore", style = "popin 82%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = s(2.6), bezier = "erasCurtain", style = "popin 86%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = s(4.0), bezier = "erasSilk", style = "slide" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = s(3.0), bezier = "erasFade" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = s(2.4), bezier = "erasFade" })
hl.animation({ leaf = "fadeSwitch", enabled = true, speed = s(3.0), bezier = "erasFade" })
hl.animation({ leaf = "fadeDim", enabled = true, speed = s(4.0), bezier = "erasFade" })
hl.animation({ leaf = "layersIn", enabled = true, speed = s(3.4), bezier = "erasSilk", style = "popin 92%" })
hl.animation({ leaf = "layersOut", enabled = true, speed = s(2.2), bezier = "erasCurtain", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = s(2.6), bezier = "erasFade" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = s(2.0), bezier = "erasFade" })
-- Cinematic workspace change: a slow slide with a fade, like a set change.
hl.animation({ leaf = "workspaces", enabled = true, speed = s(5.0), bezier = "erasSilk", style = "slidefade 18%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = s(4.5), bezier = "erasSilk", style = "slidefadevert 20%" })
hl.animation({ leaf = "border", enabled = true, speed = s(6.0), bezier = "erasSilk" })
if p.border_loop then
  -- Slowly rotating gradient border, the "stage lights" sweep. It redraws the
  -- border continuously, so it only runs in MAX.
  hl.animation({ leaf = "borderangle", enabled = true, speed = 90, bezier = "erasLinear", style = "loop" })
else
  hl.animation({ leaf = "borderangle", enabled = true, speed = s(8.0), bezier = "erasSilk", style = "once" })
end

-- Frosted glass on shell surfaces (bar, launcher, notifications, OSD, menus).
if p.blur.enabled then
  hl.layer_rule({
    match = { namespace = "^(omarchy-bar|omarchy-menu|omarchy-notifications|omarchy-osd|omarchy-polkit|omarchy-clipboard|omarchy-emojis|omarchy-image-selector|omarchy-launcher)$" },
    blur = true,
    ignore_alpha = 0.25,
  })
end
