-- lua/plugins/completion.lua
---@type LazySpec
return {
    "saghen/blink.cmp",
    version = "*",                  -- use latest release with prebuilt binary
    event = { "InsertEnter", "CmdlineEnter" },
    dependencies = { "L3MON4D3/LuaSnip", version = "v2.*" },
    opts = {
        snippets = { preset = "luasnip" },

        keymap = {
            preset = "default",
            ["<CR>"]    = { "accept", "fallback" },
            ["<Tab>"]   = { "snippet_forward",  "fallback" },
            ["<S-Tab>"] = { "snippet_backward", "fallback" },
            ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
        },

        appearance = { nerd_font_variant = "mono" },

        completion = {
            documentation = { auto_show = true, auto_show_delay_ms = 200 },
            menu = {
                draw = {
                    treesitter = { "lsp" },
                },
            },
            list = { selection = { preselect = false, auto_insert = true } },
        },

        sources = {
            default = { "lsp", "path", "snippets", "buffer" },
        },

        signature = { enabled = true },
    },
}
