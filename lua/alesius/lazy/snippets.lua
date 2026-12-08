return {
    "L3MON4D3/LuaSnip",
    dependencies = { "rafamadriz/friendly-snippets" },
    config = function()
        local ls = require("luasnip")

        ls.setup({
            enable_autosnippets = true,
            -- Select text, press <Tab>, then type a snippet trigger to wrap it
            cut_selection_keys = "<Tab>",
            update_events = "TextChanged,TextChangedI",
        })

        -- friendly-snippets' LaTeX set would clash with our own
        require("luasnip.loaders.from_vscode").lazy_load({ exclude = { "tex" } })
        require("luasnip.loaders.from_lua").lazy_load({ paths = { vim.fn.stdpath("config") .. "/LuaSnip" } })

        vim.keymap.set({ "i", "s" }, "<Tab>", function()
            if ls.expand_or_locally_jumpable() then
                ls.expand_or_jump()
            else
                vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Tab>", true, false, true), "n", false)
            end
        end, { silent = true, desc = "Snippet erweitern / springen" })

        vim.keymap.set({ "i", "s" }, "<S-Tab>", function()
            if ls.locally_jumpable(-1) then
                ls.jump(-1)
            end
        end, { silent = true, desc = "Snippet zurückspringen" })
    end
}
