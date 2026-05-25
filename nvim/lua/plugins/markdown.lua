-- lua/plugins/markdown.lua
---@type LazySpec
return {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    dependencies = {
        "nvim-treesitter/nvim-treesitter",
        "nvim-tree/nvim-web-devicons",
    },
    opts = {
        file_types = { "markdown" },
        heading = {
            enabled = true,
            sign = true,
            icons = { "█ ", "██ ", "███ ", "████ ", "█████ ", "██████ " },
        },
        code = {
            enabled = true,
            sign = true,
            style = "full",
            border = "thin",
        },
        bullet = { enabled = true },
        checkbox = { enabled = true },
        pipe_table = { enabled = true, style = "full" },
    },
    config = function(_, opts)
        require("render-markdown").setup(opts)
        vim.keymap.set("n", "<leader>mr", "<cmd>RenderMarkdown toggle<cr>",
            { desc = "Markdown: toggle render" })
    end,
}
