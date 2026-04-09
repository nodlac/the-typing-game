local Menu = {}

function Menu.open()
  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "          THE TYPING GAME",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "  [1] Start Typing Test",
    "  [2] Start Gauntlet",
    "  [3] View Dashboard",
    "  [4] View Leaderboard",
    "  [5] Quick Stats",
    "  [6] Games",
    "  [7] Configuration",
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "  Press number or use :TypingGame <command>",
    "",
  }

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

  vim.api.nvim_buf_set_keymap(buf, "n", "1", ":TypingGame test<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "2", ":TypingGame gauntlet<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "3", ":TypingGame dashboard<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "4", ":TypingGame leaderboard<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "5", ":TypingGame stats<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "6", ":echo 'Use :TypingGame game <name>'<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "7", ":TypingGame config<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "q", ":bd<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "<Esc>", ":bd<CR>", { noremap = true })

  vim.api.nvim_set_option_value("buflisted", false, { buf = buf })
  vim.api.nvim_set_option_value("modifiable", false, { buf = buf })

  local width = 50
  local height = 25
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
  vim.api.nvim_set_option_value("winhl", "Normal:Normal", { win = win })
end

return Menu
