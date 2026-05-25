-- lua/plugins/neotree.lua
---@type LazySpec
return {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-tree/nvim-web-devicons",
        "MunifTanjim/nui.nvim",
    },
    cmd = "Neotree",
    keys = {
        { "<leader>e", "<cmd>Neotree toggle<cr>", desc = "Explorer: toggle Neo-tree" },
        { "<leader>o", "<cmd>Neotree focus<cr>",  desc = "Explorer: focus Neo-tree" },
    },
    opts = {
        close_if_last_window = true,
        window = {
            width = 32,
            mappings = {
                ["<Right>"] = "toggle_node",
                ["<Left>"]  = "close_node",
                ["<CR>"]    = "open",
            },
        },
        filesystem = {
            group_empty_dirs       = true,
            follow_current_file    = { enabled = true },
            hijack_netrw_behavior  = "open_current",
            use_libuv_file_watcher = true,
        },
    },
}
