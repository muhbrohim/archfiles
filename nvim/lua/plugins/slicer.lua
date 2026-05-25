-- lua/plugins/slicer.lua
-- Local plugin. Disabled unless $SLICER_HOME points at a checkout that
-- contains the nvim/ subdirectory. Set it in your shell:
--   export SLICER_HOME="$HOME/personal/slicer"
---@type LazySpec
local home = vim.env.SLICER_HOME
if not home or vim.fn.isdirectory(home .. "/nvim") == 0 then
    return {}
end

return {
    "slicer.nvim",
    dir  = home .. "/nvim",
    name = "slicer",
    cmd = {
        "SliceLine",     "SliceLineOffsets",     "SliceLineJson",     "SliceLineRaw",
        "SliceSelection","SliceSelectionOffsets","SliceSelectionJson","SliceSelectionRaw",
        "SliceOpenSpec",
    },
    keys = {
        { "<leader>ss", mode = { "n", "x" }, desc = "Slicer: slice (table)" },
        { "<leader>sb", mode = { "n", "x" }, desc = "Slicer: slice (table+offsets)" },
        { "<leader>sj", mode = { "n", "x" }, desc = "Slicer: slice (json)" },
        { "<leader>sr", mode = { "n", "x" }, desc = "Slicer: slice (raw)" },
        { "<leader>sS", desc = "Slicer: open spec under cursor" },
    },
    config = function()
        require("slicer").setup({
            slice_cmd = home .. "/.venv/bin/slice",
        })
    end,
}
