local servers = {
  "awk_ls",
  "bashls",
  "clangd",
  -- "codelldb", -- that's a DAP and not an LSP
  -- "elixirls",
  "gopls",
  "jsonls",
  -- "julials",
  "lua_ls",
  -- "markdownlint-cli2", -- despite being a formatter it was possible to install it here?
  "marksman", -- this is a markdown lsp
  "ocamllsp",
  -- "powershell_es",
  "pyright",
  "pylsp",
  -- "r_language_server",
  "ruff",
  -- "rust_analyzer",
  "sqls",
  "taplo", -- toml toolkit written in rust
  "zls",
}

return {
  {
    "mason-org/mason.nvim",
    cmd = { "Mason", "MasonInstall", "MasonInstallAll", "MasonUninstall", "MasonUninstallAll", "MasonLog" },
    opts = {
      ui = {
        icons = {
          package_installed = "",
          package_pending = "➜",
          package_uninstalled = "✗",
        },
      },
    },
  },
  {
    "mason-org/mason-lspconfig.nvim",
    opts_extend = { "ensure_installed" },
    opts = { ensure_installed = servers },
  },
}
