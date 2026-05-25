-- lua/plugins/colorscheme.lua
---@type LazySpec
return {
    -- Active default
    {
        "catppuccin/nvim",
        name = "catppuccin",
        lazy = false,
        priority = 1000,
        opts = {
            flavour = "mocha",
            transparent_background = false,
            term_colors = true,
            integrations = {
                treesitter = true,
                native_lsp = { enabled = true },
                mason      = true,
                gitsigns   = true,
                telescope  = { enabled = true },
                neotree    = true,
                which_key  = true,
                blink_cmp  = true,
            },
        },
        config = function(_, opts)
            require("catppuccin").setup(opts)
            -- Do not activate here; tokyonight is the default and will call colorscheme.
        end,
    },

    -- Default active colorscheme
    {
        "folke/tokyonight.nvim",
        lazy = false,
        priority = 1000,
        opts = {
            style       = "night",
            transparent = false,
            styles      = { sidebars = "normal", floats = "normal" },
        },
        config = function(_, opts)
            require("tokyonight").setup(opts)
            vim.cmd.colorscheme("tokyonight-night")
        end,
    },
}
