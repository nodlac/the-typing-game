local JsonStorage = {}

JsonStorage.data_dir = nil
JsonStorage.session_file = nil
JsonStorage.segments_file = nil
JsonStorage.typo_file = nil
JsonStorage.leaderboard_file = nil
JsonStorage.mistakes_file = nil

JsonStorage.data = {
  sessions = {},
  segments = {},
  typo_patterns = {},
  leaderboard = {},
  mistakes = {},
}

function JsonStorage.init()
  local config = require("the_typing_game.utils.config")
  local privacy_mode = config.get("privacy_mode")

  if privacy_mode then
    return
  end

  local data_path = vim.fn.stdpath("data")
  JsonStorage.data_dir = data_path .. "/the-typing-game"
  JsonStorage.session_file = JsonStorage.data_dir .. "/sessions.json"
  JsonStorage.segments_file = JsonStorage.data_dir .. "/segments.json"
  JsonStorage.typo_file = JsonStorage.data_dir .. "/typo_patterns.json"
  JsonStorage.leaderboard_file = JsonStorage.data_dir .. "/leaderboard.json"
  JsonStorage.mistakes_file = JsonStorage.data_dir .. "/mistakes.json"

  vim.fn.mkdir(JsonStorage.data_dir, "p")

  JsonStorage.load_all()
end

function JsonStorage.load_all()
  JsonStorage.data.sessions = JsonStorage.load_json(JsonStorage.session_file) or {}
  JsonStorage.data.segments = JsonStorage.load_json(JsonStorage.segments_file) or {}
  JsonStorage.data.typo_patterns = JsonStorage.load_json(JsonStorage.typo_file) or {}
  JsonStorage.data.leaderboard = JsonStorage.load_json(JsonStorage.leaderboard_file) or {}
  JsonStorage.data.mistakes = JsonStorage.load_json(JsonStorage.mistakes_file) or {}
end

function JsonStorage.load_json(path)
  local file = io.open(path, "r")
  if not file then
    return nil
  end

  local content = file:read("*all")
  file:close()

  if content == "" or content == "null" then
    return nil
  end

  local ok, result = pcall(vim.json.decode, content)
  if not ok then
    return nil
  end

  return result
end

function JsonStorage.save_json(path, data)
  local file = io.open(path, "w")
  if not file then
    return false
  end

  local ok, encoded = pcall(vim.json.encode, data)
  if not ok then
    file:close()
    return false
  end

  file:write(encoded)
  file:close()
  return true
end

function JsonStorage.save_session(session)
  if require("the_typing_game.utils.config").get("privacy_mode") then
    return
  end

  table.insert(JsonStorage.data.sessions, session)
  JsonStorage.save_json(JsonStorage.session_file, JsonStorage.data.sessions)
end

function JsonStorage.save_segment(segment)
  if require("the_typing_game.utils.config").get("privacy_mode") then
    return
  end

  table.insert(JsonStorage.data.segments, segment)
  JsonStorage.save_json(JsonStorage.segments_file, JsonStorage.data.segments)
end

function JsonStorage.save_typo_patterns(patterns)
  if require("the_typing_game.utils.config").get("privacy_mode") then
    return
  end

  JsonStorage.data.typo_patterns = patterns
  JsonStorage.save_json(JsonStorage.typo_file, patterns)
end

function JsonStorage.load_typo_patterns()
  return JsonStorage.data.typo_patterns
end

function JsonStorage.save_leaderboard_entry(entry)
  table.insert(JsonStorage.data.leaderboard, entry)
  JsonStorage.save_json(JsonStorage.leaderboard_file, JsonStorage.data.leaderboard)
end

function JsonStorage.get_sessions()
  return JsonStorage.data.sessions
end

function JsonStorage.get_segments()
  return JsonStorage.data.segments
end

function JsonStorage.get_leaderboard(mode, language)
  local entries = {}

  for _, entry in ipairs(JsonStorage.data.leaderboard) do
    if entry.mode == mode then
      if not language or entry.language == language then
        table.insert(entries, entry)
      end
    end
  end

  table.sort(entries, function(a, b)
    return a.score > b.score
  end)

  return entries
end

function JsonStorage.get_stats()
  local sessions = JsonStorage.data.sessions
  if #sessions == 0 then
    return {
      total_sessions = 0,
      total_time = 0,
      average_wpm = 0,
      average_cpm = 0,
      average_accuracy = 0,
      best_wpm = 0,
      best_cpm = 0,
    }
  end

  local total_time = 0
  local total_wpm = 0
  local total_cpm = 0
  local total_accuracy = 0
  local best_wpm = 0
  local best_cpm = 0

  for _, session in ipairs(sessions) do
    total_time = total_time + (session.duration or 0)
    total_wpm = total_wpm + (session.wpm or 0)
    total_cpm = total_cpm + (session.cpm or 0)
    total_accuracy = total_accuracy + (session.accuracy or 0)
    best_wpm = math.max(best_wpm, session.wpm or 0)
    best_cpm = math.max(best_cpm, session.cpm or 0)
  end

  return {
    total_sessions = #sessions,
    total_time = total_time,
    average_wpm = math.floor((total_wpm / #sessions) * 100) / 100,
    average_cpm = math.floor((total_cpm / #sessions) * 100) / 100,
    average_accuracy = math.floor((total_accuracy / #sessions) * 100) / 100,
    best_wpm = best_wpm,
    best_cpm = best_cpm,
  }
end

function JsonStorage.clear()
  JsonStorage.data.sessions = {}
  JsonStorage.data.segments = {}
  JsonStorage.data.typo_patterns = {}
  JsonStorage.data.leaderboard = {}
  JsonStorage.data.mistakes = {}

  JsonStorage.save_json(JsonStorage.session_file, {})
  JsonStorage.save_json(JsonStorage.segments_file, {})
  JsonStorage.save_json(JsonStorage.typo_file, {})
  JsonStorage.save_json(JsonStorage.leaderboard_file, {})
  JsonStorage.save_json(JsonStorage.mistakes_file, {})
end

return JsonStorage
