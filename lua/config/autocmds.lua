-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
-- Add any additional autocmds here

-- MY CUSTOM AUTOCMDS

-- Temporary workaround for neo-tree.nvim#2114. Remove after the upstream fix.
-- Track only the visible placeholder from a single directory argument at startup.
if vim.fn.argc() == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
  local group = vim.api.nvim_create_augroup("NeoTreeStartupPlaceholder", { clear = true })
  local placeholder, changedtick
  local finished = false

  local function is_empty(buf)
    return vim.api.nvim_buf_is_valid(buf)
      and vim.api.nvim_buf_is_loaded(buf)
      and vim.bo[buf].buflisted
      and vim.bo[buf].buftype == ""
      and vim.api.nvim_buf_get_name(buf) == ""
      and not vim.bo[buf].modified
      and vim.api.nvim_buf_line_count(buf) == 1
      and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ""
  end

  local function capture_placeholder()
    if finished or placeholder then
      return
    end
    local tree_visible = false
    local candidates = {}
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if vim.api.nvim_win_get_config(win).relative == "" then
        local buf = vim.api.nvim_win_get_buf(win)
        tree_visible = tree_visible or vim.bo[buf].filetype == "neo-tree"
        if is_empty(buf) then
          candidates[buf] = true
        end
      end
    end
    local bufs = vim.tbl_keys(candidates)
    if tree_visible and #bufs == 1 then
      placeholder = bufs[1]
      changedtick = vim.api.nvim_buf_get_changedtick(placeholder)
    end
  end

  -- VeryLazy can load this file before or after Neo-tree opens its sidebar.
  vim.schedule(capture_placeholder)
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "neo-tree",
    callback = function()
      vim.schedule(capture_placeholder)
    end,
  })
  vim.api.nvim_create_autocmd("BufEnter", {
    group = group,
    callback = function(args)
      if vim.bo[args.buf].buftype ~= "" or vim.fn.filereadable(vim.api.nvim_buf_get_name(args.buf)) ~= 1 then
        return
      end
      finished = true
      vim.api.nvim_del_augroup_by_id(group)
      vim.schedule(function()
        if
          placeholder
          and is_empty(placeholder)
          and vim.api.nvim_buf_get_changedtick(placeholder) == changedtick
          and #vim.fn.win_findbuf(placeholder) == 0
        then
          vim.api.nvim_buf_delete(placeholder, {})
        end
      end)
    end,
  })
end
-- + end of temporary workaround for neo-tree.nvim#2114

-- change linenumbering to relative except for current line
-- but switch to absolute in INSERT mode
vim.cmd([[
augroup numbertoggle
 autocmd!
 autocmd BufEnter,FocusGained,InsertLeave,WinEnter * if &nu && mode() != "i"  | set rnu    | endif
 autocmd BufLeave,FocusLost,InsertEnter,WinLeave   * if &nu                   | set nornu  | endif
augroup END
]])

-- set terminal options to make it look more like a terminal
vim.cmd([[
augroup neovim_terminal
    autocmd!
    " Enter Terminal-mode (insert) automatically
    autocmd TermOpen * startinsert
    " Disables number lines on terminal buffers
    autocmd TermOpen * :set nonumber norelativenumber
    " allows you to use Ctrl-c on terminal window
    autocmd TermOpen * nnoremap <buffer> <C-c> i<C-c>
augroup END
]])

-- handling E21 error modifiable is off in dashbboard
-- caused by the terminals section on line 46 in snack.lua, that is needed
-- to be able to show short git info when opening nvim w dashboard in git repository folder
vim.api.nvim_create_autocmd("FileType", {
  pattern = "snacks_dashboard",
  callback = function()
    vim.cmd("stopinsert")
  end,
})

vim.api.nvim_create_autocmd("BufReadCmd", {
  pattern = { "*.png", "*.jpg", "*.jpeg", "*.gif", "*.webp" },
  callback = function()
    local filename = vim.fn.shellescape(vim.api.nvim_buf_get_name(0))
    vim.cmd("silent !eyestalk " .. filename .. " &")
    vim.cmd("let tobedeleted = bufnr('%') | b# | exe \"bd! \" . tobedeleted")
  end,
})

-- how to open binary files
vim.api.nvim_create_autocmd("BufReadCmd", {
  pattern = "*.pdf",
  callback = function()
    local filename = vim.fn.shellescape(vim.api.nvim_buf_get_name(0))
    vim.cmd("silent !mupdf " .. filename .. " &")
    vim.cmd("let tobedeleted = bufnr('%') | b# | exe \"bd! \" . tobedeleted")
  end,
})

-- NOTE: This ensures that when exiting NeoVim, Zellij returns to normal mode
vim.api.nvim_create_autocmd("VimLeave", {
  pattern = "*",
  command = "silent !zellij action switch-mode normal",
})
