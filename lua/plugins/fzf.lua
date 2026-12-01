return {
  "ibhagwan/fzf-lua",
  opts = function(_, opts)
    local ui_select = opts.ui_select
    opts.ui_select = function(ui_opts, items)
      local picker_opts = ui_select(ui_opts, items)
      if ui_opts.prompt == "Open Iron REPL:" then
        picker_opts.winopts.height = 10
      end
      return picker_opts
    end
  end,
}
