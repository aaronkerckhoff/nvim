return {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
        -- LaTeX: Ergebnis des letzten Kompilierens; bei einem Fehler bleibt das PDF stehen
        local function vimtex_status()
            if vim.fn.exists("b:vimtex") == 0 then return -1 end
            return vim.fn.eval("get(get(b:vimtex, 'compiler', {}), 'status', -1)")
        end
        local vimtex_labels = { [1] = "TeX …", [2] = "TeX ✓", [3] = "TeX ✗ Fehler (\\le)" }
        local vimtex_component = {
            function() return vimtex_labels[vimtex_status()] or "" end,
            color = function() return vimtex_status() == 3 and "DiagnosticError" or nil end,
        }

        require('lualine').setup {
            options = {
                icons_enabled = true,
                theme = 'auto',
                component_separators = { left = '', right = ''},
                section_separators = { left = '', right = ''},
                disabled_filetypes = {
                    statusline = {},
                    winbar = {},
                },
                ignore_focus = {},
                always_divide_middle = true,
                globalstatus = false,
                refresh = {
                    statusline = 1000,
                    tabline = 1000,
                    winbar = 1000,
                }
            },
            sections = {
                lualine_a = {'mode'},
                lualine_b = {'branch', 'diff', 'diagnostics'},
                lualine_c = {'filename'},
                lualine_x = {vimtex_component, 'filetype'},
                lualine_y = {'progress'},
                lualine_z = {'location'}
            },
            inactive_sections = {
                lualine_a = {},
                lualine_b = {},
                lualine_c = {'filename'},
                lualine_x = {'location'},
                lualine_y = {},
                lualine_z = {}
            },
            tabline = {},
            winbar = {},
            inactive_winbar = {},
            extensions = {}
        }
    end
}
