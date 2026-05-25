-- lua/plugins/autopairs.lua
---@type LazySpec
return {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {
        check_ts        = true,        -- treesitter-aware
        fast_wrap       = {},
        disable_filetype = { "TelescopePrompt" },
    },
}
