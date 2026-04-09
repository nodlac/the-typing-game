local Dashboard = {}

function Dashboard.open()
  local storage = require("the_typing_game.storage.json")
  local stats = storage.get_stats()
  local typo_patterns = require("the_typing_game.tracking.typo_patterns")
  local top_errors = typo_patterns.get_top(5)

  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "                    DASHBOARD",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "  OVERALL STATS",
    "  ─────────────────────────────────────",
    "  Total Sessions:     " .. stats.total_sessions,
    "  Total Time:          " .. stats.total_time .. "s",
    "  Average WPM:        " .. stats.average_wpm,
    "  Average CPM:        " .. stats.average_cpm,
    "  Average Accuracy:   " .. stats.average_accuracy .. "%",
    "  Best WPM:           " .. stats.best_wpm,
    "  Best CPM:           " .. stats.best_cpm,
    "",
    "  TOP TYPO PATTERNS",
    "  ─────────────────────────────────────",
  }

  if #top_errors == 0 then
    table.insert(lines, "  No data yet (enable track_typo_patterns)")
  else
    for i, err in ipairs(top_errors) do
      table.insert(lines, string.format("  %d. %s → %s  (x%d)", i, err.wrong, err.correct, err.count))
    end
  end

  table.insert(lines, "")
  table.insert(lines, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
  table.insert(lines, "  Press q or <Esc> to close")

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_set_option_value("buflisted", false, { buf = buf })
  vim.api.nvim_set_option_value("modifiable", false, { buf = buf })

  vim.api.nvim_buf_set_keymap(buf, "n", "q", ":bd<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "<Esc>", ":bd<CR>", { noremap = true })

  local width = 55
  local height = 25 + math.min(#top_errors, 5)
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
end

return Dashboard
