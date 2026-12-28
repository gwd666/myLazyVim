local home = vim.fn.expand("$HOME")

local WELCOME_MESSAGE = [[

        It's only after we've lost everything that we're free to do anything.
                                      ~ Chuck Palahniuk
]]

return {
  "jackMort/ChatGPT.nvim",
  event = "VeryLazy",
  dependencies = {
    "MunifTanjim/nui.nvim",
    "nvim-lua/plenary.nvim",
    "folke/trouble.nvim",
    "nvim-telescope/telescope.nvim",
  },
  config = function()
    require("chatgpt").setup({
      -- api_key_cmd = "gpg --decrypt " .. home .. "/SER7_KEY-SHELL-GPT_OPENAI-API.gpg",
      openai_params = {
        model = "gpt-6-luna",
        temperature = 1,
        max_completion_tokens = 28000,
        frequency_penalty = 0,
        presence_penalty = 0,
        n = 1,
      },
      edit_with_instructions = {
        keymaps = {
          toggle_help = "<M-h>",
        },
      },
      chat = {
        welcome_message = WELCOME_MESSAGE,
        keymaps = {
          toggle_help = "<M-h>",
          select_session = "<Space>a",
        },
      },
    })
  end,
}
