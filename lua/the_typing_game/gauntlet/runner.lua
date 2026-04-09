local GauntletRunner = {}

GauntletRunner.state = {
  active = false,
  languages = {},
  current_language = 1,
  start_time = nil,
  language_times = {},
  buffer = nil,
  window = nil,
}

GauntletRunner.languages = {
  "go",
  "python",
  "typescript",
  "cpp",
  "ruby",
  "html",
  "css",
  "kotlin",
  "swift",
  "java",
  "elixir",
  "ocaml",
  "haskell",
  "sql",
}

function GauntletRunner.start()
  GauntletRunner.state = {
    active = true,
    languages = GauntletRunner.languages,
    current_language = 1,
    start_time = vim.fn.localtime(),
    language_times = {},
    buffer = nil,
    window = nil,
  }

  GauntletRunner.show_intro()
end

function GauntletRunner.show_intro()
  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "                    GAUNTLET",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "  14 languages, one cumulative challenge.",
    "  Build the same mini-app in each language.",
    "",
    "  Languages:",
  }

  for i, lang in ipairs(GauntletRunner.languages) do
    table.insert(lines, string.format("    %2d. %s", i, lang))
  end

  table.insert(lines, "")
  table.insert(lines, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
  table.insert(lines, "  Press ENTER to start, q to quit")

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_set_option_value("buflisted", false, { buf = buf })
  vim.api.nvim_set_option_value("modifiable", false, { buf = buf })

  vim.api.nvim_buf_set_keymap(buf, "n", "<CR>", ":TypingGameGauntletStart<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "q", ":TypingGameGauntletQuit<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "<Esc>", ":TypingGameGauntletQuit<CR>", { noremap = true })

  vim.api.nvim_create_user_command("TypingGameGauntletStart", function()
    GauntletRunner.start_language(1)
  end, {})

  vim.api.nvim_create_user_command("TypingGameGauntletQuit", function()
    GauntletRunner.quit()
  end, {})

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

  GauntletRunner.state.window = vim.api.nvim_open_win(buf, true, opts)
end

function GauntletRunner.start_language(index)
  if index > #GauntletRunner.languages then
    GauntletRunner.finish()
    return
  end

  GauntletRunner.state.current_language = index
  local lang = GauntletRunner.languages[index]

  vim.cmd("bd!")

  local samples = require("the_typing_game.code_samples.loader")
  local gauntlet_samples = samples.get_gauntlet_sample(lang)

  if not gauntlet_samples or #gauntlet_samples == 0 then
    gauntlet_samples = samples.get_sample(lang)
  end

  vim.defer_fn(function()
    local test_runner = require("the_typing_game.tests.runner")
    test_runner.start(lang, 120, "overlay")

    vim.defer_fn(function()
      GauntletRunner.record_language_time(lang)
      GauntletRunner.start_language(index + 1)
    end, 2000)
  end, 100)
end

function GauntletRunner.record_language_time(lang)
  local elapsed = vim.fn.localtime() - GauntletRunner.state.start_time
  local total_earlier = 0

  for _, time in pairs(GauntletRunner.state.language_times) do
    total_earlier = total_earlier + time
  end

  GauntletRunner.state.language_times[lang] = elapsed - total_earlier
end

function GauntletRunner.finish()
  vim.cmd("bd!")

  local total_time = vim.fn.localtime() - GauntletRunner.state.start_time
  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "               GAUNTLET COMPLETE",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "  Total Time: " .. total_time .. "s",
    "",
    "  Per-Language Times:",
  }

  for _, lang in ipairs(GauntletRunner.languages) do
    local time = GauntletRunner.state.language_times[lang] or 0
    table.insert(lines, string.format("    %-15s %3ds", lang, time))
  end

  table.insert(lines, "")
  table.insert(lines, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
  table.insert(lines, "  Press any key to close...")

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_set_option_value("buflisted", false, { buf = buf })
  vim.api.nvim_set_option_value("modifiable", false, { buf = buf })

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

  vim.api.nvim_open_win(buf, true, opts)

  GauntletRunner.state.active = false
end

function GauntletRunner.quit()
  vim.cmd("bd!")
  GauntletRunner.state.active = false
end

return GauntletRunner
