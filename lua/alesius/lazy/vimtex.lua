return {
    "lervag/vimtex",
    lazy = false,
    init = function()
        vim.g.vimtex_view_method = "skim"
        vim.g.vimtex_quickfix_mode = 0
        -- Compile each lecture/sheet on its own instead of the whole skript.tex
        vim.g.vimtex_subfile_start_local = 1
    end
}
