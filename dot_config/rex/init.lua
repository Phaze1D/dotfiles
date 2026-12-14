-- Rex configuration. Reload with `rex config reload`, inspect with `rex keymap`.
--
-- Theme: Tokyo Night Moon lives in themes/tokyonight-moon. The app stores the
-- selected theme, so this file only adds a command that imports and selects it.
--
-- Navigation at a glance (h/j/k/l everywhere, one modifier per level):
--   ctrl          h/j/k/l   move between panes, and nvim splits
--   alt+cmd       h/j/k/l   move between panes, always
--   shift+cmd     h/l       previous / next tab
--   shift+cmd     k/j       previous / next session
--   ctrl+cmd      h/j/k/l   resize the focused pane
--   cmd+1..9, cmd+k, alt+cmd+[ and ] are Rex defaults: go to tab, pick a
--   session, and jump back / forward through recently focused panes.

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
  end,
})

-- Splits (cmd+h is macOS Hide and cmd+k is the session picker)
rex.bind("cmd+l", "pane.split", { direction = "right" })
rex.bind("cmd+j", "pane.split", { direction = "down" })

-- Pane focus
rex.bind("alt+cmd+k", "pane.focus", { direction = "up" })
rex.bind("alt+cmd+j", "pane.focus", { direction = "down" })
rex.bind("alt+cmd+l", "pane.focus", { direction = "right" })
rex.bind("alt+cmd+h", "pane.focus", { direction = "left" })

-- Pane focus shared with nvim, like vim-tmux-navigator.
--
-- While nvim is in the foreground the key goes to nvim, which moves between
-- its own splits and runs `rex focus` when it reaches its edge (see
-- nvim/lua/plugins/navigator.lua). Otherwise Rex moves focus itself. When no
-- pane lies in that direction the key goes to the program, so ctrl+l still
-- clears the screen in a pane with nothing to its right.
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

local function navigate(direction)
  return function()
    if in_vim() then
      return false
    end
    local before = rex.session.view({})
    local after = rex.session.focus_direction({ direction = direction, wrap = false })
    -- The revision only goes up when focus moved.
    return before ~= nil and after ~= nil and after.revision ~= before.revision
  end
end

rex.bind("ctrl+h", navigate("left"))
rex.bind("ctrl+j", navigate("down"))
rex.bind("ctrl+k", navigate("up"))
rex.bind("ctrl+l", navigate("right"))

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
