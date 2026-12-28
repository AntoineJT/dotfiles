local wezterm = require 'wezterm'
local config = wezterm.config_builder()

config.color_scheme = 'Londontube (light) (terminal.sexy)'
config.colors = {
    tab_bar = {
        inactive_tab = {
            bg_color = "#f0f0f0",
            fg_color = "#000000",
        },
        active_tab = {
            bg_color = "#0f0f0f",
            fg_color = "#ffffff",
        },
    },
    -- Londontube (light) (terminal.sexy) colors
    ansi = {
        "#231f20",
        "#ee2e24",
        "#00853e",
        "#ffaa04", -- darker yellow, increase readability with my bg image
        "#009ddc",
        "#98005d",
        "#85cebc",
        "#d9d8d8",
    },
    brights = {
        "#737171",
        "#ee2e24",
        "#00853e",
        "#ffaa04", -- darker yellow, increase readability with my bg image
        "#009ddc",
        "#98005d",
        "#85cebc",
        "#ffffff",
    }
}

config.font = wezterm.font('FiraCode Nerd Font Mono')
config.font_size = 14

-- Tabs live in a background server: quitting WezTerm (Cmd+Q) and reopening it
-- brings them back, processes included. Reboots: see macOS/REBOOT.md
-- The relay is needed past about 20 tabs: without it they come back empty.
config.unix_domains = { {
    name = 'unix',
    proxy_command = { os.getenv('HOME') .. '/.local/bin/wezterm-mux-relay' },
} }
config.default_gui_startup_args = { 'connect', 'unix' }

config.window_decorations = "RESIZE"
config.hide_tab_bar_if_only_one_tab = true
config.tab_bar_at_bottom = true

-- Send composed key using left alt (ex: write a pipe)
config.send_composed_key_when_left_alt_is_pressed = true
config.send_composed_key_when_right_alt_is_pressed = false

-- Set background image
config.window_background_image = os.getenv('HOME') .. '/doom_white_terminal_bg.jpg'

config.keys = {
    {key="b", mods="OPT", action=wezterm.action.EmitEvent('toggle-background')},
    -- Desktop-style line editing (see bindings in .zshrc)
    {key="LeftArrow", mods="CMD", action=wezterm.action.SendString('\x01')},           -- line start
    {key="RightArrow", mods="CMD", action=wezterm.action.SendString('\x05')},          -- line end
    {key="LeftArrow", mods="CMD|SHIFT", action=wezterm.action.SendString('\x1b[1;2H')}, -- select to line start
    {key="RightArrow", mods="CMD|SHIFT", action=wezterm.action.SendString('\x1b[1;2F')},-- select to line end
    {key="Backspace", mods="CMD", action=wezterm.action.SendString('\x15')},           -- delete to line start
    {key="Backspace", mods="OPT", action=wezterm.action.SendString('\x17')},           -- delete previous word
    {key="z", mods="CMD", action=wezterm.action.SendString('\x1f')},                   -- undo
}

-- Toggle background configuration between
-- doom "wallpaper" & white background
local function toggle_background(window, pane)
    local overrides = window:get_config_overrides() or {}
    if overrides.window_background_opacity then
        window:set_config_overrides(nil)
    else
        overrides.window_background_image = ""
        overrides.window_background_opacity = 1
        overrides.colors = config.colors or {}
        overrides.colors.background = "white"
        window:set_config_overrides(overrides)
    end
end

wezterm.on('toggle-background', toggle_background)

return config
