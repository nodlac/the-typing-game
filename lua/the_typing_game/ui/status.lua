local Status = {}

Status.enabled = false
Status.ns_id = nil
Status.timer = nil

function Status.enable()
  if Status.enabled then
    return
  end

  Status.enabled = true
  Status.ns_id = vim.api.nvim_create_namespace("TheTypingGameStatus")

  Status.timer = vim.defer_fn(function()
    Status.update()
    Status.timer = vim.defer_fn(Status.update, 5000)
  end, 1000)
end

function Status.disable()
  Status.enabled = false

  if Status.timer then
    vim.fn.timer_stop(Status.timer)
    Status.timer = nil
  end

  Status.clear()
end

function Status.update()
  if not Status.enabled then
    return
  end

  local session = require("the_typing_game.tracking.session")
  local metrics = require("the_typing_game.tracking.metrics")
  local state = session.get_state()

  if not state.active then
    Status.clear()
    return
  end

  local summary = metrics.get_summary(state)

  local status_text = string.format(
    " CPM: %.0f | WPM: %.0f | Acc: %.1f%% ",
    summary.cpm, summary.wpm, summary.accuracy
  )

  vim.opt.statusline:append({
    { text = " ", group = "Comment" },
    { text = "⌨ ", group = "String" },
    { text = status_text, group = "Identifier" },
    { text = " ", group = "Comment" },
  })
end

function Status.clear()
  vim.opt.statusline:remove("TheTypingGameStatus")
end

return Status
