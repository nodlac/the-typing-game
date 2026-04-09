local Runner = {}

Runner.state = {
  active = false,
  language = nil,
  duration = 60,
  start_time = nil,
  timer = nil,
  buffer = nil,
  window = nil,
  reference_lines = {},
  current_pos = 1,
  mode = "overlay",
  expected_chars = 0,
  typed_chars = 0,
  correct_chars = 0,
  deleted_chars = 0,
  start_line = 1,
}

function Runner.start(language, duration, mode)
  Runner.state = {
    active = true,
    language = language or "typescript",
    duration = duration or 60,
    start_time = vim.fn.localtime(),
    timer = nil,
    buffer = nil,
    window = nil,
    reference_lines = {},
    current_pos = 1,
    mode = mode or "overlay",
    expected_chars = 0,
    typed_chars = 0,
    correct_chars = 0,
    deleted_chars = 0,
    start_line = 1,
  }

  local samples = require("the_typing_game.code_samples.loader")
  Runner.state.reference_lines = samples.get_sample(language)

  if not Runner.state.reference_lines or #Runner.state.reference_lines == 0 then
    vim.api.nvim_echo({ { "Error: No sample found for language: " .. language, "ErrorMsg" } }, true, {})
    return
  end

  Runner.state.start_line = samples.get_logical_start(Runner.state.reference_lines)

  local start_idx = Runner.state.start_line
  Runner.state.reference_lines = vim.list_slice(Runner.state.reference_lines, start_idx)

  Runner.state.expected_chars = 0
  for _, line in ipairs(Runner.state.reference_lines) do
    Runner.state.expected_chars = Runner.state.expected_chars + #line
  end

  Runner.create_buffer()
  Runner.start_timer()

  vim.api.nvim_exec_autocmds("User", { pattern = "TypingGameTestStart" })
end

function Runner.create_buffer()
  local lines = Runner.format_lines()

  Runner.state.buffer = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(Runner.state.buffer, 0, -1, false, lines)
  vim.api.nvim_set_option_value("buflisted", false, { buf = Runner.state.buffer })
  vim.api.nvim_set_option_value("modifiable", false, { buf = Runner.state.buffer })
  vim.api.nvim_set_option_value("filetype", "the-typing-game", { buf = Runner.state.buffer })

  Runner.apply_highlights()

  local width = math.min(vim.o.columns - 10, 100)
  local height = math.min(#lines + 4, vim.o.lines - 10)

  local opts = {
    relative = "editor",
    width = width,
    height = height,
    col = (vim.o.columns - width) / 2,
    row = (vim.o.lines - height) / 2,
    style = "minimal",
    border = "rounded",
  }

  Runner.state.window = vim.api.nvim_open_win(Runner.state.buffer, true, opts)

  vim.api.nvim_set_option_value("winhl", "Normal:Normal", { win = Runner.state.window })
  vim.api.nvim_set_option_value("scrolloff", 0, { win = Runner.state.window })
  vim.api.nvim_set_option_value("sidescrolloff", 0, { win = Runner.state.window })

  vim.api.nvim_buf_set_keymap(Runner.state.buffer, "n", "q", ":TypingGameTestQuit<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(Runner.state.buffer, "n", "<Esc>", ":TypingGameTestQuit<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(Runner.state.buffer, "n", "<C-c>", ":TypingGameTestQuit<CR>", { noremap = true })

  vim.api.nvim_create_user_command("TypingGameTestQuit", function()
    Runner.quit(true)
  end, {})

  vim.cmd("startinsert!")
end

function Runner.format_lines()
  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "  " .. Runner.state.language:upper() .. " TYPING TEST - " .. Runner.state.duration .. "s",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
  }

  for i, line in ipairs(Runner.state.reference_lines) do
    lines[#lines + 1] = string.format("%3d │ %s", i, line)
  end

  lines[#lines + 1] = ""
  lines[#lines + 1] = "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  lines[#lines + 1] = "  Type the code above. Press <Esc> or q to quit."
  lines[#lines + 1] = "  Timer starts on first keypress."

  return lines
end

function Runner.apply_highlights()
  local ns_id = vim.api.nvim_create_namespace("TheTypingGameTest")

  local line_offset = 5
  for i, line in ipairs(Runner.state.reference_lines) do
    local line_nr = line_offset + i - 1

    vim.api.nvim_buf_set_extmark(Runner.state.buffer, ns_id, line_nr, 0, {
      end_col = 0,
      hl_group = "Comment",
      hl_eol = true,
    })

    local col = 6
    for j = 1, #line do
      local char = line:sub(j, j)
      vim.api.nvim_buf_set_extmark(Runner.state.buffer, ns_id, line_nr, col, {
        end_col = col + 1,
        hl_group = "Normal",
      })
      col = col + 1
    end
  end
end

function Runner.start_timer()
  Runner.state.timer = vim.defer_fn(function()
    Runner.finish()
  end, Runner.state.duration * 1000)
end

function Runner.quit(save)
  if not Runner.state.active then
    return
  end

  Runner.state.active = false

  if Runner.state.timer then
    vim.fn.timer_stop(Runner.state.timer)
    Runner.state.timer = nil
  end

  if Runner.state.window and vim.api.nvim_win_is_valid(Runner.state.window) then
    vim.api.nvim_win_close(Runner.state.window, true)
    Runner.state.window = nil
  end

  if Runner.state.buffer and vim.api.nvim_buf_is_valid(Runner.state.buffer) then
    vim.api.nvim_buf_delete(Runner.state.buffer, { force = true })
    Runner.state.buffer = nil
  end

  vim.cmd("stopinsert!")

  if save then
    Runner.show_results()
  end
end

function Runner.finish()
  Runner.quit(true)
end

function Runner.show_results()
  local duration = vim.fn.localtime() - Runner.state.start_time
  local minutes = duration / 60
  local net_chars = Runner.state.typed_chars - Runner.state.deleted_chars
  local cpm = minutes > 0 and (net_chars / minutes) or 0
  local wpm = cpm / 5
  local accuracy = Runner.state.expected_chars > 0
    and ((Runner.state.correct_chars / Runner.state.expected_chars) * 100)
    or 100

  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "                    RESULTS",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "  Duration:        " .. duration .. "s",
    "  Characters:      " .. Runner.state.typed_chars .. " typed, " .. Runner.state.deleted_chars .. " deleted",
    "  Net Output:      " .. net_chars .. " chars",
    "  Expected:        " .. Runner.state.expected_chars .. " chars",
    "",
    "  CPM:             " .. string.format("%.2f", cpm),
    "  WPM:             " .. string.format("%.2f", wpm),
    "  Accuracy:        " .. string.format("%.2f%%", accuracy),
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "  Press any key to close...",
    "",
  }

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_set_option_value("buflisted", false, { buf = buf })
  vim.api.nvim_set_option_value("modifiable", false, { buf = buf })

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

  local win = vim.api.nvim_open_win(buf, true, opts)

  vim.fn.cursor(height - 1, 1)

  vim.wait(1000 * 60, function()
    return not Runner.state.active or not vim.api.nvim_win_is_valid(win)
  end, 100, false)

  if vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_win_close(win, true)
  end
  if vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_buf_delete(buf, { force = true })
  end

  Runner.save_to_leaderboard({
    mode = "test",
    language = Runner.state.language,
    score = cpm,
    duration = duration,
    accuracy = accuracy,
    keystrokes = Runner.state.typed_chars,
    deleted = Runner.state.deleted_chars,
  })
end

function Runner.save_to_leaderboard(entry)
  if not require("the_typing_game.utils.config").get("enable_leaderboard") then
    return
  end

  local signature = Runner.generate_signature(entry)
  entry.signature = signature
  entry.timestamp = vim.fn.strftime("%Y-%m-%d %H:%M:%S")

  local storage = require("the_typing_game.storage.json")
  storage.save_leaderboard_entry(entry)
end

function Runner.generate_signature(entry)
  local data = string.format(
    "%s:%s:%s:%s:%s:%s",
    entry.mode,
    entry.language,
    entry.score,
    entry.duration,
    entry.timestamp,
    vim.fn.localtime()
  )

  local hash = vim.fn.shellescape(data)
  return vim.fn.hash64(hash)
end

return Runner
