local Runner = {}

Runner.state = {
  active = false,
  language = nil,
  duration = 60,
  start_time = nil,
  timer = nil,
  ref_buffer = nil,
  type_buffer = nil,
  use_vertical = true,
}

function Runner.start(language, duration, mode)
  language = language or "typescript"
  duration = duration or 60

  -- Check mode: "vertical" or "horizontal"
  Runner.state = {
    active = true,
    language = language,
    duration = duration,
    start_time = vim.fn.localtime(),
    timer = nil,
    ref_buffer = nil,
    type_buffer = nil,
    use_vertical = (mode ~= "horizontal"),
  }

  local samples = require("the_typing_game.code_samples.loader")
  local all_lines = samples.get_sample(language)

  if not all_lines or #all_lines == 0 then
    vim.api.nvim_echo({ { "Error: No sample found for language: " .. language, "ErrorMsg" } }, true, {})
    return
  end

  local start_line = samples.get_logical_start(all_lines)
  local ref_lines = vim.list_slice(all_lines, start_line)

  Runner.state.expected_chars = 0
  for _, line in ipairs(ref_lines) do
    Runner.state.expected_chars = Runner.state.expected_chars + #line
  end

  Runner.create_split_windows(ref_lines)
  Runner.setup_events()
  Runner.start_timer()

  vim.api.nvim_exec_autocmds("User", { pattern = "TypingGameTestStart" })
end

function Runner.create_split_windows(ref_lines)
  -- Save original window
  local orig_win = vim.api.nvim_get_current_win()
  Runner.state.orig_win = orig_win

  if Runner.state.use_vertical then
    vim.cmd("50vsplit new")
  else
    vim.cmd("split new")
  end

  local ref_win = vim.api.nvim_get_current_win()

  Runner.state.ref_buffer = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_lines(Runner.state.ref_buffer, 0, -1, false, ref_lines)
  vim.api.nvim_set_option_value("buflisted", false, { buf = Runner.state.ref_buffer })
  vim.api.nvim_set_option_value("modifiable", false, { buf = Runner.state.ref_buffer })
  vim.api.nvim_set_option_value("filetype", Runner.state.language, { buf = Runner.state.ref_buffer })
  vim.api.nvim_set_option_value("scrollbind", true, { win = ref_win })

  if Runner.state.use_vertical then
    vim.cmd("wincmd h")  -- move to left window
  else
    vim.cmd("wincmd j")
  end

  vim.cmd("enew")

  Runner.state.type_buffer = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_lines(Runner.state.type_buffer, 0, -1, false, {})
  vim.api.nvim_set_option_value("buflisted", false, { buf = Runner.state.type_buffer })
  vim.api.nvim_set_option_value("modifiable", true, { buf = Runner.state.type_buffer })
  vim.api.nvim_set_option_value("filetype", Runner.state.language, { buf = Runner.state.type_buffer })

  local type_win = vim.api.nvim_get_current_win()
  vim.api.nvim_set_option_value("scrollbind", true, { win = type_win })

  -- Set up scroll sync between windows
  Runner.setup_scroll_sync()

  -- Add title to reference window
  vim.api.nvim_win_set_var(ref_win, "typing_game_title", 1)
  vim.api.nvim_buf_set_name(ref_buffer, "[Reference] " .. Runner.state.language:upper())

  vim.cmd("startinsert!")

  vim.api.nvim_create_user_command("TypingGameTestQuit", function()
    Runner.quit(true)
  end, {})

  Runner.add_quit_keymaps()
  Runner.add_window_title()
end

function Runner.add_window_title()
  -- Add header line to reference buffer
  local ref_lines = vim.api.nvim_buf_get_lines(Runner.state.ref_buffer, 0, -1, false)
  local header = {
    "━━━━━━━━━���━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "  TYPE THIS CODE (reference) - " .. Runner.state.language:upper(),
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
  }

  for i = #header, 1, -1 do
    table.insert(ref_lines, 1, header[i])
  end

  vim.api.nvim_buf_set_lines(Runner.state.ref_buffer, 0, -1, false, ref_lines)
  vim.api.nvim_set_option_value("modifiable", false, { buf = Runner.state.ref_buffer })

  -- Add header to typing buffer
  local type_lines = vim.api.nvim_buf_get_lines(Runner.state.type_buffer, 0, -1, false)
  local type_header = {
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "  TYPE HERE - " .. Runner.state.language:upper() .. " - " .. Runner.state.duration .. "s",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
  }

  for i = #type_header, 1, -1 do
    table.insert(type_lines, 1, type_header[i])
  end

  vim.api.nvim_buf_set_lines(Runner.state.type_buffer, 0, -1, false, type_lines)
end

function Runner.setup_scroll_sync()
  Runner.state.scroll_augroup = vim.api.nvim_create_augroup("TypingGameScrollSync", { clear = true })

  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_create_autocmd("WinScrolled", {
        group = Runner.state.scroll_augroup,
        callback = function(opts)
          if not Runner.state.active then
            return
          end
          local winids = vim.api.nvim_list_wins()
          for _, w in ipairs(winids) do
            if w ~= opts.window and vim.api.nvim_win_is_valid(w) then
              local scroll_row = vim.fn.winline(w)
              pcall(vim.api.nvim_win_set_cursor, w, { scroll_row, 0 })
            end
          end
        end,
      })
    end
  end
end

function Runner.add_quit_keymaps()
  -- Use vim.keymap.set which supports buffer option properly
  vim.keymap.set("n", "q", ":TypingGameTestQuit<CR>", { noremap = true, buffer = Runner.state.type_buffer })
  vim.keymap.set("n", "<Esc>", ":TypingGameTestQuit<CR>", { noremap = true, buffer = Runner.state.type_buffer })
  vim.keymap.set("n", "<C-c>", ":TypingGameTestQuit<CR>", { noremap = true, buffer = Runner.state.type_buffer })
  vim.keymap.set("i", "<Esc>", "<Esc>:TypingGameTestQuit<CR>", { noremap = true, buffer = Runner.state.type_buffer })
  vim.keymap.set("i", "<C-c>", "<Esc>:TypingGameTestQuit<CR>", { noremap = true, buffer = Runner.state.type_buffer })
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

  if Runner.state.scroll_augroup then
    vim.api.nvim_del_augroup_by_id(Runner.state.scroll_augroup)
    Runner.state.scroll_augroup = nil
  end

  if Runner.state.augroup then
    vim.api.nvim_del_augroup_by_id(Runner.state.augroup)
    Runner.state.augroup = nil
  end

  vim.cmd("stopinsert!")

  -- Close the test windows and return to original
  local wins = vim.api.nvim_list_wins()
  for _, win in ipairs(wins) do
    if vim.api.nvim_win_is_valid(win) then
      local buf = vim.api.nvim_win_get_buf(win)
      if buf == Runner.state.ref_buffer or buf == Runner.state.type_buffer then
        vim.api.nvim_win_close(win, true)
      end
    end
  end

  -- Delete buffers
  if Runner.state.ref_buffer and vim.api.nvim_buf_is_valid(Runner.state.ref_buffer) then
    vim.api.nvim_buf_delete(Runner.state.ref_buffer, { force = true })
  end
  if Runner.state.type_buffer and vim.api.nvim_buf_is_valid(Runner.state.type_buffer) then
    vim.api.nvim_buf_delete(Runner.state.type_buffer, { force = true })
  end

  if Runner.state.orig_win and vim.api.nvim_win_is_valid(Runner.state.orig_win) then
    vim.api.nvim_set_current_win(Runner.state.orig_win)
  end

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
    "  Duration:      " .. duration .. "s",
    "  Characters:    " .. Runner.state.typed_chars .. " typed",
    "  Expected:      " .. Runner.state.expected_chars .. " chars",
    "",
    "  CPM:           " .. string.format("%.2f", cpm),
    "  WPM:           " .. string.format("%.2f", wpm),
    "  Accuracy:      " .. string.format("%.1f%%", accuracy),
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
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