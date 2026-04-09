local ConfigUI = {}

function ConfigUI.open()
  local config = require("the_typing_game.utils.config")
  local current = config.get()

  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "              CONFIGURATION",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "  Privacy",
    "  ─────────────────────────────────────",
    "  privacy_mode:          " .. tostring(current.privacy_mode),
    "  encryption:            " .. tostring(current.encryption),
    "",
    "  Tracking",
    "  ─────────────────────────────────────",
    "  idle_timeout:          " .. current.idle_timeout .. "s",
    "  track_typo_patterns:  " .. tostring(current.track_typo_patterns),
    "  track_vim_efficiency: " .. tostring(current.track_vim_efficiency),
    "  show_session_stats:   " .. tostring(current.show_session_stats),
    "",
    "  Tests",
    "  ─────────────────────────────────────",
    "  default_duration:      " .. current.default_duration .. "s",
    "  default_language:     " .. current.default_language,
    "",
    "  Leaderboard",
    "  ─────────────────────────────────────",
    "  enable_leaderboard:   " .. tostring(current.enable_leaderboard),
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "  To change config, use setup() in init.lua",
    "  Press q or <Esc> to close",
    "",
  }

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_set_option_value("buflisted", false, { buf = buf })
  vim.api.nvim_set_option_value("modifiable", false, { buf = buf })

  vim.api.nvim_buf_set_keymap(buf, "n", "q", ":bd<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "<Esc>", ":bd<CR>", { noremap = true })

  local width = 55
  local height = 32
  local opts = {
    relative = "editor",
    width = width,
    height = height,
    col = (vim.o.columns - width) / 2,
    row = (vim.o.lines - height) / 2,
    style = "minimal",
    border = "rounded",
  }

  local win = vim.api.nvim_open_win(buf, true, opts)
end

return ConfigUI
