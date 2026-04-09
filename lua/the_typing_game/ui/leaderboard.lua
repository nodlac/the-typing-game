local Leaderboard = {}

function Leaderboard.open()
  local storage = require("the_typing_game.storage.json")

  local languages = { "go", "python", "typescript", "cpp", "ruby", "html", "css", "kotlin", "swift", "java", "elixir", "ocaml", "haskell", "sql" }
  local modes = { "test", "gauntlet" }

  local lines = {
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "                 LEADERBOARD",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
  }

  for _, mode in ipairs(modes) do
    table.insert(lines, "  " .. mode:upper())
    table.insert(lines, "  ─────────────────────────────────────")

    if mode == "gauntlet" then
      local entries = storage.get_leaderboard("gauntlet", nil)
      if #entries == 0 then
        table.insert(lines, "  No entries yet")
      else
        for i = 1, math.min(5, #entries) do
          local entry = entries[i]
          table.insert(lines, string.format("  %d. %s CPM - %s", i, entry.score, entry.timestamp))
        end
      end
    else
      for _, lang in ipairs(languages) do
        local entries = storage.get_leaderboard("test", lang)
        if #entries > 0 then
          table.insert(lines, "  " .. lang .. ": " .. entries[1].score .. " CPM")
        end
      end
    end

    table.insert(lines, "")
  end

  table.insert(lines, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
  table.insert(lines, "  Press q or <Esc> to close")

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_set_option_value("buflisted", false, { buf = buf })
  vim.api.nvim_set_option_value("modifiable", false, { buf = buf })

  vim.api.nvim_buf_set_keymap(buf, "n", "q", ":bd<CR>", { noremap = true })
  vim.api.nvim_buf_set_keymap(buf, "n", "<Esc>", ":bd<CR>", { noremap = true })

  local width = 55
  local height = 35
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

return Leaderboard
