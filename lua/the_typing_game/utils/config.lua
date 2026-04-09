local Config = {}

Config.defaults = {
  privacy_mode = false,
  encryption = false,
  idle_timeout = 10,
  track_insert_normal_ratio = true,
  track_typo_patterns = false,
  track_vim_efficiency = false,
  default_duration = 60,
  default_language = "typescript",
  enable_leaderboard = true,
  show_session_stats = false,
  custom_samples = {
    github = {},
    local_paths = {},
  },
}

Config.current = nil

function Config.init(user_config)
  Config.current = vim.tbl_deep_extend("force", Config.defaults, user_config or {})
end

function Config.get(key)
  if key then
    return Config.current[key]
  end
  return Config.current
end

function Config.set(key, value)
  if Config.current then
    Config.current[key] = value
  end
end

return Config
