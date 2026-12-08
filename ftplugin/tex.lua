vim.opt_local.wrap = true
vim.opt_local.linebreak = true
vim.opt_local.conceallevel = 1

local function feed(keys)
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), "n", false)
end

-- Enter in einer \item-Zeile beginnt das nächste \item.
-- Enter auf einem leeren \item direkt vor \end{…} beendet die Liste.
vim.keymap.set("i", "<CR>", function()
    local line = vim.api.nvim_get_current_line()
    local row = vim.api.nvim_win_get_cursor(0)[1]
    local next_line = vim.api.nvim_buf_get_lines(0, row, row + 1, false)[1] or ""

    if line:match("^%s*\\item%s*$") and next_line:match("^%s*\\end{") then
        local indent = next_line:match("^%s*")
        vim.api.nvim_buf_set_lines(0, row - 1, row + 1, false, { next_line, indent })
        vim.api.nvim_win_set_cursor(0, { row + 1, #indent })
    elseif line:match("^%s*\\item") then
        feed("<CR>\\item ")
    else
        feed("<CR>")
    end
end, { buffer = true, desc = "Neues \\item in Listen" })
