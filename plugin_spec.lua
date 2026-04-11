return {
  dir = "/home/behemoth/projects/the-typing-game",
  lazy = true,
  version = "0.1.0",
  cmd = { "TypingGame" },
  keys = {},
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  opts = {},
  config = function(_, opts)
    require("the_typing_game").setup(opts)
  end,
}
