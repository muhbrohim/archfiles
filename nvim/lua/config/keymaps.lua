-- lua/config/keymaps.lua
-- Global keymaps. Plugin-specific keymaps live alongside each plugin spec.

local map = vim.keymap.set

-- ────────────────────────────────────────────────────────────────────────
--  Window / pane navigation              <leader>w*
-- ────────────────────────────────────────────────────────────────────────
map("n", "<leader>wh", "<C-w>h",   { desc = "Window: move to left pane" })
map("n", "<leader>wl", "<C-w>l",   { desc = "Window: move to right pane" })
map("n", "<leader>wH", "5<C-w><",  { desc = "Window: decrease width" })
map("n", "<leader>wL", "5<C-w>>",  { desc = "Window: increase width" })
map("n", "<leader>w=", "<C-w>=",   { desc = "Window: equal size" })

-- Replace visual selection with spaces of same width.
map("v", "<leader>ws", 'c<C-r>=repeat(" ", len(@"))<CR><Esc>',
    { noremap = true, silent = true, desc = "Window: replace selection with spaces" })

-- ────────────────────────────────────────────────────────────────────────
--  View toggles                          <leader>v*
-- ────────────────────────────────────────────────────────────────────────
map("n", "<leader>vc", function()
    vim.g.cursorcolumn_enabled = not vim.g.cursorcolumn_enabled
    vim.opt.cursorcolumn = vim.g.cursorcolumn_enabled
end, { desc = "View: toggle cursor column" })

-- ────────────────────────────────────────────────────────────────────────
--  Date / Time insertion                 <leader>d, <leader>t, <C-d>, <C-t>, <C-s>
-- ────────────────────────────────────────────────────────────────────────
map("n", "<leader>d",
    function() vim.api.nvim_put({ tostring(os.date("%Y-%m-%d")) }, "c", true, true) end,
    { desc = "Insert current date (YYYY-MM-DD)" })

map("n", "<leader>t",
    function() vim.api.nvim_put({ tostring(os.date("%H:%M:%S")) }, "c", true, true) end,
    { desc = "Insert current time (HH:MM:SS)" })

map("i", "<C-d>", function() return tostring(os.date("%Y-%m-%d")) end,
    { expr = true, desc = "Insert current date (YYYY-MM-DD)" })

map("i", "<C-t>", function() return tostring(os.date("%H:%M:%S")) end,
    { expr = true, desc = "Insert current time (HH:MM:SS)" })

-- Insert daily schedule template
map("i", "<C-s>", function()
    local date = os.date("%A %d %B %Y")
    local pad_total = 64 - 2 - #date
    local pad_left  = math.floor(pad_total / 2)
    local pad_right = pad_total - pad_left
    local date_line = "*" .. string.rep(" ", pad_left) .. date .. string.rep(" ", pad_right) .. "*"
    local template = {
        "",
        "****************************************************************",
        date_line,
        "****************************************************************",
        "",
        "─── TASK ───",
        "- ",
        "──── AM ────",
        "09.00 • ",
        "10.00 • ",
        "11.00 • ",
        "12.00 • ",
        "──── PM ────",
        "13.00 • ",
        "14.00 • ",
        "15.00 • ",
        "16.00 • ",
        "─── NEXT & MISC ───",
        "- ",
        "****************************************************************",
    }
    local row = vim.api.nvim_win_get_cursor(0)[1]
    vim.api.nvim_put(template, "l", false, false)
    vim.api.nvim_win_set_cursor(0, { row + 10, 9 })
    vim.cmd("stopinsert")
end, { desc = "Insert daily schedule template" })

-- ────────────────────────────────────────────────────────────────────────
--  Buffer navigation                     ]b / [b
-- ────────────────────────────────────────────────────────────────────────
map("n", "]b", "<cmd>bnext<cr>",     { desc = "Next buffer" })
map("n", "[b", "<cmd>bprevious<cr>", { desc = "Previous buffer" })

-- ────────────────────────────────────────────────────────────────────────
--  COBOL visual-mode helpers             <leader>c*
--  (Visual-mode substitutions on selection. The "cobol_sub" helper applies
--   one or more :s commands to the last visual range.)
-- ────────────────────────────────────────────────────────────────────────
local function cobol_sub(patterns)
    return function()
        local esc = vim.api.nvim_replace_termcodes("<Esc>", true, false, true)
        vim.api.nvim_feedkeys(esc, "x", true)
        for _, p in ipairs(patterns) do
            vim.cmd(("'<,'>s/%s/%s/e"):format(p[1], p[2]))
        end
    end
end

-- Listing cleanup (spool → source)
map("v", "<leader>cc", cobol_sub({
    { [[^\s*\d\+\s\+]], "" },
    { [[\s\+\d\{8\}\s\+\S\+\s*$]], "" },
}), { desc = "COBOL: strip spool nums + trailing seq" })

map("v", "<leader>cm", cobol_sub({
    { [[^\s*\d\+\s\+]], "LHB001" },
    { [[\s\+\d\{8\}\s\+\S\+\s*$]], "" },
}), { desc = "COBOL: strip spool + add LHB001 prefix" })

-- Clean a single field line (renamed from <leader>c to free the group prefix).
map("v", "<leader>cC", [[:s/^\s*-\s\+\(.*\),[^,]*).*/\1)/<CR>]],
    { desc = "COBOL: clean field line" })

-- Case-only substitutions
map("v", "<leader>c_", ":s/-/_/g<CR>", { desc = "COBOL: replace - with _" })
map("v", "<leader>c-", ":s/_/-/g<CR>", { desc = "COBOL: replace _ with -" })

-- Cols 1-6 (sequence area) substitutions
map("v", "<leader>cd", ":s/^.\\{6}//<CR>",        { desc = "COBOL: delete cols 1-6" })
map("v", "<leader>ci", ":s/^/      /<CR>",         { desc = "COBOL: insert cols 1-6 (blanks)" })
map("v", "<leader>cn", ":s/^.\\{6}/000001/<CR>",  { desc = "COBOL: cols 1-6 → 000001" })
map("v", "<leader>cl", ":s/^.\\{6}/LHB001/<CR>",  { desc = "COBOL: cols 1-6 → LHB001" })
map("v", "<leader>cb", ":s/^.\\{6}/      /<CR>",  { desc = "COBOL: cols 1-6 → blanks" })

-- NOTE: <leader>cs was a duplicate of <leader>cb in the old config; removed.
map("v", "<leader>co", ":s/^.\\{6}/IBR00X/<CR>",  { desc = "COBOL: cols 1-6 → IBR00X" })
map("v", "<leader>ch", ":s/^.\\{6}/BRH00X/<CR>",  { desc = "COBOL: cols 1-6 → BRH00X" })

-- ────────────────────────────────────────────────────────────────────────
--  UI / Colorscheme                       <leader>uc
-- ────────────────────────────────────────────────────────────────────────
map("n", "<leader>ui", function()
    local current = vim.g.colors_name or ""
    local target  = current:find("catppuccin", 1, true) and "tokyonight-night" or "catppuccin"

    -- Ensure the target plugin is loaded (tokyonight is lazy).
    local ok_lazy, lazy = pcall(require, "lazy")
    if ok_lazy then
        if target == "tokyonight-night" then
            pcall(lazy.load, { plugins = { "tokyonight.nvim" } })
        else
            pcall(lazy.load, { plugins = { "catppuccin" } })
        end
    end

    local ok, err = pcall(vim.cmd.colorscheme, target)
    if not ok then
        vim.notify("Colorscheme switch failed: " .. tostring(err), vim.log.levels.ERROR)
        return
    end
    vim.schedule(function()
        vim.notify("Colorscheme: " .. (vim.g.colors_name or target))
    end)
end, { desc = "UI: toggle catppuccin ↔ tokyonight-night" })
