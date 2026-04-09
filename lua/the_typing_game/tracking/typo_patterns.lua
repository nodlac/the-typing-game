local TypoPatterns = {}

TypoPatterns.data = {}
TypoPatterns.storage_loaded = false

function TypoPatterns.init()
  TypoPatterns.data = {}
  TypoPatterns.storage_loaded = false

  local storage = require("the_typing_game.storage.json")
  local stored = storage.load_typo_patterns()

  if stored then
    TypoPatterns.data = stored
    TypoPatterns.storage_loaded = true
  end
end

function TypoPatterns.record(wrong_char, correct_char)
  if not wrong_char or not correct_char then
    return
  end

  local key = wrong_char .. "→" .. correct_char

  if TypoPatterns.data[key] then
    TypoPatterns.data[key].count = TypoPatterns.data[key].count + 1
    TypoPatterns.data[key].last_seen = vim.fn.localtime()
  else
    TypoPatterns.data[key] = {
      wrong = wrong_char,
      correct = correct_char,
      count = 1,
      first_seen = vim.fn.localtime(),
      last_seen = vim.fn.localtime(),
    }
  end

  TypoPatterns.persist()
end

function TypoPatterns.persist()
  if require("the_typing_game.utils.config").get("privacy_mode") then
    return
  end

  local storage = require("the_typing_game.storage.json")
  storage.save_typo_patterns(TypoPatterns.data)
end

function TypoPatterns.get_all()
  return TypoPatterns.data
end

function TypoPatterns.get_top(n)
  n = n or 10

  local sorted = {}
  for _, data in pairs(TypoPatterns.data) do
    table.insert(sorted, data)
  end

  table.sort(sorted, function(a, b)
    return a.count > b.count
  end)

  local result = {}
  for i = 1, math.min(n, #sorted) do
    result[i] = sorted[i]
  end

  return result
end

function TypoPatterns.get_by_key(key)
  return TypoPatterns.data[key]
end

function TypoPatterns.get_worst_keys(n)
  n = n or 5

  local by_wrong_key = {}
  for key, data in pairs(TypoPatterns.data) do
    if by_wrong_key[data.wrong] then
      by_wrong_key[data.wrong] = by_wrong_key[data.wrong] + data.count
    else
      by_wrong_key[data.wrong] = data.count
    end
  end

  local sorted = {}
  for wrong, count in pairs(by_wrong_key) do
    table.insert(sorted, { wrong = wrong, count = count })
  end

  table.sort(sorted, function(a, b)
    return a.count > b.count
  end)

  local result = {}
  for i = 1, math.min(n, #sorted) do
    result[i] = sorted[i]
  end

  return result
end

function TypoPatterns.clear()
  TypoPatterns.data = {}
  TypoPatterns.persist()
end

function TypoPatterns.get_keyboard_heatmap()
  local heatmap = {}

  local rows = {
    { "`", "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-", "=" },
    { "q", "w", "e", "r", "t", "y", "u", "i", "o", "p", "[", "]", "\\" },
    { "a", "s", "d", "f", "g", "h", "j", "k", "l", ";", "'" },
    { "z", "x", "c", "v", "b", "n", "m", ",", ".", "/" },
  }

  for _, row in ipairs(rows) do
    for _, key in ipairs(row) do
      heatmap[key] = 0
    end
  end

  for _, data in pairs(TypoPatterns.data) do
    if heatmap[data.wrong] then
      heatmap[data.wrong] = heatmap[data.wrong] + data.count
    end
  end

  return heatmap
end

return TypoPatterns
