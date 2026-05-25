-- lua/plugins/conform.lua
-- Format on save + manual format. Replaces none-ls.
---@type LazySpec
return {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
        {
            "<leader>lf",
            function() require("conform").format({ async = true, lsp_format = "fallback" }) end,
            mode = { "n", "v" },
            desc = "LSP: format buffer/range",
        },
    },
    opts = {
        formatters_by_ft = {
            lua        = { "stylua" },
            python     = { "ruff_format" },
            json       = { "prettier" },
            jsonc      = { "prettier" },
            yaml       = { "prettier" },
            markdown   = { "prettier" },
            html       = { "prettier" },
            css        = { "prettier" },
            javascript = { "prettier" },
            typescript = { "prettier" },
            sh         = { "shfmt" },
            bash       = { "shfmt" },
            sql        = { "sqlfluff" },
        },
        format_on_save = function(bufnr)
            -- Disable autoformat for certain filetypes if needed
            local disable = { cobol = true }
            if disable[vim.bo[bufnr].filetype] then return end
            return { timeout_ms = 1500, lsp_format = "fallback" }
        end,
    },
}
