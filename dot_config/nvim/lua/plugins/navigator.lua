-- ctrl+h/j/k/l moves between nvim splits and the panes around nvim.
--
-- In tmux, vim-tmux-navigator does both. In Rex (outside tmux), move between
-- nvim's splits first and hand over to Rex at nvim's edge. Rex's `navigate`
-- action focuses the next pane, or steps into the tab bar when there is none
-- to the left. In Rex the pane keys are alt+cmd+h/j/k/l, which Rex turns into
-- these ctrl keys while nvim is in the foreground; see ~/.config/rex/init.lua.
local function navigate(wincmd, direction, tmux_command)
  return function()
    if vim.env.TMUX or not vim.env.REX_BLOCK then
      vim.cmd(tmux_command)
      return
    end
    local window = vim.api.nvim_get_current_win()
    vim.cmd.wincmd(wincmd)
    if vim.api.nvim_get_current_win() == window then
      vim.system({ "rex", "do", "navigate", "direction=" .. direction, "from_vim=true" })
    end
  end
end

return {
  "christoomey/vim-tmux-navigator",
  init = function()
    -- The plugin's own maps would replace the ones below when it loads.
    vim.g.tmux_navigator_no_mappings = 1
  end,
  cmd = {
    "TmuxNavigateLeft",
    "TmuxNavigateDown",
    "TmuxNavigateUp",
    "TmuxNavigateRight",
    "TmuxNavigatePrevious",
    "TmuxNavigatorProcessList",
  },
  keys = {
    { "<c-h>", navigate("h", "left", "TmuxNavigateLeft") },
    { "<c-j>", navigate("j", "down", "TmuxNavigateDown") },
    { "<c-k>", navigate("k", "up", "TmuxNavigateUp") },
    { "<c-l>", navigate("l", "right", "TmuxNavigateRight") },
    { "<c-\\>", "<cmd><C-U>TmuxNavigatePrevious<cr>" },
  },
}
