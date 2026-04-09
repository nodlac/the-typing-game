local Stats = {}

function Stats.show()
  local session = require("the_typing_game.tracking.session")
  local metrics = require("the_typing_game.tracking.metrics")

  local state = session.get_state()
  local summary = metrics.get_summary(state)

  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "       CURRENT SESSION",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "  CPM:           " .. summary.cpm,
    "  WPM:           " .. summary.wpm,
    "  Accuracy:      " .. summary.accuracy .. "%",
    "  Duration:      " .. summary.duration .. "s",
    "  Keystrokes:    " .. summary.keystrokes,
    "  Net Chars:     " .. summary.net_characters,
    "",
    "  Time in Insert:  " .. summary.insert_normal_ratio.insert .. "%",
    "  Time in Normal:  " .. summary.insert_normal_ratio.normal .. "%",
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
  }

  vim.api.nvim_echo(lines, true, {})
end

return Stats
