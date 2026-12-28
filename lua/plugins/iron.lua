return {
  {
    "hkupty/iron.nvim",
    -- note that `init` will disable lazy-loading!
    init = function()
      local iron = require("iron.core")
      -- local view = require("iron.view")
      local common = require("iron.fts.common")

      -- Helper function to dynamically ask for model/extra flags on startup
      local function get_dynamic_codex_cmd()
        local cmd = { "codex" }
        -- Prompts you at the bottom of the screen when launching the REPL
        local status, args_str = pcall(vim.fn.input, "Codex extra flags (optional): ")
        if status and args_str and args_str ~= "" then
          -- Split the arguments by space and inject them cleanly into the command table
          for word in string.gmatch(args_str, "%S+") do
            table.insert(cmd, word)
          end
        end
        return cmd
      end

      iron.setup({
        -- add the other options if you want
        config = {
          -- Whether a repl should be discarded or not
          scratch_repl = true,
          -- Your repl definitions come here
          repl_definition = {
            codex = {
              command = get_dynamic_codex_cmd,
              format = common.bracketed_paste, -- Prevents line breaks from triggering an auto-Enter
            },
            sh = {
              -- Can be a table or a function that
              -- returns a table (see below)
              command = { "bash" },
            },
            julia = {
              command = { "julia" },
            },
            python = {
              command = { "ipython" },
              format = require("iron.fts.common").bracketed_paste,
            },
            r = {
              command = { "radian" }, -- or { "R" }
              format = require("iron.fts.common").bracketed_paste,
            },
            -- Custom setups for writing your AI agent prompts
            markdown = {
              command = get_dynamic_codex_cmd,
              format = common.bracketed_paste, -- Prevents line breaks from triggering an auto-Enter
            },
            text = {
              command = get_dynamic_codex_cmd,
              format = common.bracketed_paste, -- Prevents line breaks from triggering an auto-Enter
            },
          },
          -- How the repl window will be displayed
          -- See below for more information
          repl_open_cmd = "vertical botright 80 split",
        },
        -- Iron doesn't set keymaps by default anymore.
        -- You can set them here or manually add keymaps to the functions in iron.core
        keymaps = { -- keymaps are managed in keymaps.lua
          send_motion = "<space>rc",
          visual_send = "<space>rc",
          -- iron repl open repl
          send_file = "<space>ra", -- rf is reserved for repl start so using a for all
          send_line = "<space>rl", -- this will also open a Repl terminal in case it's  not already open
          send_until_cursor = "<space>ru",
          send_mark = "<space>rms",
          mark_motion = "<space>rmc",
          mark_visual = "<space>rmc",
          remove_mark = "<space>rmd",
          cr = "<space>r<cr>",
          interrupt = "<space>r<space>",
          exit = "<space>rq",
          clear = "<space>rx",
        },
        -- If the highlight is on, you can change how it looks
        -- For the available options, check nvim_set_hl
        highlight = {
          italic = true,
        },
        ignore_blank_lines = true, -- ignore blank lines when sending visual select lines
      })

      vim.api.nvim_create_autocmd("FileType", {
        pattern = "iron",
        callback = function(event)
          vim.keymap.set("n", "<leader>rq", function()
            local job = vim.b[event.buf].terminal_job_id
            if job then
              vim.api.nvim_chan_send(job, "\004")
            end
          end, { buffer = event.buf, desc = "Iron: exit this REPL" })
        end,
      })

      -- Keep the chooser on the command: config/keymaps.lua also maps <leader>rf
      -- to IronRepl later during startup.
      vim.api.nvim_create_user_command("IronRepl", function(opts)
        local source = vim.api.nvim_get_current_buf()
        if vim.bo[source].buftype ~= "" or vim.bo[source].binary then
          vim.notify("Iron: select a text file buffer", vim.log.levels.WARN)
          return
        end
        for _, line in ipairs(vim.api.nvim_buf_get_lines(source, 0, -1, false)) do
          -- Neovim represents embedded NUL bytes as newlines within buffer lines.
          if line:find("\n", 1, true) or line:find("\0", 1, true) then
            vim.notify("Iron: binary buffers are not supported", vim.log.levels.WARN)
            return
          end
        end

        local function open_repl(choice)
          if not choice or not vim.api.nvim_buf_is_valid(source) then
            return
          end
          vim.api.nvim_buf_call(source, function()
            if iron.repl_for(choice) then
              iron.attach(choice, source)
            end
          end)
        end

        -- Preserve explicit commands such as :IronRepl python.
        if opts.fargs[1] then
          open_repl(opts.fargs[1])
          return
        end

        local ft = vim.bo[source].filetype
        local options = {}
        -- Avoid indexing Iron's fallback metatable for unsupported filetypes.
        local definition = rawget(require("iron.config").repl_definition, ft)
        if not definition and require("iron.fts")[ft] then
          local ok, native = pcall(require("iron.providers").first_matching_binary, ft)
          definition = ok and native or nil
        end
        if ft ~= "codex" and definition and definition.command ~= get_dynamic_codex_cmd then
          local cmd = definition.command
          if type(cmd) == "function" or (type(cmd) == "table" and vim.fn.executable(cmd[1]) == 1) then
            table.insert(options, ft)
          end
        end
        table.insert(options, "codex")
        vim.ui.select(options, {
          prompt = "Open Iron REPL:",
          format_item = function(ft)
            return ft == "codex" and "Codex CLI" or ft .. " REPL"
          end,
        }, open_repl)
      end, {
        nargs = "?",
        force = true,
        desc = "Iron: choose Codex CLI or a filetype REPL",
        complete = function(partial)
          local fts = vim.tbl_extend("force", require("iron.fts"), require("iron.config").repl_definition)
          return vim.tbl_filter(function(ft)
            return ft:sub(1, #partial) == partial
          end, vim.tbl_keys(fts))
        end,
      })
      vim.keymap.set("n", "<leader>rf", "<cmd>IronRepl<cr>", { desc = "Iron: choose REPL" })
    end,
  },
}

-- return {
--   {
--     "hkupty/iron.nvim",
--     -- note that `init` will disable lazy-loading!
--     init = function()
--       local iron = require("iron.core")
--       local view = require("iron.view")
--       iron.setup({
--         -- add the other options if you want
--         config = {
--           -- Whether a repl should be discarded or not
--           scratch_repl = true,
--           -- Your repl definitions come here
--           repl_definition = {
--             sh = {
--               -- Can be a table or a function that
--               -- returns a table (see below)
--               command = { "zsh" },
--             },
--             julia = {
--               command = { "julia" },
--             },
--           },
--           -- How the repl window will be displayed
--           -- See below for more information
--           repl_open_cmd = "vertical botright 80 split",
--         },
--         -- Iron doesn't set keymaps by default anymore.
--         -- You can set them here or manually add keymaps to the functions in iron.core
--         keymaps = { -- keymaps are managed in keymaps.lua
--           send_motion = "<space>kc",
--           visual_send = "<space>rc",
--           send_file = "<space>ra", -- rf is reserved for repl start so using a for all
--           send_line = "<space>rl",
--           send_until_cursor = "<space>ru",
--           send_mark = "<space>rm",
--           mark_motion = "<space>mc",
--           mark_visual = "<space>mc",
--           remove_mark = "<space>md",
--           cr = "<space>r<cr>",
--           interrupt = "<space>r<space>",
--           exit = "<space>rq",
--           clear = "<space>rx",
--         },
--         -- If the highlight is on, you can change how it looks
--         -- For the available options, check nvim_set_hl
--         highlight = {
--           italic = true,
--         },
--         ignore_blank_lines = true, -- ignore blank lines when sending visual select lines
--       })
--     end,
--   },
-- }
