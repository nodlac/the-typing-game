local Metrics = {}

function Metrics.calculate_cpm(state)
  if not state or not state.start_time then
    return 0
  end

  local duration = Metrics.calculate_duration(state)
  if duration <= 0 then
    return 0
  end

  local net_chars = state.characters_output - state.characters_deleted
  if net_chars < 0 then
    net_chars = 0
  end

  local minutes = duration / 60
  return math.floor((net_chars / minutes) * 100) / 100
end

function Metrics.calculate_wpm(state)
  local cpm = Metrics.calculate_cpm(state)
  return math.floor((cpm / 5) * 100) / 100
end

function Metrics.calculate_accuracy(state)
  if not state or state.expected_characters == 0 then
    return 100
  end

  if state.expected_characters == 0 then
    return 100
  end

  local accuracy = (state.correct_characters / state.expected_characters) * 100
  return math.floor(accuracy * 100) / 100
end

function Metrics.calculate_duration(state)
  if not state or not state.start_time then
    return 0
  end

  local total_time = state.insert_mode_time + state.normal_mode_time
  if total_time == 0 then
    total_time = vim.fn.localtime() - state.start_time
  end

  return total_time
end

function Metrics.calculate_insert_normal_ratio(state)
  local total = state.insert_mode_time + state.normal_mode_time
  if total == 0 then
    return { insert = 0, normal = 0 }
  end

  return {
    insert = math.floor((state.insert_mode_time / total) * 100),
    normal = math.floor((state.normal_mode_time / total) * 100),
  }
end

function Metrics.get_summary(state)
  return {
    cpm = Metrics.calculate_cpm(state),
    wpm = Metrics.calculate_wpm(state),
    accuracy = Metrics.calculate_accuracy(state),
    duration = Metrics.calculate_duration(state),
    keystrokes = state.keystrokes,
    net_characters = state.characters_output - state.characters_deleted,
    insert_normal_ratio = Metrics.calculate_insert_normal_ratio(state),
  }
end

return Metrics
