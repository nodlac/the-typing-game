local Runner = {}

Runner.state = {
  active = false,
  language = nil,
  duration = 60,
  start_time = nil,
  timer = nil,
  ref_buffer = nil,
  ref_window = nil,
  type_buffer = nil,
  type_window = nil,
  reference_lines = {},
  expected_chars = 0,
  typed_chars = 0,
  correct_chars = 0,
  deleted_chars = 0,
}

function Runner.start(language, duration, mode)
  language = language or "typescript"
  duration = duration or 60

  Runner.state = {
    active = true,
    language = language,
    duration = duration,
    start_time = vim.fn.localtime(),
    timer = nil,
    ref_buffer = nil,
    ref_window = nil,
    type_buffer = nil,
    type_window = nil,
    reference_lines = {},
    expected_chars = 0,
    typed_chars = 0,
    correct_chars = 0,
    deleted_chars = 0,
  }

  local samples = require("the_typing_game.code_samples.loader")
  local all_lines = samples.get_sample(language)

  if not all_lines or #all_lines == 0 then
    vim.api.nvim_echo({ { "Error: No sample found for language: " .. language, "ErrorMsg" } }, true, {})
    return
  end

  local start_line = samples.get_logical_start(all_lines)
  Runner.state.reference_lines = vim.list_slice(all_lines, start_line)

  Runner.state.expected_chars = 0
  for _, line in ipairs(Runner.state.reference_lines) do
    Runner.state.expected_chars = Runner.state.expected_chars + #line
  end

  Runner.create_split_windows()
  Runner.setup_events()
  Runner.start_timer()

  vim.api.nvim_exec_autocmds("User", { pattern = "TypingGameTestStart" })
end

function Runner.create_split_windows()
  local ref_lines = {}
  for i, line in ipairs(Runner.state.reference_lines) do
    ref_lines[#ref_lines + 1] = line
  end

  Runner.state.ref_buffer = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(Runner.state.ref_buffer, 0, -1, false, ref_lines)
  vim.api.nvim_set_option_value("buflisted", false, { buf = Runner.state.ref_buffer })
  vim.api.nvim_set_option_value("modifiable", false, { buf = Runner.state.ref_buffer })
  vim.api.nvim_set_option_value("filetype", Runner.state.language, { buf = Runner.state.ref_buffer })

  local type_lines = {}
  Runner.state.type_buffer = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(Runner.state.type_buffer, 0, -1, false, type_lines)
  vim.api.nvim_set_option_value("buflisted", false, { buf = Runner.state.type_buffer })
  vim.api.nvim_set_option_value("modifiable", true, { buf = Runner.state.type_buffer })
  vim.api.nvim_set_option_value("filetype", Runner.state.language, { buf = Runner.state.type_buffer })

  local win_width = math.max(60, vim.o.columns - 10)
  local win_height = math.min(#Runner.state.reference_lines + 4, vim.o.lines - 10)

  local row = math.max(0, (vim.o.lines - win_height) / 2)

  local ref_opts = {
    relative = "editor",
    width = win_width,
    height = win_height,
    col = 5,
    row = row,
    style = "minimal",
    border = "rounded",
    title = " " .. Runner.state.language:upper() .. " (reference) ",
    title_pos = "left",
  }

  Runner.state.ref_window = vim.api.nvim_open_win(Runner.state.ref_buffer, true, ref_opts)
  vim.api.nvim_set_option_value("winhl", "Normal:Normal", { win = Runner.state.ref_window })
  vim.api.nvim_set_option_value("cursorline", false, { win = Runner.state.ref_window })
  vim.api.nvim_set_option_value("scrolloff", 0, { win = Runner.state.ref_window })
  vim.api.nvim_set_option_value("sidescrolloff", 0, { win = Runner.state.ref_window })

  local type_opts = {
    relative = "editor",
    width = win_width,
    height = win_height,
    col = win_width + 15,
    row = row,
    style = "minimal",
    border = "rounded",
    title = " TYPE HERE ",
    title_pos = "left",
  }

  Runner.state.type_window = vim.api.nvim_open_win(Runner.state.type_buffer, true, type_opts)
  vim.api.nvim_set_option_value("winhl", "Normal:Normal", { win = Runner.state.type_window })
  vim.api.nvim_set_option_value("cursorline", true, { win = Runner.state.type_window })
  vim.api.nvim_set_option_value("scrolloff", 0, { win = Runner.state.type_window })
  vim.api.nvim_set_option_value("sidescrolloff", 0, { win = Runner.state.type_window })

  vim.api.nvim_set_current_win(Runner.state.type_window)
  vim.cmd("startinsert!")

  vim.api.nvim_create_user_command("TypingGameTestQuit", function()
    Runner.quit(true)
  end, {})

  Runner.add_quit_keymaps()
end

function Runner.add_quit_keymaps()
  vim.api.nvim_buf_set_keymap(Runner.state.type_buffer, "n", "q", ":TypingGameTestQuit<CR>", { noremap = true, buffer = true })
  vim.api.nvim_buf_set_keymap(Runner.state.type_buffer, "n", "<Esc>", ":TypingGameTestQuit<CR>", { noremap = true, buffer = true })
  vim.api.nvim_buf_set_keymap(Runner.state.type_buffer, "n", "<C-c>", ":TypingGameTestQuit<CR>", { noremap = true, buffer = true })
  vim.api.nvim_buf_set_keymap(Runner.state.type_buffer, "i", "<Esc>", "<Esc>:TypingGameTestQuit<CR>", { noremap = true, buffer = true })
  vim.api.nvim_buf_set_keymap(Runner.state.type_buffer, "i", "<C-c>", "<Esc>:TypingGameTestQuit<CR>", { noremap = true, buffer = true })
end

function Runner.setup_events()
  Runner.state.augroup = vim.api.nvim_create_augroup("TypingGameTest", { clear = true })

  vim.api.nvim_create_autocmd("TextChangedI", {
    group = Runner.state.augroup,
    buffer = Runner.state.type_buffer,
    callback = Runner.on_text_changed,
  })
end

function Runner.on_text_changed()
  if not Runner.state.active then
    return
  end

  local current = vim.api.nvim_buf_get_lines(Runner.state.type_buffer, 0, -1, false)
  local typed = 0
  for _, line in ipairs(current) do
    typed = typed + #line
  end

  Runner.state.typed_chars = typed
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

  if Runner.state.augroup then
    vim.api.nvim_del_augroup_by_id(Runner.state.augroup)
    Runner.state.augroup = nil
  end

  if Runner.state.ref_window and vim.api.nvim_win_is_valid(Runner.state.ref_window) then
    vim.api.nvim_win_close(Runner.state.ref_window, true)
    Runner.state.ref_window = nil
  end

  if Runner.state.type_window and vim.api.nvim_win_is_valid(Runner.state.type_window) then
    vim.api.nvim_win_close(Runner.state.type_window, true)
    Runner.state.type_window = nil
  end

  if Runner.state.ref_buffer and vim.api.nvim_buf_is_valid(Runner.state.ref_buffer) then
    vim.api.nvim_buf_delete(Runner.state.ref_buffer, { force = true })
    Runner.state.ref_buffer = nil
  end

  if Runner.state.type_buffer and vim.api.nvim_buf_is_valid(Runner.state.type_buffer) then
    vim.api.nvim_buf_delete(Runner.state.type_buffer, { force = true })
    Runner.state.type_buffer = nil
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
  local net_chars = Runner.state.typed_chars
  local cpm = minutes > 0 and (net_chars / minutes) or 0
  local wpm = cpm / 5
  local accuracy = Runner.state.expected_chars > 0
    and math.min(100, (Runner.state.typed_chars / Runner.state.expected_chars) * 100)
    or 0

  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "                    RESULTS",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "  Language:       " .. Runner.state.language:upper(),
    "  Duration:       " .. duration .. "s",
    "  Characters:     " .. Runner.state.typed_chars .. " typed",
    "  Expected:       " .. Runner.state.expected_chars .. " chars",
    "",
    "  CPM:            " .. string.format("%.2f", cpm),
    "  WPM:            " .. string.format("%.2f", wpm),
    "  Accuracy:       " .. string.format("%.1f%%", accuracy),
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

  vim.wait(3000, function()
    return false
  end)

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
    "%s:%s:%.2f:%d:%s:%d",
    entry.mode,
    entry.language,
    entry.score,
    entry.duration,
    entry.timestamp,
    vim.fn.localtime()
  )
  return vim.fn.hash64(data)
end

return Runner