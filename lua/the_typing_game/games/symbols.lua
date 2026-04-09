local Symbols = {}

Symbols.state = {
  active = false,
  duration = 60,
  start_time = nil,
  timer = nil,
  buffer = nil,
  window = nil,
  current_index = 1,
  correct = 0,
  incorrect = 0,
  target = "",
  typed = "",
}

Symbols.symbols = {
  "{", "}", "[", "]", "(", ")", "<", ">",
  "!", "?", "@", "#", "$", "%", "^", "&",
  "*", "|", "\\", "/", "+", "=", "-", "_",
  '"', "'", ":", ";", ",", ".", "`", "~",
}

Symbols.sequences = {
  "{}", "[]", "()", "<>", "!=", "==", "=>", "->",
  "&&", "||", "++", "--", "**", "//", "/*", "*/",
  "<<", ">>", "+=", "-=", "*=", "/=",
  "{{", "}}", "[[", "]]", "((",
  "{}", "[]", "()", "<>", "!=", "==",
}

function Symbols.start(duration)
  duration = tonumber(duration) or 60

  Symbols.state = {
    active = true,
    duration = duration,
    start_time = vim.fn.localtime(),
    timer = nil,
    buffer = nil,
    window = nil,
    current_index = 1,
    correct = 0,
    incorrect = 0,
    target = "",
    typed = "",
  }

  Symbols.generate_target()
  Symbols.create_buffer()
  Symbols.start_timer()
end

function Symbols.generate_target()
  local seq = Symbols.sequences[math.random(1, #Symbols.sequences)]
  Symbols.state.target = seq
  Symbols.state.typed = ""
  Symbols.state.current_index = 1
end

function Symbols.create_buffer()
  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "                 SYMBOLS",
    "            Duration: " .. Symbols.state.duration .. "s",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "  Type the symbols below:",
    "",
    "  ┌─────────────────────────────────────────┐",
    "  │                                         │",
    "  │     " .. Symbols.state.target .. "                              │",
    "  │     " .. Symbols.state.typed .. string.rep(" ", #Symbols.state.target - #Symbols.state.typed) .. "                              │",
    "  │                                         │",
    "  └─────────────────────────────────────────┘",
    "",
    "  Correct: " .. Symbols.state.correct .. "  Incorrect: " .. Symbols.state.incorrect,
    "",
    "  Press q to quit",
    "",
  }

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_set_option_value("buflisted", false, { buf = buf })
  vim.api.nvim_set_option_value("modifiable", false, { buf = buf })

  vim.api.nvim_buf_set_keymap(buf, "n", "q", ":TypingGameSymbolsQuit<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "<Esc>", ":TypingGameSymbolsQuit<CR>", { noremap = true })

  vim.api.nvim_create_user_command("TypingGameSymbolsQuit", function()
    Symbols.quit()
  end, {})

  local width = 55
  local height = #lines
  local opts = {
    relative = "editor",
    width = width,
    height = height,
    col = (vim.o.columns - width) / 2,
    row = (vim.o.lines - height) / 2,
    style = "minimal",
    border = "rounded",
  }

  Symbols.state.window = vim.api.nvim_open_win(buf, true, opts)
  vim.cmd("startinsert!")
end

function Symbols.on_char(char)
  if not Symbols.state.active then
    return
  end

  local expected = Symbols.state.target:sub(Symbols.state.current_index, Symbols.state.current_index)

  if char == expected then
    Symbols.state.typed = Symbols.state.typed .. char
    Symbols.state.current_index = Symbols.state.current_index + 1
    Symbols.state.correct = Symbols.state.correct + 1

    if Symbols.state.current_index > #Symbols.state.target then
      Symbols.generate_target()
    end
  else
    Symbols.state.incorrect = Symbols.state.incorrect + 1
  end

  Symbols.create_buffer()
end

function Symbols.start_timer()
  Symbols.state.timer = vim.defer_fn(function()
    Symbols.finish()
  end, Symbols.state.duration * 1000)
end

function Symbols.finish()
  local duration = vim.fn.localtime() - Symbols.state.start_time
  Symbols.state.active = false

  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "                    RESULTS",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "  Duration:    " .. duration .. "s",
    "  Correct:     " .. Symbols.state.correct,
    "  Incorrect:   " .. Symbols.state.incorrect,
    "  Accuracy:    " .. string.format("%.1f%%", (Symbols.state.correct / (Symbols.state.correct + Symbols.state.incorrect)) * 100),
    "  Total CPM:   " .. math.floor(Symbols.state.correct / (duration / 60)),
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "  Press any key to close...",
    "",
  }

  vim.api.nvim_buf_set_lines(Symbols.state.buffer, 0, -1, false, lines)
  vim.api.nvim_set_option_value("modifiable", false, { buf = Symbols.state.buffer })
end

function Symbols.quit()
  Symbols.state.active = false

  if Symbols.state.timer then
    vim.fn.timer_stop(Symbols.state.timer)
  end

  if Symbols.state.window and vim.api.nvim_win_is_valid(Symbols.state.window) then
    vim.api.nvim_win_close(Symbols.state.window, true)
  end

  if Symbols.state.buffer and vim.api.nvim_buf_is_valid(Symbols.state.buffer) then
    vim.api.nvim_buf_delete(Symbols.state.buffer, { force = true })
  end

  vim.cmd("stopinsert!")
end

return Symbols
