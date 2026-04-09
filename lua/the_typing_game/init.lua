local TheTypingGame = {}

TheTypingGame.config = {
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

function TheTypingGame.setup(user_config)
  if user_config then
    TheTypingGame.config = vim.tbl_deep_extend("force", TheTypingGame.config, user_config)
  end

  TheTypingGame.state = {
    enabled = true,
    current_session = nil,
  }

  require("the_typing_game.utils.config").init(TheTypingGame.config)
  require("the_typing_game.tracking.session").init()
  require("the_typing_game.storage.json").init()

  vim.api.nvim_create_user_command("TypingGame", function(args)
    TheTypingGame.execute(args.fargs)
  end, {
    nargs = "*",
    complete = function(_, line)
      local cmds = { "test", "gauntlet", "dashboard", "game", "leaderboard", "stats", "config" }
      local games = { "delete-jump", "vim-motions", "vim-combos", "macro-chess", "symbols", "numbers" }
      local sub = vim.split(line, "%s+")[2]
      if not sub then
        return cmds
      end
      if sub == "game" then
        local game = vim.split(line, "%s+")[3]
        if not game then
          return games
        end
      end
      return {}
    end,
  })

  if TheTypingGame.config.show_session_stats then
    vim.defer_fn(function()
      require("the_typing_game.ui.status").enable()
    end, 1000)
  end
end

function TheTypingGame.execute(args)
  local cmd = args[1] or "menu"

  if cmd == "menu" or cmd == "" then
    require("the_typing_game.ui.menu").open()
  elseif cmd == "test" then
    local lang = args[2] or TheTypingGame.config.default_language
    local duration = tonumber(args[3]) or TheTypingGame.config.default_duration
    require("the_typing_game.tests.runner").start(lang, duration)
  elseif cmd == "gauntlet" then
    require("the_typing_game.gauntlet.runner").start()
  elseif cmd == "dashboard" then
    require("the_typing_game.ui.dashboard").open()
  elseif cmd == "game" then
    local game_name = args[2]
    local tier = args[3]
    if game_name then
      local game_name_clean = game_name:gsub("-", "_")
      local ok, game = pcall(require, "the_typing_game.games." .. game_name_clean)
      if ok and game and game.start then
        game.start(tier)
      else
        vim.api.nvim_echo({ { "Unknown game: " .. game_name, "ErrorMsg" } }, true, {})
      end
    end
  elseif cmd == "leaderboard" then
    require("the_typing_game.ui.leaderboard").open()
  elseif cmd == "stats" then
    require("the_typing_game.ui.stats").show()
  elseif cmd == "config" then
    require("the_typing_game.ui.config").open()
  end
end

return TheTypingGame
