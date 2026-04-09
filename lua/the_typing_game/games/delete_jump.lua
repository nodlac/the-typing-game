local DeleteJump = {}

DeleteJump.state = {
  active = false,
  tier = 1,
  difficulty = "medium",
  buffer = nil,
  window = nil,
  lines = {},
  spawn_timer = nil,
  difficulty_timer = nil,
  score = 0,
  start_time = nil,
}

DeleteJump.difficulty_settings = {
  easy = { spawn_interval = 3000, rise_speed = 5000, difficulty_increase = 1.1 },
  medium = { spawn_interval = 2000, rise_speed = 4000, difficulty_increase = 1.15 },
  hard = { spawn_interval = 1000, rise_speed = 3000, difficulty_increase = 1.2 },
}

function DeleteJump.start(tier, difficulty)
  tier = tonumber(tier) or 1
  difficulty = difficulty or "medium"

  DeleteJump.state = {
    active = true,
    tier = tier,
    difficulty = difficulty,
    buffer = nil,
    window = nil,
    lines = {},
    spawn_timer = nil,
    difficulty_timer = nil,
    score = 0,
    start_time = vim.fn.localtime(),
    current_spawn_interval = DeleteJump.difficulty_settings[difficulty].spawn_interval,
  }

  DeleteJump.create_buffer()
  DeleteJump.start_spawning()
  DeleteJump.start_difficulty_increase()
end

function DeleteJump.create_buffer()
  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "            DELETE-JUMP (Tier " .. DeleteJump.state.tier .. ")",
    "            Difficulty: " .. DeleteJump.state.difficulty,
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
  }

  DeleteJump.state.buffer = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(DeleteJump.state.buffer, 0, -1, false, lines)
  vim.api.nvim_set_option_value("buflisted", false, { buf = DeleteJump.state.buffer })
  vim.api.nvim_set_option_value("modifiable", true, { buf = DeleteJump.state.buffer })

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

  DeleteJump.state.window = vim.api.nvim_open_win(DeleteJump.state.buffer, true, opts)

  vim.api.nvim_buf_set_keymap(DeleteJump.state.buffer, "n", "q", ":TypingGameGameQuit<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(DeleteJump.state.buffer, "n", "<Esc>", ":TypingGameGameQuit<CR>", { noremap = true })

  vim.api.nvim_create_user_command("TypingGameGameQuit", function()
    DeleteJump.quit()
  end, {})

  vim.cmd("startinsert!")
end

function DeleteJump.start_spawning()
  DeleteJump.spawn_line()

  DeleteJump.state.spawn_timer = vim.defer_fn(function()
    if DeleteJump.state.active then
      DeleteJump.spawn_line()
      DeleteJump.start_spawning()
    end
  end, DeleteJump.state.current_spawn_interval)
end

function DeleteJump.start_difficulty_increase()
  DeleteJump.state.difficulty_timer = vim.defer_fn(function()
    if DeleteJump.state.active then
      local settings = DeleteJump.difficulty_settings[DeleteJump.state.difficulty]
      DeleteJump.state.current_spawn_interval = math.max(500, DeleteJump.state.current_spawn_interval / settings.difficulty_increase)
      DeleteJump.start_difficulty_increase()
    end
  end, 10000)
end

function DeleteJump.spawn_line()
  if not DeleteJump.state.active then
    return
  end

  local patterns = {
    "const x = require('module');",
    "function processData(items) {",
    "return response.json();",
    "if (err) throw new Error(err);",
    "const result = await db.query(sql);",
    "for (const item of collection) {",
    "export default class Handler {",
    "import { useState } from 'react';",
    "try { await fetch(url); } catch (e) {",
    "pub async fn process(req: Request) -> Result<Response> {",
  }

  local line = patterns[math.random(1, #patterns)]
  table.insert(DeleteJump.state.lines, { text = line, age = 0 })

  DeleteJump.render()
  DeleteJump.check_game_over()
end

function DeleteJump.render()
  if not DeleteJump.state.buffer or not vim.api.nvim_buf_is_valid(DeleteJump.state.buffer) then
    return
  end

  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "            DELETE-JUMP (Tier " .. DeleteJump.state.tier .. ")",
    "            Difficulty: " .. DeleteJump.state.difficulty,
    "            Score: " .. DeleteJump.state.score,
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
  }

  for _, line_data in ipairs(DeleteJump.state.lines) do
    table.insert(lines, line_data.text)
  end

  local remaining = 28 - #DeleteJump.state.lines
  for i = 1, remaining do
    table.insert(lines, "")
  end

  vim.api.nvim_buf_set_lines(DeleteJump.state.buffer, 0, -1, false, lines)
end

function DeleteJump.check_game_over()
  if #DeleteJump.state.lines >= 25 then
    DeleteJump.game_over()
  end
end

function DeleteJump.game_over()
  DeleteJump.state.active = false

  if DeleteJump.state.spawn_timer then
    vim.fn.timer_stop(DeleteJump.state.spawn_timer)
  end
  if DeleteJump.state.difficulty_timer then
    vim.fn.timer_stop(DeleteJump.state.difficulty_timer)
  end

  local duration = vim.fn.localtime() - DeleteJump.state.start_time

  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "                  GAME OVER",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "  Score:     " .. DeleteJump.state.score,
    "  Duration:  " .. duration .. "s",
    "  Lines:     " .. #DeleteJump.state.lines,
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "  Press q to quit",
    "",
  }

  vim.api.nvim_buf_set_lines(DeleteJump.state.buffer, 0, -1, false, lines)
  vim.api.nvim_set_option_value("modifiable", false, { buf = DeleteJump.state.buffer })
end

function DeleteJump.on_line_deleted()
  DeleteJump.state.score = DeleteJump.state.score + 1
end

function DeleteJump.quit()
  DeleteJump.state.active = false

  if DeleteJump.state.spawn_timer then
    vim.fn.timer_stop(DeleteJump.state.spawn_timer)
  end
  if DeleteJump.state.difficulty_timer then
    vim.fn.timer_stop(DeleteJump.state.difficulty_timer)
  end

  if DeleteJump.state.window and vim.api.nvim_win_is_valid(DeleteJump.state.window) then
    vim.api.nvim_win_close(DeleteJump.state.window, true)
  end

  if DeleteJump.state.buffer and vim.api.nvim_buf_is_valid(DeleteJump.state.buffer) then
    vim.api.nvim_buf_delete(DeleteJump.state.buffer, { force = true })
  end

  vim.cmd("stopinsert!")
end

return DeleteJump
