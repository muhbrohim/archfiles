-- lua/plugins/lsp.lua
-- Mason (installer) + mason-lspconfig (bridge) + nvim-lspconfig (config provider).
-- Uses Neovim 0.11+ native LSP API: vim.lsp.config / vim.lsp.enable.
---@type LazySpec
return {
    {
        "williamboman/mason.nvim",
        cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonLog" },
        build = ":MasonUpdate",
        opts = {
            ui = { border = "rounded" },
        },
    },

    {
        "williamboman/mason-lspconfig.nvim",
        dependencies = { "williamboman/mason.nvim" },
        event = { "BufReadPre", "BufNewFile" },
        opts = {
            ensure_installed = {
                "lua_ls",
                "basedpyright",
                "ruff",
                "jsonls",
                "yamlls",
                "bashls",
                "marksman",
            },
            automatic_installation = true,
        },
    },

    {
        "neovim/nvim-lspconfig",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = {
            "williamboman/mason.nvim",              -- ensure Mason loads first (PATH patch)
            "williamboman/mason-lspconfig.nvim",
            "saghen/blink.cmp",                     -- for capabilities
        },
        config = function()
            -- ── PATH safety net ────────────────────────────────────────────────
            -- Make sure Mason's bin dir is on PATH before any LSP spawns,
            -- even if mason.nvim hasn't run its own PATH patch yet.
            local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
            local sep = vim.fn.has("win32") == 1 and ";" or ":"
            if not string.find(vim.env.PATH or "", mason_bin, 1, true) then
                vim.env.PATH = mason_bin .. sep .. (vim.env.PATH or "")
            end

            -- ── Diagnostics presentation ───────────────────────────────────────
            vim.diagnostic.config({
                virtual_text     = true,
                underline        = true,
                update_in_insert = false,
                severity_sort    = true,
                float            = { border = "rounded" },
            })

            -- ── Capabilities (LSP <-> blink.cmp integration) ───────────────────
            local capabilities = vim.lsp.protocol.make_client_capabilities()
            local ok_blink, blink = pcall(require, "blink.cmp")
            if ok_blink then
                capabilities = blink.get_lsp_capabilities(capabilities)
            end

            -- ── Buffer-local keymaps on LSP attach (single autocmd) ────────────
            vim.api.nvim_create_autocmd("LspAttach", {
                group    = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
                callback = function(args)
                    local bufnr = args.buf
                    local k = function(mode, lhs, rhs, desc)
                        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
                    end
                    k("n", "gd",         vim.lsp.buf.definition,      "LSP: definition")
                    k("n", "gD",         vim.lsp.buf.declaration,     "LSP: declaration")
                    k("n", "gr",         vim.lsp.buf.references,      "LSP: references")
                    k("n", "gi",         vim.lsp.buf.implementation,  "LSP: implementation")
                    k("n", "gy",         vim.lsp.buf.type_definition, "LSP: type definition")
                    k("n", "K",          vim.lsp.buf.hover,           "LSP: hover")
                    k("n", "<leader>la", vim.lsp.buf.code_action,     "LSP: code action")
                    k("n", "<leader>lr", vim.lsp.buf.rename,          "LSP: rename")
                    k("n", "<leader>ld", vim.diagnostic.open_float,   "LSP: line diagnostics")
                    k("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, "LSP: prev diagnostic")
                    k("n", "]d", function() vim.diagnostic.jump({ count =  1, float = true }) end, "LSP: next diagnostic")
                    k("i", "<C-h>",      vim.lsp.buf.signature_help,  "LSP: signature help")
                end,
            })

            -- ── Defaults applied to every server ───────────────────────────────
            vim.lsp.config("*", {
                capabilities = capabilities,
            })

            -- ── Per-server overrides ───────────────────────────────────────────
            vim.lsp.config("lua_ls", {
                settings = {
                    Lua = {
                        workspace   = { checkThirdParty = false },
                        telemetry   = { enable = false },
                        diagnostics = { globals = { "vim" } },
                        format      = { enable = false }, -- defer to stylua via conform
                    },
                },
            })

            vim.lsp.config("basedpyright", {
                settings = {
                    basedpyright = {
                        analysis = {
                            typeCheckingMode      = "standard",
                            autoImportCompletions = true,
                        },
                    },
                },
            })

            -- ruff / jsonls / yamlls / bashls / marksman use lspconfig defaults
            -- (nvim-lspconfig provides cmd/filetypes/root_dir for each).

            -- ── Enable the servers (starts them on matching filetypes) ─────────
            vim.lsp.enable({
                "lua_ls",
                "basedpyright",
                "ruff",
                "jsonls",
                "yamlls",
                "bashls",
                "marksman",
            })
        end,
    },
}
