-- lua/config/commands.lua
-- All user :Commands, migrated verbatim from the previous polish.lua.

local uc = vim.api.nvim_create_user_command

-- ── Buffer ──────────────────────────────────────────────────────────────
uc("All", function() vim.cmd("normal! ggVG") end, { desc = "Select entire buffer" })

uc("Space", function()
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    for i, line in ipairs(lines) do
        lines[i] = line:gsub("&nbsp;", " ")
    end
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
end, { desc = "Replace &nbsp; with spaces" })

-- ── Diff ────────────────────────────────────────────────────────────────
uc("Diff", function(opts)
    local args = opts.fargs
    if #args == 2 then
        vim.cmd("CodeDiff file " .. args[1] .. " " .. args[2])
    else
        vim.notify("Usage: :Diff file1 file2", vim.log.levels.ERROR)
    end
end, { nargs = "+", complete = "file", desc = "Quick diff two files" })

-- ── SQL helpers ─────────────────────────────────────────────────────────
uc("Quote", function()
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    for i, line in ipairs(lines) do
        if line:match("%S") then lines[i] = string.format("'%s',", line) end
    end
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
end, { desc = "Wrap lines in quotes with comma" })

uc("In", function()
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    local result = {}
    for _, line in ipairs(lines) do
        if line:match("%S") then table.insert(result, vim.trim(line)) end
    end
    for i, line in ipairs(result) do
        if i < #result then
            result[i] = string.format("'%s',", line)
        else
            result[i] = string.format("'%s'", line)
        end
    end
    vim.api.nvim_buf_set_lines(0, 0, -1, false, result)
end, { desc = "Wrap lines for SQL IN clause" })

-- ── JSON transforms ─────────────────────────────────────────────────────
uc("Vinsim", function()
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    for i, line in ipairs(lines) do
        lines[i] = line:gsub('"%s*(%d+)%s*"%s*:%s*"?([^",}]+)"?,?', "%1=%2")
    end
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
end, { desc = "Convert JSON digit keys to key=value" })

uc("Sim", function()
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    local in_field_block = false
    for i, line in ipairs(lines) do
        if line:match('^%s*"field"%s*:%s*{') then
            in_field_block = true
        elseif in_field_block and line:match("^%s*},?%s*$") then
            in_field_block = false
        elseif in_field_block then
            lines[i] = line:gsub('^%s*"(%d+)"%s*:%s*"(.-)"%s*,?%s*$', "%1=%2")
        end
    end
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
end, { desc = "Convert field JSON to key=value" })

-- ── IBM i / COBOL spool cleanup ─────────────────────────────────────────
uc("Clean", function()
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    for i, line in ipairs(lines) do
        if #line > 72 then
            lines[i] = string.rep(" ", 6) .. line:sub(7, 72)
        elseif #line > 6 then
            lines[i] = string.rep(" ", 6) .. line:sub(7)
        else
            lines[i] = ""
        end
    end
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
end, { desc = "COBOL: blank first 6 cols, cut after 72" })

uc("RmMark", function()
    vim.cmd([[
        silent! g/^```/d
        silent! g/^```plaintext/d
    ]])
    vim.notify("Removed lines with prefix: ```plaintext", vim.log.levels.INFO)
end, { desc = "Remove ``` and ```plaintext markers" })

-- Remove all unnecessary lines/text from compiling on AS400.
-- Works for: CBL, CBLLE, DDS (PF/LF).
uc("Format", function()
    vim.cmd([[
        silent! g/^\s*5770WDS V7R5M0/d
        silent! g/^\s*5770SS1 V7R5M0/d
        silent! g/^\s*STMT SEQNBR -A 1 B/d
        silent! g/^\s*STMT PL SEQNBR/d
        silent! g/^\s*SOURCE FILE \. \. \./d
        silent! g/^\s*MEMBER\s\+\. \. \./d
        silent! g/^\s*SEQNBR\*\.\.\.\+/d
        silent! g/^\s*Expanded Source/d
        silent! g/^\s*Field.*Buffer position/d
        silent! g/^\s*SEQNBR\s\+\*\.\.\.+/d
        silent! g/^\s*Data Description Source/d
        silent! %s/^.\{8\}//e
        normal! gg
    ]])
end, { desc = "Clean AS400 CBL/DDS compile listing" })

uc("CLP", function()
    vim.cmd([[
        silent! g/^\s*5770WDS V7R5M0/d
        silent! g/^\s*SOURCE FILE \. \. \./d
        silent! g/^\s*MEMBER\s\+\. \. \./d
        silent! g/^\s*SEQNBR\*\.\.\.\+/d
        silent! %s/^.\{7\}//e
        normal! gg
    ]])
end, { desc = "Clean AS400 CLP compile listing" })

uc("Trim", function()
    vim.cmd([[
        silent! %s/.\{72}\zs.*//e
        normal! gg
    ]])
end, { desc = "Trim each line at column 72" })

uc("Seq", function()
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    local seq = 0
    for i, line in ipairs(lines) do
        if (i - 1) % 18 == 0 then
            seq = seq + 1
            local prefix = ("1212%02d"):format(seq)
            local body = line:sub(7, 72)
            if #body < 66 then body = body .. string.rep(" ", 66 - #body) end
            lines[i] = prefix .. body
        end
    end
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
    vim.cmd("normal! gg")
end, { desc = "COBOL: add 1212NN sequence prefix every 18 lines" })
