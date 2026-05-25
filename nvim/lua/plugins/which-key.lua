-- lua/plugins/which-key.lua
---@type LazySpec
return {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
        preset = "modern",
        delay  = 300,
        spec = {
            { "<leader>b", group = "Buffer" },
            { "<leader>c", group = "COBOL",     mode = { "n", "v" } },
            { "<leader>f", group = "Find" },
            { "<leader>g", group = "Git" },
            { "<leader>l", group = "LSP" },
            { "<leader>s", group = "Slicer",    mode = { "n", "x" } },
            { "<leader>v", group = "View" },
            { "<leader>w", group = "Window" },
        },
    },
    keys = {
        { "<leader>?", function() require("which-key").show({ global = false }) end, desc = "Which-key: buffer keys" },
    },
}
