-- lua/plugins/gitsigns.lua
---@type LazySpec
return {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
        signs = {
            add          = { text = "│" },
            change       = { text = "│" },
            delete       = { text = "_" },
            topdelete    = { text = "‾" },
            changedelete = { text = "~" },
        },
        attach_to_untracked = false,
        max_file_length     = 40000,
        on_attach = function(buf)
            local gs = package.loaded.gitsigns
            local k  = function(mode, lhs, rhs, desc)
                vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
            end

            -- Hunk navigation
            k("n", "]c", function() if vim.wo.diff then vim.cmd.normal({ "]c", bang = true }) else gs.nav_hunk("next") end end, "Git: next hunk")
            k("n", "[c", function() if vim.wo.diff then vim.cmd.normal({ "[c", bang = true }) else gs.nav_hunk("prev") end end, "Git: prev hunk")

            -- Actions
            k("n",          "<leader>gp", gs.preview_hunk,                      "Git: preview hunk")
            k("n",          "<leader>gs", gs.stage_hunk,                        "Git: stage hunk")
            k("n",          "<leader>gr", gs.reset_hunk,                        "Git: reset hunk")
            k("n",          "<leader>gS", gs.stage_buffer,                      "Git: stage buffer")
            k("n",          "<leader>gR", gs.reset_buffer,                      "Git: reset buffer")
            k("n",          "<leader>gb", function() gs.blame_line({ full = true }) end, "Git: blame line")
            k("n",          "<leader>gd", gs.diffthis,                          "Git: diff this")
            k({ "o", "x" }, "ih",         ":<C-U>Gitsigns select_hunk<CR>",     "Git: select hunk (textobj)")
        end,
    },
}
