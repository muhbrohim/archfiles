-- ============================================================================
--  Neovim Configuration
--  Author: muhbrohim
--  Layout:
--    init.lua             -> bootstrap (this file)
--    lua/config/          -> options, keymaps, autocmds, filetypes, commands, lazy
--    lua/plugins/         -> one file per plugin (lazy.nvim specs)
-- ============================================================================

-- Leaders MUST be set before lazy.nvim loads any plugin (keymaps depend on them).
vim.g.mapleader      = " "
vim.g.maplocalleader = ","

-- Core, plugin-independent configuration.
require("config.options")
require("config.filetypes")
require("config.autocmds")
require("config.commands")
require("config.keymaps")

-- Plugin manager (bootstraps lazy.nvim, then loads everything in lua/plugins/).
require("config.lazy")
