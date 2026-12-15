-- Rex configuration. Reload with `rex config reload`, inspect with `rex keymap`.
--
-- Theme: Tokyo Night Moon lives in themes/tokyonight-moon. The app stores the
-- selected theme, so this file only adds a command that imports and selects it.
--
-- Navigation at a glance (h/j/k/l everywhere, one modifier per level):
--   alt+cmd       h/j/k/l   move between panes, and nvim splits
--   alt+cmd       h         at the left edge: step into the tab bar, where
--                           alt+cmd+j / k change tab and alt+cmd+l steps back
--   shift+cmd     h/l       previous / next tab
--   shift+cmd     k/j       previous / next session
--   ctrl+cmd      h/j/k/l   resize the focused pane
--   cmd           h/j/k/l   split left / down / up / right
--   cmd+1..9, alt+cmd+[ and ] are Rex defaults: go to tab, and jump back /
--   forward through recently focused panes.
--   ctrl+h/j/k/l are left alone, so ctrl+l still clears the terminal.

local TERMINAL = "com.superlogical.terminal"

-- Theme. Run "Use Tokyo Night Moon Theme" from the command palette
-- (shift+cmd+p) once per machine to import the palette and select it.
local config_home = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")

rex.action({
  name = "theme_tokyonight_moon",
  title = "Use Tokyo Night Moon Theme",
  category = "Theme",
  keywords = "tokyonight tokyo night moon colors palette",
  run = function()
    rex.client.queue("client.theme.import", {
      path = config_home .. "/rex/themes/tokyonight-moon",
    })
    -- The import fills the dark theme slot, which Rex only shows in dark
    -- appearance. Stay dark even when macOS is in light mode.
    rex.client.queue("client.setting.interface.appearance.scheme", { value = "dark" })
  end,
})

-- Splits. cmd+k replaces Rex's default, the session picker, which stays in
-- the command palette as "Change Session…". cmd+h is also macOS's Hide.
rex.bind("cmd+h", "pane.split", { direction = "left" })
rex.bind("cmd+l", "pane.split", { direction = "right" })
rex.bind("cmd+j", "pane.split", { direction = "down" })
rex.bind("cmd+k", "pane.split", { direction = "up" })

-- Pane focus, shared with nvim like vim-tmux-navigator.
--
-- While nvim is in the foreground it gets ctrl+h/j/k/l instead, which moves
-- between its own splits and hands back to Rex at its edge (see
-- nvim/lua/plugins/navigator.lua). Otherwise Rex moves focus itself. With no
-- pane to the left, alt+cmd+h steps into the tab bar (see Tab bar).
local function in_vim()
  local process = rex.block.call(TERMINAL, "process", {})
  local foreground = process and process.foreground
  if not foreground then
    return false
  end
  local name = (foreground.argv0 or foreground.name or ""):match("[^/]*$")
  return name == "nvim" or name == "vim" or name == "vi" or name == "view"
    or name == "nvimdiff" or name == "vimdiff"
end

-- Moves focus to the pane in a direction and returns whether there was one.
local function focus_pane(direction)
  local before = rex.session.view({})
  local after = rex.session.focus_direction({ direction = direction, wrap = false })
  -- The revision only goes up when focus moved.
  return before ~= nil and after ~= nil and after.revision ~= before.revision
end

-- The control characters nvim reads as ctrl+h, j, k and l.
local VIM_KEYS = { left = "\8", down = "\10", up = "\11", right = "\12" }

-- Bound to keys below, and run by nvim at the edge of its splits as
-- `rex do navigate direction=left from_vim=true`.
rex.action({
  name = "navigate",
  title = "Focus Pane or Tab Bar",
  category = "Navigation",
  args = { direction = "string", from_vim = "boolean?" },
  run = function(_, args)
    if not args.from_vim and in_vim() then
      rex.block.call(TERMINAL, "write", { data = VIM_KEYS[args.direction] })
    elseif not focus_pane(args.direction) and args.direction == "left" then
      rex.client.queue("client.mode.enter", { name = "tabs" })
    end
  end,
})

rex.bind("alt+cmd+h", "navigate", { direction = "left" })
rex.bind("alt+cmd+j", "navigate", { direction = "down" })
rex.bind("alt+cmd+k", "navigate", { direction = "up" })
rex.bind("alt+cmd+l", "navigate", { direction = "right" })

-- Tab bar. A mode that stands in for keyboard focus in the tab bar on the
-- left: alt+cmd+h from the leftmost pane enters it, alt+cmd+j / k (or j / k)
-- change tab, and alt+cmd+l, l, enter or escape go back to the pane. It is
-- exclusive, so nothing is typed into the terminal while it is active.
rex.mode("tabs", { exclusive = true })
rex.bind("tabs/alt+cmd+j", "client.tab.next")
rex.bind("tabs/alt+cmd+k", "client.tab.previous")
rex.bind("tabs/j", "client.tab.next")
rex.bind("tabs/k", "client.tab.previous")
rex.bind("tabs/alt+cmd+l", "client.mode.exit")
rex.bind("tabs/l", "client.mode.exit")
rex.bind("tabs/enter", "client.mode.exit")

-- Tabs
rex.bind("shift+cmd+h", "client.tab.previous")
rex.bind("shift+cmd+l", "client.tab.next")

-- Sessions
rex.bind("shift+cmd+k", "session.previous")
rex.bind("shift+cmd+j", "session.next")

-- Resize
rex.bind("ctrl+cmd+h", "pane.resize", { direction = "left" })
rex.bind("ctrl+cmd+j", "pane.resize", { direction = "down" })
rex.bind("ctrl+cmd+k", "pane.resize", { direction = "up" })
rex.bind("ctrl+cmd+l", "pane.resize", { direction = "right" })

-- Scrolling
rex.bind("cmd+up", "client.scroll.top")
rex.bind("cmd+down", "client.scroll.bottom")
