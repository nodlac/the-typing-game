local Keystrokes = {}

Keystrokes.handlers = {}
Keystrokes.enabled = false
Keystrokes.augroup = nil

function Keystrokes.init()
  Keystrokes.handlers = {}
  Keystrokes.enabled = false

  vim.api.nvim_create_augroup("TheTypingGameKeystrokes", { clear = true })

  vim.api.nvim_create_autocmd("ModeChanged", {
    group = "TheTypingGameKeystrokes",
    pattern = { "i:*", "*:i" },
    callback = function(args)
      if Keystrokes.enabled then
        vim.schedule(function()
          Keystrokes.on_mode_change(true)
        end)
      end
    end,
  })
end

function Keystrokes.enable()
  if Keystrokes.enabled then
    return
  end

  Keystrokes.enabled = true

  Keystrokes.augroup = vim.api.nvim_create_augroup("TheTypingGameKeyCapture", { clear = true })

  vim.api.nvim_create_autocmd("TextChangedI", {
    group = Keystrokes.augroup,
    buffer = 0,
    callback = function()
      Keystrokes.on_text_change()
    end,
  })

  vim.api.nvim_create_autocmd("TextChanged", {
    group = Keystrokes.augroup,
    buffer = 0,
    callback = function()
      Keystrokes.on_text_change()
    end,
  })

  vim.keymap.set("i", "<BS>", function()
    Keystrokes.on_key_press({ type = "insert", char = nil, delete = true })
    return "<BS>"
  end, { expr = true, buffer = 0 })

  vim.keymap.set("i", "<Del>", function()
    Keystrokes.on_key_press({ type = "insert", char = nil, delete = true })
    return "<Del>"
  end, { expr = true, buffer = 0 })
end

function Keystrokes.disable()
  if not Keystrokes.enabled then
    return
  end

  Keystrokes.enabled = false

  if Keystrokes.augroup then
    vim.api.nvim_del_augroup_by_id(Keystrokes.augroup)
    Keystrokes.augroup = nil
  end
end

function Keystrokes.register_handler(handler)
  table.insert(Keystrokes.handlers, handler)
end

function Keystrokes.on_key_press(info)
  for _, handler in ipairs(Keystrokes.handlers) do
    handler(info)
  end
end

function Keystrokes.on_text_change()
  local session = require("the_typing_game.tracking.session")
  local state = session.get_state()

  if not state.active then
    session.start()
  end

  session.on_keypress({
    type = "insert",
    delete = false,
  })
end

function Keystrokes.on_mode_change(is_insert)
  if Keystrokes.enabled then
    return
  end

  local session = require("the_typing_game.tracking.session")
  local state = session.get_state()

  if state.active and not is_insert then
    Keystrokes.disable()
  end
end

function Keystrokes.capture_char(char, expected_char)
  Keystrokes.on_key_press({
    type = "insert",
    char = char,
    expected = expected_char,
  })
end

function Keystrokes.capture_delete()
  Keystrokes.on_key_press({
    type = "insert",
    char = nil,
    delete = true,
  })
end

return Keystrokes
