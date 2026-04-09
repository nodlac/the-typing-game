local MacroChess = {}

MacroChess.state = {
  active = false,
  challenges = {},
  current = 1,
  hints_used = 0,
  stars = 0,
  start_time = nil,
  buffer = nil,
  window = nil,
}

MacroChess.challenges = {
  {
    name = "Swap Words",
    before = "hello world",
    after = "world hello",
    hints = {
      "Use a register...",
      "qqelyiwPjpq2@q",
    },
    optimal = 10,
  },
  {
    name = "Duplicate Line Below",
    before = "line one",
    after = "line one\nline one",
    hints = {
      "Copy and paste...",
      "yyyp",
    },
    optimal = 3,
  },
  {
    name = "Uppercase Word",
    before = "hello WORLD",
    after = "HELLO WORLD",
    hints = {
      "Use visual mode or gUU...",
      "gUU",
    },
    optimal = 3,
  },
  {
    name = "Delete Word",
    before = "delete this word",
    after = "delete  word",
    hints = {
      "Use a motion with delete...",
      "dw",
    },
    optimal = 2,
  },
  {
    name = "Comment Line",
    before = "code here",
    after = "// code here",
    hints = {
      "Go to start and insert...",
      "I// <Esc>",
    },
    optimal = 6,
  },
}

function MacroChess.start()
  MacroChess.state = {
    active = true,
    challenges = vim.deepcopy(MacroChess.challenges),
    current = 1,
    hints_used = 0,
    stars = 0,
    start_time = vim.fn.localtime(),
    buffer = nil,
    window = nil,
  }

  vim.fn.shuffle(MacroChess.state.challenges)
  vim.fn.randomseed(os.time())
  MacroChess.state.challenges = vim.list_slice(MacroChess.state.challenges, 1, 5)
  MacroChess.create_buffer()
end

function MacroChess.create_buffer()
  local challenge = MacroChess.state.challenges[MacroChess.state.current]

  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "              MACRO CHESS",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "  Challenge: " .. challenge.name,
    "",
    "  BEFORE: " .. challenge.before,
    "  AFTER:  " .. challenge.after,
    "",
    "  ┌─────────────────────────────────────┐",
    "  │ Find the optimal macro in N keystrokes │",
    "  │                                     │",
    "  │ Type your solution in the buffer     │",
    "  │ Press ENTER when done                │",
    "  │ Press H for hint (costs stars)       │",
    "  └─────────────────────────────────────┘",
    "",
  }

  if MacroChess.state.hints_used > 0 then
    table.insert(lines, "  HINT: " .. challenge.hints[MacroChess.state.hints_used])
  end

  table.insert(lines, "")
  table.insert(lines, "  Challenge " .. MacroChess.state.current .. "/" .. #MacroChess.state.challenges)
  table.insert(lines, "  Hints used: " .. MacroChess.state.hints_used)
  table.insert(lines, "  Stars: " .. string.rep("★", MacroChess.state.stars) .. string.rep("☆", 3 - MacroChess.state.stars))
  table.insert(lines, "")
  table.insert(lines, "  Press q to quit, h for hint")

  local buf = vim.api.nvim_create_buf(true, false)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_set_option_value("buflisted", false, { buf = buf })
  vim.api.nvim_set_option_value("filetype", "markdown", { buf = buf })

  vim.api.nvim_buf_set_keymap(buf, "n", "q", ":TypingGameMacroChessQuit<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "h", ":TypingGameMacroChessHint<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "<Esc>", ":TypingGameMacroChessQuit<CR>", { noremap = true })

  vim.api.nvim_create_user_command("TypingGameMacroChessQuit", function()
    MacroChess.quit()
  end, {})

  vim.api.nvim_create_user_command("TypingGameMacroChessHint", function()
    MacroChess.show_hint()
  end, {})

  local width = 55
  local height = #lines + 3
  local opts = {
    relative = "editor",
    width = width,
    height = height,
    col = (vim.o.columns - width) / 2,
    row = (vim.o.lines - height) / 2,
    style = "minimal",
    border = "rounded",
  }

  MacroChess.state.window = vim.api.nvim_open_win(buf, true, opts)
end

function MacroChess.show_hint()
  local challenge = MacroChess.state.challenges[MacroChess.state.current]

  if MacroChess.state.hints_used < #challenge.hints then
    MacroChess.state.hints_used = MacroChess.state.hints_used + 1
    MacroChess.create_buffer()
  end
end

function MacroChess.next()
  MacroChess.state.current = MacroChess.state.current + 1

  if MacroChess.state.current > #MacroChess.state.challenges then
    MacroChess.finish()
    return
  end

  MacroChess.state.hints_used = 0
  MacroChess.create_buffer()
end

function MacroChess.calculate_stars()
  local challenge = MacroChess.state.challenges[MacroChess.state.current]

  if MacroChess.state.hints_used == 0 then
    return 3
  elseif MacroChess.state.hints_used == 1 then
    return 2
  else
    return 1
  end
end

function MacroChess.finish()
  local duration = vim.fn.localtime() - MacroChess.state.start_time
  local total_stars = 0

  for _, challenge in ipairs(MacroChess.state.challenges) do
    total_stars = total_stars + 3
  end

  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "             MACRO CHESS COMPLETE",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "  Duration:    " .. duration .. "s",
    "  Challenges:  " .. #MacroChess.state.challenges,
    "  Stars:       " .. MacroChess.state.stars .. "/" .. total_stars,
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "  Press q to close",
    "",
  }

  vim.api.nvim_buf_set_lines(MacroChess.state.buffer, 0, -1, false, lines)
end

function MacroChess.quit()
  MacroChess.state.active = false

  if MacroChess.state.window and vim.api.nvim_win_is_valid(MacroChess.state.window) then
    vim.api.nvim_win_close(MacroChess.state.window, true)
  end

  if MacroChess.state.buffer and vim.api.nvim_buf_is_valid(MacroChess.state.buffer) then
    vim.api.nvim_buf_delete(MacroChess.state.buffer, { force = true })
  end
end

return MacroChess
