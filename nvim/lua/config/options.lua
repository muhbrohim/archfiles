-- lua/config/options.lua
-- Plain vim.opt.* settings. No plugin dependencies.

local opt = vim.opt

-- Line numbers
opt.number         = true
opt.relativenumber = true

-- UI
opt.signcolumn     = "yes"      -- always show sign column (prevents text shift)
opt.wrap           = false
opt.cursorline     = true
opt.scrolloff      = 4
opt.sidescrolloff  = 8
opt.termguicolors  = true
opt.showmode       = false       -- statusline shows mode instead
opt.splitright     = true
opt.splitbelow     = true
opt.laststatus     = 3           -- single global statusline
opt.cmdheight      = 1

-- Editing
opt.expandtab      = true
opt.tabstop        = 2
opt.shiftwidth     = 2
opt.softtabstop    = 2
opt.smartindent    = true
opt.spell          = false       -- enable per-filetype in autocmds if desired

-- Search
opt.ignorecase     = true
opt.smartcase      = true
opt.hlsearch       = true
opt.incsearch      = true

-- Files
opt.undofile       = true
opt.swapfile       = false
opt.backup         = false
opt.updatetime     = 250         -- faster CursorHold, gitsigns updates
opt.timeoutlen     = 400         -- which-key responsiveness

-- Clipboard
opt.clipboard      = "unnamedplus"

-- Completion behaviour
opt.completeopt    = { "menu", "menuone", "noselect" }

-- Diagnostics float / inlay
opt.signcolumn     = "yes"

-- Windows shell: keep cmd.exe (most compatible for :! and :terminal on Windows).
if vim.fn.has("win32") == 1 then
    opt.shell        = "cmd.exe"
    opt.shellcmdflag = "/c"
    opt.shellquote   = ""
    opt.shellxquote  = ""
end

-- Disable a few built-in providers we don't need (speeds startup).
vim.g.loaded_perl_provider   = 0
vim.g.loaded_ruby_provider   = 0
vim.g.loaded_python_provider = 0
vim.g.loaded_node_provider   = 0

-- Toggle state (used by config.keymaps -> <leader>vc).
vim.g.cursorcolumn_enabled = false
