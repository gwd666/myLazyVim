-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- set to `true` to follow the main branch
-- you need to have a working rust toolchain to build the plugin
-- in this case.
vim.g.lazyvim_blink_main = false

vim.cmd("set scrolloff=2") -- number of lines to keep above/below cursor when scrolling

-- change linenumbering to relative except for current line
-- but switch to absolute in INSERT mode
vim.cmd([[
augroup numbertoggle
 autocmd!
 autocmd BufEnter,FocusGained,InsertLeave,WinEnter * if &nu && mode() != "i"  | set rnu    | endif
 autocmd BufLeave,FocusLost,InsertEnter,WinLeave   * if &nu                   | set nornu  | endif
augroup END
]])

-- share clipboard with system clipboard
vim.opt.clipboard = "unnamedplus"

-- ignore case when searching
vim.cmd("set ignorecase")

-- ignore cse if pattern is only lowercase - if there's a capital letter in the search, it's case-sensitive
vim.cmd("set smartcase")

-- set terminal options to make it look more like a terminal ie no line numbers
vim.cmd([[
augroup neovim_terminal
    autocmd!
    " Disables number lines on terminal buffers
    autocmd TermOpen * :set nonumber norelativenumber
    " allows you to use Ctrl-c on terminal window
    autocmd TermOpen * nnoremap <buffer> <C-c> i<C-c>
augroup END
]])

vim.api.nvim_create_autocmd("TermOpen", {
  group = "neovim_terminal",
  desc = "Enter Terminal mode only for a focused terminal",
  callback = function(event)
    -- Dashboard widgets create terminals in the background. Wait until their
    -- buffer context has been restored before checking the actual focus.
    vim.schedule(function()
      if
        vim.api.nvim_buf_is_valid(event.buf)
        and vim.api.nvim_get_current_buf() == event.buf
        and vim.bo[event.buf].buftype == "terminal"
        and vim.bo[event.buf].filetype ~= "snacks_dashboard"
        and vim.api.nvim_win_get_config(0).focusable ~= false
      then
        vim.cmd("startinsert")
      end
    end)
  end,
})

-- make j and l move to prev/next line
vim.opt.whichwrap = "<>[],hl,b,s"

-- activate nice arrows for linebreak
vim.cmd("set listchars+=eol:↲")

-- customize better ws
vim.cmd("let g:better_whitespace_operator='_s'") -- <leader>s is alrealy taken in LazyVim

-- menans you can do <numbber>_s<space> to strip ws on number lines, _s<motion> on lines affected by motion
-- _sip will clean on current paragraph, etc
vim.keymap.set("n", "_ws", ":ToggleWhitespace<CR>", { silent = false, desc = "Toggle show Whitespace" })
vim.cmd("let g:better_whitespace_ctermcolor='Gray'")
vim.cmd("let g:better_whitespace_guicolor='Gray'")
vim.cmd("let g:better_whitespace_skip_emptylines=1") -- don't  bother with empty lines other pliugin will handle that
-- vim.cmd("let g:stip_whitespace_on_save=1") -- this would disable stripping ws on save
-- highlight ws that precedes Tabs, plugin cannot remove those,
-- BUT you can try to fix indentation by slecting and hitting '=' key!
vim.cmd("let g:show_spaces_that_precede_tabs=1")

-- send-to-term options for multiline text eg IPython etc
-- this is no longer installed! using iron.repl for now
-- vim.cmd([[
--   let g:send_multiline = {
--   \    'ipy': {'begin':"\e[200~", 'end':"\e[201~\n", 'newline':"\n"},
--   \    'r': {'begin':"\e[200~", 'end':"\e[201~\n", 'newline':"\n"},
--   \    'jl': {'begin':"\e[200~", 'end':"\e[201~\n", 'newline':"\n"},
--   \}
-- ]])
