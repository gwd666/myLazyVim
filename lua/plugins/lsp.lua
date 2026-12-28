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
      ["*"] = {
        keys = {
          { "<c-k>", false, mode = "i" },
          {
            "<c-o>",
            function()
              vim.lsp.buf.signature_help()
            end,
            mode = "i",
            desc = "LSP Signature Help",
            has = "signatureHelp",
          },
        },
      },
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
              and ((vim.uv or vim.loop).fs_stat(path .. "/.luarc.json") or (vim.uv or vim.loop).fs_stat(path .. "/.luarc.jsonc"))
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
}
