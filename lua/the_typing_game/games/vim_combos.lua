local VimCombos = {}

VimCombos.state = {
  active = false,
  challenges = {},
  current = 1,
  start_time = nil,
  score = 0,
  buffer = nil,
  window = nil,
}

VimCombos.challenges = {
  { prompt = "Delete this line", expected_keys = 2, description = "Use dd" },
  { prompt = "Copy this line", expected_keys = 2, description = "Use yy" },
  { prompt = "Paste below", expected_keys = 1, description = "Use p" },
  { prompt = "Delete 3 lines", expected_keys = 3, description = "Use 3dd" },
  { prompt = "Copy 3 lines", expected_keys = 3, description = "Use 3yy" },
  { prompt = "Jump down 5 lines", expected_keys = 2, description = "Use 5j" },
  { prompt = "Jump up 5 lines", expected_keys = 2, description = "Use 5k" },
  { prompt = "Delete to end of line", expected_keys = 2, description = "Use d$" },
  { prompt = "Delete to start of line", expected_keys = 2, description = "Use d0" },
  { prompt = "Change word", expected_keys = 3, description = "Use ciw" },
}

function VimCombos.start()
  VimCombos.state = {
    active = true,
    challenges = vim.deepcopy(VimCombos.challenges),
    current = 1,
    start_time = vim.fn.localtime(),
    score = 0,
    buffer = nil,
    window = nil,
  }

  vim.fn.shuffle(VimCombos.state.challenges)
  VimCombos.create_buffer()
end

function VimCombos.create_buffer()
  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "               VIM COMBOS",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
  }

  for i, challenge in ipairs(VimCombos.state.challenges) do
    if i == VimCombos.state.current then
      table.insert(lines, string.format("  >>> %s", challenge.prompt))
    else
      table.insert(lines, string.format("      %s", challenge.prompt))
    end
  end

  table.insert(lines, "")
  table.insert(lines, "  Progress: " .. VimCombos.state.current .. "/" .. #VimCombos.state.challenges)
  table.insert(lines, "  Score: " .. VimCombos.state.score)
  table.insert(lines, "")
  table.insert(lines, "  Press SPACE when done, q to quit")

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_set_option_value("buflisted", false, { buf = buf })
  vim.api.nvim_set_option_value("modifiable", false, { buf = buf })

  vim.api.nvim_buf_set_keymap(buf, "n", "q", ":TypingGameVimCombosQuit<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "<Esc>", ":TypingGameVimCombosQuit<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "<Space>", ":TypingGameVimCombosNext<CR>", { noremap = true })

  vim.api.nvim_create_user_command("TypingGameVimCombosQuit", function()
    VimCombos.quit()
  end, {})

  vim.api.nvim_create_user_command("TypingGameVimCombosNext", function()
    VimCombos.next()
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

  VimCombos.state.window = vim.api.nvim_open_win(buf, true, opts)
end

function VimCombos.next()
  VimCombos.state.current = VimCombos.state.current + 1
  VimCombos.state.score = VimCombos.state.score + 10

  if VimCombos.state.current > #VimCombos.state.challenges then
    VimCombos.finish()
    return
  end

  VimCombos.create_buffer()
end

function VimCombos.finish()
  local duration = vim.fn.localtime() - VimCombos.state.start_time

  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "              CHALLENGE COMPLETE",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "  Score:    " .. VimCombos.state.score,
    "  Duration: " .. duration .. "s",
    "  Average:  " .. string.format("%.1fs per challenge", duration / #VimCombos.challenges),
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "  Press q to close",
    "",
  }

  vim.api.nvim_buf_set_lines(VimCombos.state.buffer, 0, -1, false, lines)
end

function VimCombos.quit()
  VimCombos.state.active = false

  if VimCombos.state.window and vim.api.nvim_win_is_valid(VimCombos.state.window) then
    vim.api.nvim_win_close(VimCombos.state.window, true)
  end

  if VimCombos.state.buffer and vim.api.nvim_buf_is_valid(VimCombos.state.buffer) then
    vim.api.nvim_buf_delete(VimCombos.state.buffer, { force = true })
  end
end

return VimCombos
