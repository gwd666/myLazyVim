-- my personal plugin to change configs etc, besides the colorscheme and keymappings plugins files
return {
  -- add github/copilot
  -- { "github/copilot.vim" },
  -- add zbirenbaum copilot.lua
  {
    "zbirenbaum/copilot.lua",
    cmd = "Copilot",
    event = "InsertEnter",
    config = function()
      require("copilot").setup({
        suggestion = { enabled = true },
        panel = {
          -- enabled = false,
          -- other options
          auto_refresh = true,
        },
      })
    end,
  },
  -- {
  --   "zbirenbaum/copilot-cmp",
  --   after = { "copilot.lua" },
  --   config = function()
  --     require("copilot_cmp").setup()
  --   end,
  -- },
  -- add lspkind for VSCode like pictograms
  -- { "onsails/lspkind.nvim" },
  -- add iron.nvim TERM/REPL added seperate  iron.lua file to plugins folder
  -- { "hkupty/iron.nvim" },
  -- add send-to-term
  -- { "mtikekar/nvim-send-to-term" },
  -- add vim-ai
  -- { "madox2/vim-ai" },
  -- add folke zen instaead of goyo
  { "folke/zen-mode.nvim" },
  -- add vim-devicons
  { "ryanoasis/vim-devicons" },
  -- add web-devicons({ "nvim-tree/nvim-web-devicons", enabled = false })
  -- better whitespaces showing
  { "ntpeters/vim-better-whitespace" },
  -- add telekasten
  { "nvim-telekasten/telekasten.nvim", dependencies = { "nvim-telescope/telescope.nvim" } },
  -- adding calendar to telekasten.nvim
  {
    "nvim-telekasten/calendar-vim",
    after = "telekasten.nvim",
  },
  -- adding telescope-project.nvim (replacing project.nvim with it)
  {
    "nvim-telescope/telescope-project.nvim",
    dependencies = {
      "nvim-telescope/telescope.nvim",
    },
  },
  -- add catppuccin
  { "catppuccin/nvim", name = "catppuccin", priority = 1000 },
  -- change mason config
  -- trying to change mason ui iconvs - naaa not working - todo
  {
    "mason.nvim",
    ui = {
      icons = {
        package_installed = "✓",
        package_pending = "➜",
        package_uninstalled = "✗",
      },
    },
  },
}
