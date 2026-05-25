-- lua/plugins/statusline.lua
---@type LazySpec
return {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
        options = {
            theme              = "catppuccin-mocha",
            globalstatus       = true,
            section_separators = { left = "", right = "" },
            component_separators = { left = "│", right = "│" },
            disabled_filetypes = {
                statusline = { "neo-tree", "dashboard" },
            },
        },
        sections = {
            lualine_a = { "mode" },
            lualine_b = { "branch", "diff", "diagnostics" },
            lualine_c = { { "filename", path = 1 } },
            lualine_x = { "filetype", "encoding", "fileformat" },
            lualine_y = { "progress" },
            lualine_z = { "location" },
        },
    },
}
