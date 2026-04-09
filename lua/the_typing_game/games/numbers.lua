local Numbers = {}

Numbers.state = {
  active = false,
  duration = 60,
  start_time = nil,
  timer = nil,
  buffer = nil,
  window = nil,
  current = "",
  correct = 0,
  incorrect = 0,
}

function Numbers.start(duration)
  duration = tonumber(duration) or 60

  Numbers.state = {
    active = true,
    duration = duration,
    start_time = vim.fn.localtime(),
    timer = nil,
    buffer = nil,
    window = nil,
    current = "",
    correct = 0,
    incorrect = 0,
  }

  Numbers.generate_target()
  Numbers.create_buffer()
  Numbers.start_timer()
end

function Numbers.generate_target()
  local types = { "int", "float", "hex", "bin", "sci" }
  local type = types[math.random(1, #types)]

  if type == "int" then
    local len = math.random(3, 8)
    local num = ""
    for i = 1, len do
      num = num .. tostring(math.random(0, 9))
    end
    Numbers.state.current = num
  elseif type == "float" then
    local int = math.random(1, 999)
    local dec = math.random(1, 999)
    Numbers.state.current = int .. "." .. dec
  elseif type == "hex" then
    Numbers.state.current = string.format("0x%X", math.random(0, 65535))
  elseif type == "bin" then
    Numbers.state.current = string.format("0b%s", math.random(0, 1) .. math.random(0, 1) .. math.random(0, 1) .. math.random(0, 1) .. math.random(0, 1) .. math.random(0, 1) .. math.random(0, 1) .. math.random(0, 1))
  else
    local base = math.random(1, 99)
    local exp = math.random(-5, 10)
    Numbers.state.current = string.format("%de%d", base, exp)
  end
end

function Numbers.create_buffer()
  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "                 NUMBERS",
    "            Duration: " .. Numbers.state.duration .. "s",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "  Type the number below:",
    "",
    "  ┌─────────────────────────────────────────┐",
    "  │                                         │",
    "  │            " .. Numbers.state.current .. string.rep(" ", math.max(0, 20 - #Numbers.state.current)) .. "│",
    "  │                                         │",
    "  └─────────────────────────────────────────┘",
    "",
    "  Correct: " .. Numbers.state.correct .. "  Incorrect: " .. Numbers.state.incorrect,
    "",
    "  Press q to quit",
    "",
  }

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_set_option_value("buflisted", false, { buf = buf })
  vim.api.nvim_set_option_value("modifiable", false, { buf = buf })

  vim.api.nvim_buf_set_keymap(buf, "n", "q", ":TypingGameNumbersQuit<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "<Esc>", ":TypingGameNumbersQuit<CR>", { noremap = true })

  vim.api.nvim_create_user_command("TypingGameNumbersQuit", function()
    Numbers.quit()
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

  Numbers.state.window = vim.api.nvim_open_win(buf, true, opts)
  vim.cmd("startinsert!")
end

function Numbers.on_char(char)
  if not Numbers.state.active then
    return
  end

  local expected = Numbers.state.current:sub(1, 1)

  if char == expected then
    Numbers.state.current = Numbers.state.current:sub(2)
    Numbers.state.correct = Numbers.state.correct + 1

    if #Numbers.state.current == 0 then
      Numbers.generate_target()
    end
  else
    Numbers.state.incorrect = Numbers.state.incorrect + 1
  end

  Numbers.create_buffer()
end

function Numbers.start_timer()
  Numbers.state.timer = vim.defer_fn(function()
    Numbers.finish()
  end, Numbers.state.duration * 1000)
end

function Numbers.finish()
  local duration = vim.fn.localtime() - Numbers.state.start_time
  Numbers.state.active = false

  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "                    RESULTS",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "  Duration:    " .. duration .. "s",
    "  Correct:     " .. Numbers.state.correct,
    "  Incorrect:   " .. Numbers.state.incorrect,
    "  Accuracy:    " .. string.format("%.1f%%", (Numbers.state.correct / (Numbers.state.correct + Numbers.state.incorrect)) * 100),
    "  Total CPM:   " .. math.floor(Numbers.state.correct / (duration / 60)),
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "  Press any key to close...",
    "",
  }

  vim.api.nvim_buf_set_lines(Numbers.state.buffer, 0, -1, false, lines)
  vim.api.nvim_set_option_value("modifiable", false, { buf = Numbers.state.buffer })
end

function Numbers.quit()
  Numbers.state.active = false

  if Numbers.state.timer then
    vim.fn.timer_stop(Numbers.state.timer)
  end

  if Numbers.state.window and vim.api.nvim_win_is_valid(Numbers.state.window) then
    vim.api.nvim_win_close(Numbers.state.window, true)
  end

  if Numbers.state.buffer and vim.api.nvim_buf_is_valid(Numbers.state.buffer) then
    vim.api.nvim_buf_delete(Numbers.state.buffer, { force = true })
  end

  vim.cmd("stopinsert!")
end

return Numbers
