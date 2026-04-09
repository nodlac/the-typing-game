local VimMotions = {}

VimMotions.state = {
  active = false,
  difficulty = "medium",
  targets = {},
  current_target = 1,
  start_time = nil,
  correct = 0,
  incorrect = 0,
  buffer = nil,
  window = nil,
}

function VimMotions.start(difficulty)
  difficulty = difficulty or "medium"

  VimMotions.state = {
    active = true,
    difficulty = difficulty,
    targets = {},
    current_target = 1,
    start_time = vim.fn.localtime(),
    correct = 0,
    incorrect = 0,
    buffer = nil,
    window = nil,
  }

  VimMotions.generate_targets()
  VimMotions.create_buffer()
end

function VimMotions.generate_targets()
  local motions = {
    { text = "f", chars = { "a", "e", "i", "o", "u", "s", "t" } },
    { text = "F", chars = { "a", "e", "i", "o", "u", "s", "t" } },
    { text = "t", chars = { "a", "e", "i", "o", "u", "s", "t" } },
    { text = "T", chars = { "a", "e", "i", "o", "u", "s", "t" } },
    { text = "w", chars = {} },
    { text = "W", chars = {} },
    { text = "e", chars = {} },
    { text = "E", chars = {} },
    { text = "b", chars = {} },
    { text = "B", chars = {} },
  }

  local counts = { "", "2", "3", "4", "5" }
  local line = "The quick brown fox jumps over the lazy dog."

  for i = 1, 10 do
    local motion = motions[math.random(1, #motions)]
    local target = {
      motion = motion.text,
      line = line,
      count = counts[math.random(1, #counts)],
    }

    if motion.chars and #motion.chars > 0 then
      target.char = motion.chars[math.random(1, #motion.chars)]
    end

    table.insert(VimMotions.state.targets, target)
  end
end

function VimMotions.create_buffer()
  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "               VIM MOTIONS",
    "            Difficulty: " .. VimMotions.state.difficulty,
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
  }

  for i, target in ipairs(VimMotions.state.targets) do
    local cmd = target.motion
    if target.count ~= "" then
      cmd = target.count .. target.motion
    end
    if target.char then
      cmd = cmd .. target.char
    end
    table.insert(lines, string.format("  [%d] %s → %s", i, cmd, target.line))
  end

  table.insert(lines, "")
  table.insert(lines, "  Correct: " .. VimMotions.state.correct .. "  Incorrect: " .. VimMotions.state.incorrect)
  table.insert(lines, "")
  table.insert(lines, "  Execute the motion to the target character")
  table.insert(lines, "  Press q to quit")

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_set_option_value("buflisted", false, { buf = buf })
  vim.api.nvim_set_option_value("modifiable", false, { buf = buf })

  vim.api.nvim_buf_set_keymap(buf, "n", "q", ":TypingGameVimMotionsQuit<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "<Esc>", ":TypingGameVimMotionsQuit<CR>", { noremap = true })

  vim.api.nvim_create_user_command("TypingGameVimMotionsQuit", function()
    VimMotions.quit()
  end, {})

  local width = 55
  local height = #lines + 5
  local opts = {
    relative = "editor",
    width = width,
    height = height,
    col = (vim.o.columns - width) / 2,
    row = (vim.o.lines - height) / 2,
    style = "minimal",
    border = "rounded",
  }

  VimMotions.state.window = vim.api.nvim_open_win(buf, true, opts)
end

function VimMotions.quit()
  VimMotions.state.active = false

  if VimMotions.state.window and vim.api.nvim_win_is_valid(VimMotions.state.window) then
    vim.api.nvim_win_close(VimMotions.state.window, true)
  end

  if VimMotions.state.buffer and vim.api.nvim_buf_is_valid(VimMotions.state.buffer) then
    vim.api.nvim_buf_delete(VimMotions.state.buffer, { force = true })
  end
end

return VimMotions
