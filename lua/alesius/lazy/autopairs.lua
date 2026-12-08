return {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {
        -- tex: brackets are handled by the LuaSnip snippets
        disable_filetype = { "TelescopePrompt", "spectre_panel", "tex" },
    }
}
