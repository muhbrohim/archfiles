-- lua/config/autocmds.lua

local augroup = function(name) return vim.api.nvim_create_augroup("user_" .. name, { clear = true }) end

-- COBOL per-filetype settings (col markers + 4-space indent)
vim.api.nvim_create_autocmd("FileType", {
    group    = augroup("cobol_ft"),
    pattern  = "cobol",
    callback = function()
        vim.opt_local.colorcolumn = "7,72"
        vim.opt_local.tabstop     = 4
        vim.opt_local.shiftwidth  = 4
        vim.opt_local.expandtab   = true

        -- Treesitter-based folding (divisions/sections/paragraphs)
        vim.opt_local.foldmethod = "expr"
        vim.opt_local.foldexpr   = "nvim_treesitter#foldexpr()"
        vim.opt_local.foldenable = false  -- start unfolded; use zM to fold all

        -- Dim sequence-number area (cols 1-6) in fixed-format COBOL
        vim.fn.matchadd("Comment", [[\%<7v.]])
    end,
})

-- Highlight on yank (small visual nicety, zero plugin cost)
vim.api.nvim_create_autocmd("TextYankPost", {
    group    = augroup("highlight_yank"),
    callback = function() vim.highlight.on_yank({ timeout = 150 }) end,
})

-- Strip trailing whitespace on save (skip for filetypes where it matters)
vim.api.nvim_create_autocmd("BufWritePre", {
    group    = augroup("strip_trailing_ws"),
    callback = function()
        local skip = { markdown = true, diff = true, gitcommit = true }
        if skip[vim.bo.filetype] then return end
        local save = vim.fn.winsaveview()
        vim.cmd([[silent! keeppatterns %s/\s\+$//e]])
        vim.fn.winrestview(save)
    end,
})

-- Auto-expand all nodes when entering Neo-tree buffer (preserves your prior behavior)
vim.api.nvim_create_autocmd("User", {
    group    = augroup("neotree_expand_all"),
    pattern  = "NeotreeBufferEnter",
    callback = function()
        vim.defer_fn(function()
            local ok, cmd = pcall(require, "neo-tree.command")
            if ok then
                cmd.execute({ action = "expand_all_nodes", source = "filesystem" })
            end
        end, 500)
    end,
})
