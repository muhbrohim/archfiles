-- lua/plugins/telescope.lua
---@type LazySpec
return {
    "nvim-telescope/telescope.nvim",
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-tree/nvim-web-devicons",
    },
    cmd = "Telescope",
    keys = {
        -- Find group  <leader>f*
        { "<leader>ff", function() require("telescope.builtin").find_files() end, desc = "Find: files" },
        { "<leader>fg", function() require("telescope.builtin").live_grep() end,  desc = "Find: grep" },
        { "<leader>fb", function() require("telescope.builtin").buffers() end,    desc = "Find: buffers" },
        { "<leader>fh", function() require("telescope.builtin").help_tags() end,  desc = "Find: help" },
        { "<leader>fr", function() require("telescope.builtin").oldfiles() end,   desc = "Find: recent files" },
        { "<leader>fk", function() require("telescope.builtin").keymaps() end,    desc = "Find: keymaps" },
        { "<leader>fc", function() require("telescope.builtin").commands() end,   desc = "Find: commands" },
        { "<leader>fd", function() require("telescope.builtin").diagnostics() end, desc = "Find: diagnostics" },
        { "<leader>fs", function() require("telescope.builtin").lsp_document_symbols() end, desc = "Find: symbols (doc)" },
        { "<leader>fp", "<cmd>Telescope registers<cr>", desc = "Find: registers (clipboard history)" },

        -- Buffer close picker (replaces AstroNvim heirline picker)
        {
            "<leader>bd",
            function()
                require("telescope.builtin").buffers({
                    attach_mappings = function(_, m)
                        local actions = require("telescope.actions")
                        m({ "i", "n" }, "<CR>", actions.delete_buffer)
                        return true
                    end,
                })
            end,
            desc = "Buffer: close (picker)",
        },
    },
    opts = {
        defaults = {
            prompt_prefix     = "  ",
            selection_caret   = " ",
            path_display      = { "smart" },
            mappings = {
                i = {
                    ["<C-j>"] = function(...) return require("telescope.actions").move_selection_next(...) end,
                    ["<C-k>"] = function(...) return require("telescope.actions").move_selection_previous(...) end,
                },
            },
        },
        pickers = {
            find_files = { hidden = true },
        },
    },
}
