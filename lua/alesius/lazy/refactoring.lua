return {
    "ThePrimeagen/refactoring.nvim",
    dependencies = {
        "lewis6991/async.nvim",
        "nvim-lua/plenary.nvim",
        "nvim-treesitter/nvim-treesitter",
    },
    lazy = false,
    config = function()
        require("refactoring").setup()
    end,

    keys = {
        { "<leader>re", "<cmd>Refactor extract<CR>", mode = "v", desc = "Extract function" },
        { "<leader>rf", "<cmd>Refactor extract_to_file<CR>", mode = "v", desc = "Extract function to file" },
        { "<leader>rv", "<cmd>Refactor extract_var<CR>", mode = "v", desc = "Extract variable" },
        { "<leader>rb", "<cmd>Refactor extract_block<CR>", mode = "n", desc = "Extract block" },
        { "<leader>rbf", "<cmd>Refactor extract_block_to_file<CR>", mode = "n", desc = "Extract block to file" },
    },
}
