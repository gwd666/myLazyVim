return {
  "neovim/nvim-lspconfig",
  dependencies = { "saghen/blink.cmp" },

  init = function()
    vim.api.nvim_create_user_command("LspHealth", function()
      vim.cmd("checkhealth vim.lsp")
    end, { desc = "Check Neovim LSP health" })

    vim.api.nvim_create_user_command("LspLog", function()
      vim.cmd("tabnew " .. vim.lsp.log.get_filename())
    end, { desc = "Open Neovim LSP log" })

    vim.api.nvim_create_user_command("LspAttached", function()
      local clients = vim.lsp.get_clients({ bufnr = 0 })
      local names = vim.tbl_map(function(client)
        return client.name
      end, clients)

      if #names == 0 then
        vim.notify("No LSP clients attached to current buffer", vim.log.levels.INFO, { title = "LspAttached" })
        return
      end

      vim.notify(table.concat(names, ", "), vim.log.levels.INFO, { title = "LspAttached" })
    end, { desc = "Show LSP clients attached to current buffer" })

    local lsp_keymap_group = vim.api.nvim_create_augroup("custom_lsp_insert_mappings", { clear = true })
    vim.api.nvim_create_autocmd("LspAttach", {
      group = lsp_keymap_group,
      callback = function(args)
        local bufnr = args.buf
        local client = vim.lsp.get_client_by_id(args.data.client_id)

        pcall(vim.keymap.del, "i", "<C-k>", { buffer = bufnr })
        vim.keymap.set("i", "<C-k>", "<Up>", { buffer = bufnr, noremap = true, silent = true, desc = "Move cursor up" })

        if client and client.server_capabilities.signatureHelpProvider then
          vim.keymap.set("i", "<C-o>", function()
            vim.lsp.buf.signature_help()
          end, { buffer = bufnr, noremap = true, silent = true, desc = "LSP Signature Help" })
        end
      end,
    })

    vim.cmd([[autocmd! ColorScheme * highlight NormalFloat guibg=#1f2335]])
    vim.cmd([[autocmd! ColorScheme * highlight FloatBorder guifg=grey guibg=#1f2335]])
    vim.cmd([[autocmd! ColorScheme * highlight FloatTitle guifg=grey guibg=#1f2335]])

    local border = {
      { "🭽", "FloatBorder" },
      { "▔", "FloatBorder" },
      { "🭾", "FloatBorder" },
      { "▕", "FloatBorder" },
      { "🭿", "FloatBorder" },
      { "▁", "FloatBorder" },
      { "🭼", "FloatBorder" },
      { "▏", "FloatBorder" },
    }

    -- Neovim 0.13 configures these floats through the buffer functions.
    local hover = vim.lsp.buf.hover
    local hover_opts = {
      border = border,
      max_width = 80,
      max_height = 20,
      relative = "cursor",
    }
    vim.lsp.buf.hover = function(opts)
      return hover(vim.tbl_deep_extend("force", {}, hover_opts, opts or {}))
    end

    local signature_help = vim.lsp.buf.signature_help
    vim.lsp.buf.signature_help = function(opts)
      return signature_help(vim.tbl_deep_extend("force", {}, { border = border }, opts or {}))
    end
  end,

  opts = {
    servers = {
      ocamllsp = {
        mason = false,
      },
      julials = {
        mason = false,
        cmd = {
          "julia",
          "--project=" .. vim.fn.expand("~/.julia/environments/nvim-lspconfig"),
          "--startup-file=no",
          "--history-file=no",
          "-e",
          [[
            using LanguageServer, SymbolServer, StaticLint
            depot_path = get(ENV, "JULIA_DEPOT_PATH", "")
            project_path = let
                dirname(something(
                    Base.load_path_expand((
                        p = get(ENV, "JULIA_PROJECT", nothing);
                        p === nothing ? nothing : isempty(p) ? nothing : p
                    )),
                    Base.current_project(),
                    get(Base.load_path(), 1, nothing),
                    Base.load_path_expand("@v#.#"),
                ))
            end
            @info "Running language server" VERSION pwd() project_path depot_path
            server = LanguageServer.LanguageServerInstance(stdin, stdout, project_path, depot_path)
            server.runlinter = true
            run(server)
          ]],
        },
        filetypes = {
          "julia",
          "juliamarkdown",
          "juliamarkdown.pandoc",
          "juliamarkdown.latex",
          "juliamarkdown.html",
        },
      },
      lua_ls = {
        on_init = function(client)
          if client.workspace_folders then
            local path = client.workspace_folders[1].name
            if
              path ~= vim.fn.stdpath("config")
              and (
                (vim.uv or vim.loop).fs_stat(path .. "/.luarc.json")
                or (vim.uv or vim.loop).fs_stat(path .. "/.luarc.jsonc")
              )
            then
              return
            end
          end

          client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
            runtime = {
              version = "LuaJIT",
            },
            workspace = {
              checkThirdParty = false,
              library = {
                vim.env.VIMRUNTIME,
              },
            },
          })
        end,
        settings = {
          Lua = {},
        },
      },
    },
    setup = {
      julials = function(_, opts)
        vim.lsp.config("julials", opts)
        vim.lsp.enable("julials")
        return true
      end,
      rust_analyzer = function()
        return true
      end,
    },
  },

  keys = {
    { "<C-k>", false, mode = "i" },
    {
      "<C-o>",
      function()
        vim.lsp.buf.signature_help()
      end,
      mode = "i",
      desc = "LSP Signature Help",
    },
  },
}

-- trying to remap lsp signature_help from C-k to C-o
-- return {
--   "neovim/nvim-lspconfig",
--   dependencies = { "saghen/blink.cmp" },
--   opts = {
--     -- LSP keymaps
--     keys = {
--       -- Disable <C-k> for signature help in insert mode
--       { "<C-k>", mode = "i", false },
--       -- Add <C-o> for signature help in insert mode
--       {
--         "<C-o>",
--         function()
--           vim.lsp.buf.signature_help()
--         end,
--         mode = "i",
--         desc = "Signature Help",
--         has = "SignatureHelp",
--       },
--     },
--     setup = {
--       rust_analyzer = function()
--         return true
--       end,
--     },
--   },
--
--   init = function()
--     lspconfig = require("lspconfig")
--     -- have a look at https://github.com/neovim/nvim-lspconfig/wiki/UI-Customization
--     -- for customization of the floating window borders etc.
--     vim.cmd([[autocmd! ColorScheme * highlight NormalFloat guibg=#1f2335]])
--     vim.cmd([[autocmd! ColorScheme * highlight FloatBorder guifg=grey guibg=#1f2335]])
--     vim.cmd([[autocmd! ColorScheme * highlight FloatTitle guifg=grey guibg=#1f2335]])
--
--     local border = {
--       { "🭽", "FloatBorder" },
--       { "▔", "FloatBorder" },
--       { "🭾", "FloatBorder" },
--       { "▕", "FloatBorder" },
--       { "🭿", "FloatBorder" },
--       { "▁", "FloatBorder" },
--       { "🭼", "FloatBorder" },
--       { "▏", "FloatBorder" },
--     }
--     -- LSP settings (for overriding per client) -
--     -- start by defining a local handler table
--     local handlers = {
--       ["textDocument/hover"] = vim.lsp.with(vim.lsp.handlers.hover, { border = border }),
--       -- ["textDocmumen/functionInfo"] = vim.lsp.with(vim.lsp.handlers.hover, { border = "single"}),
--       ["textDocmumen/functionInfo"] = vim.lsp.with(vim.lsp.handlers.hover, { border = border }),
--       ["textDocument/signatureHelp"] = vim.lsp.with(vim.lsp.handlers.signature_help, { border = border }),
--     }
--
--     -- Change border of documentation hover window, See https://github.com/neovim/neovim/pull/13998.
--     local lsp = vim.lsp -- comment this out and use vim.lsp instead
--     vim.lsp.handlers["textDocument/hover"] = vim.lsp.with(vim.lsp.handlers.hover, {
--       border = border, -- "single", -- "rounded",
--     })
--
--     -- ############################################################################
--     lspconfig.julials.setup({
--       filetypes = {
--         "julia",
--         "juliamarkdown",
--         "juliamarkdown.pandoc",
--         "juliamarkdown.latex",
--         "juliamarkdown.html",
--       },
--       on_attach = on_attach,
--       handlers = handlers,
--       -- commenting out root-dir for julia lsp seems to work without it
--       -- and it seems to be causing issues with other functionnality
--       -- root_dir = lspconfig.util.root_pattern("Project.toml", "JuliaProject.toml", ".git", vim.fn.getcwd()),
--     })
--
--     -- lua lsp setup if major usage is with Neovim
--     require("lspconfig").lua_ls.setup({
--       on_init = function(client)
--         if client.workspace_folders then
--           local path = client.workspace_folders[1].name
--           if
--             path ~= vim.fn.stdpath("config")
--             and (vim.loop.fs_stat(path .. "/.luarc.json") or vim.loop.fs_stat(path .. "/.luarc.jsonc"))
--           then
--             return
--           end
--         end
--
--         client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
--           runtime = {
--             -- Tell the language server which version of Lua you're using
--             -- (most likely LuaJIT in the case of Neovim)
--             version = "LuaJIT",
--           },
--           -- Make the server aware of Neovim runtime files
--           workspace = {
--             checkThirdParty = false,
--             library = {
--               vim.env.VIMRUNTIME,
--               -- Depending on the usage, you might want to add additional paths here.
--               -- "${3rd}/luv/library"
--               -- "${3rd}/busted/library",
--             },
--             -- or pull in all of 'runtimepath'. NOTE: this is a lot slower and will cause issues when working on your own configuration (see https://github.com/neovim/nvim-lspconfig/issues/3189)
--             -- library = vim.api.nvim_get_runtime_file("", true)
--           },
--         })
--       end,
--       settings = {
--         Lua = {},
--       },
--     })
--   end,
-- }
