local Session = {}

Session.state = {
  active = false,
  start_time = nil,
  last_activity = nil,
  keystrokes = 0,
  characters_output = 0,
  characters_deleted = 0,
  expected_characters = 0,
  correct_characters = 0,
  insert_mode_time = 0,
  normal_mode_time = 0,
  insert_mode_start = nil,
  segment_start = nil,
  typo_buffer = nil,
}

Session.timer = nil
Session.idle_timer = nil

function Session.init()
  Session.state = {
    active = false,
    start_time = nil,
    last_activity = nil,
    keystrokes = 0,
    characters_output = 0,
    characters_deleted = 0,
    expected_characters = 0,
    correct_characters = 0,
    insert_mode_time = 0,
    normal_mode_time = 0,
    insert_mode_start = nil,
    segment_start = nil,
    typo_buffer = nil,
  }

  Session.timer = nil
  Session.idle_timer = nil

  vim.api.nvim_create_autocmd("ModeChanged", {
    pattern = "*",
    callback = Session.on_mode_change,
  })
end

function Session.start()
  if Session.state.active then
    return
  end

  Session.state.active = true
  Session.state.start_time = vim.fn.localtime()
  Session.state.last_activity = vim.fn.localtime()
  Session.state.segment_start = vim.fn.localtime()
  Session.state.insert_mode_start = nil

  Session.reset_counters()
  Session.start_idle_timer()

  vim.schedule(function()
    vim.api.nvim_exec_autocmds("User", { pattern = "TypingGameSessionStart" })
  end)
end

function Session.stop()
  if not Session.state.active then
    return
  end

  Session.flush_segment()
  Session.state.active = false
  Session.state.insert_mode_start = nil

  if Session.idle_timer then
    vim.fn.timer_stop(Session.idle_timer)
    Session.idle_timer = nil
  end

  if Session.timer then
    vim.fn.timer_stop(Session.timer)
    Session.timer = nil
  end

  Session.save_session()

  vim.schedule(function()
    vim.api.nvim_exec_autocmds("User", { pattern = "TypingGameSessionEnd" })
  end)
end

function Session.reset_counters()
  Session.state.keystrokes = 0
  Session.state.characters_output = 0
  Session.state.characters_deleted = 0
  Session.state.expected_characters = 0
  Session.state.correct_characters = 0
  Session.state.typo_buffer = nil
end

function Session.flush_segment()
  if Session.state.keystrokes == 0 then
    return
  end

  local segment = {
    start_time = Session.state.segment_start,
    end_time = vim.fn.localtime(),
    keystrokes = Session.state.keystrokes,
    characters_output = Session.state.characters_output,
    characters_deleted = Session.state.characters_deleted,
    expected_characters = Session.state.expected_characters,
    correct_characters = Session.state.correct_characters,
    insert_mode_time = Session.state.insert_mode_time,
    normal_mode_time = Session.state.normal_mode_time,
  }

  Session.state.segment_start = vim.fn.localtime()
  Session.state.insert_mode_time = 0
  Session.state.normal_mode_time = 0

  Session.record_segment(segment)
end

function Session.record_segment(segment)
  local storage = require("the_typing_game.storage.json")
  storage.save_segment(segment)
end

function Session.on_keypress(key_info)
  if not Session.state.active then
    return
  end

  Session.state.last_activity = vim.fn.localtime()
  Session.state.keystrokes = Session.state.keystrokes + 1
  Session.reset_idle_timer()

  if key_info.type == "insert" then
    if key_info.char then
      Session.state.characters_output = Session.state.characters_output + 1
      Session.state.expected_characters = Session.state.expected_characters + 1

      if key_info.expected then
        if key_info.char == key_info.expected then
          Session.state.correct_characters = Session.state.correct_characters + 1
        end
      end

      if require("the_typing_game.utils.config").get("track_typo_patterns") then
        Session.handle_typo_tracking(key_info)
      end
    elseif key_info.delete then
      Session.state.characters_deleted = Session.state.characters_deleted + 1
    end
  end
end

function Session.handle_typo_tracking(key_info)
  local typo_buffer = Session.state.typo_buffer

  if key_info.delete then
    if typo_buffer then
      local typo_patterns = require("the_typing_game.tracking.typo_patterns")
      typo_patterns.record(typo_buffer.wrong_char, typo_buffer.expected_char)
      Session.state.typo_buffer = nil
    end
    return
  end

  if key_info.char and key_info.expected then
    if key_info.char ~= key_info.expected then
      Session.state.typo_buffer = {
        wrong_char = key_info.char,
        expected_char = key_info.expected,
        timestamp = vim.fn.localtime(),
      }
    else
      Session.state.typo_buffer = nil
    end
  end
end

function Session.on_mode_change(args)
  local mode = args.match
  local now = vim.fn.localtime()

  if Session.state.active then
    if mode:match("i") then
      if Session.state.insert_mode_start then
        Session.state.insert_mode_time = Session.state.insert_mode_time + (now - Session.state.insert_mode_start)
      end
      Session.state.insert_mode_start = now
    else
      if Session.state.insert_mode_start then
        Session.state.insert_mode_time = Session.state.insert_mode_time + (now - Session.state.insert_mode_start)
        Session.state.insert_mode_start = nil
      end
      Session.state.normal_mode_time = Session.state.normal_mode_time + 1
    end
  end
end

function Session.start_idle_timer()
  local timeout = require("the_typing_game.utils.config").get("idle_timeout") or 10

  Session.idle_timer = vim.fn.timer_start(timeout * 1000, function()
    if Session.state.active then
      local idle_time = vim.fn.localtime() - Session.state.last_activity
      if idle_time >= timeout then
        Session.flush_segment()
        Session.reset_counters()
        Session.state.segment_start = vim.fn.localtime()
      end
    end
  end, { ["repeat"] = -1 })
end

function Session.reset_idle_timer()
  Session.state.last_activity = vim.fn.localtime()
end

function Session.save_session()
  local storage = require("the_typing_game.storage.json")
  local metrics = require("the_typing_game.tracking.metrics")

  local session_data = {
    timestamp = Session.state.start_time,
    duration = metrics.calculate_duration(Session.state),
    total_keystrokes = Session.state.keystrokes,
    characters_output = Session.state.characters_output,
    characters_deleted = Session.state.characters_deleted,
    expected_characters = Session.state.expected_characters,
    correct_characters = Session.state.correct_characters,
    cpm = metrics.calculate_cpm(Session.state),
    wpm = metrics.calculate_wpm(Session.state),
    accuracy = metrics.calculate_accuracy(Session.state),
    insert_mode_time = Session.state.insert_mode_time,
    normal_mode_time = Session.state.normal_mode_time,
    mode = "tracking",
  }

  storage.save_session(session_data)
end

function Session.get_state()
  return Session.state
end

return Session
