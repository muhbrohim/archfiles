-- lua/plugins/codediff.lua
---@type LazySpec
return {
    "esmuellert/codediff.nvim",
    cmd = "CodeDiff",
    config = function()
        require("codediff").setup({
            highlights = {
                line_insert     = "DiffAdd",
                line_delete     = "DiffDelete",
                char_insert     = nil,
                char_delete     = nil,
                char_brightness = nil,
            },
            diff = {
                disable_inlay_hints     = true,
                max_computation_time_ms = 5000,
            },
            keymaps = {
                view = {
                    quit            = "q",
                    toggle_explorer = "<leader>b",
                    next_hunk       = "]c",
                    prev_hunk       = "[c",
                    next_file       = "]f",
                    prev_file       = "[f",
                },
                explorer = {
                    select  = "<CR>",
                    hover   = "K",
                    refresh = "R",
                },
            },
        })
    end,
}
