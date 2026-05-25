-- lua/config/lazy.lua
-- Bootstrap lazy.nvim and load every spec under lua/plugins/.

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local result = vim.fn.system({
        "git", "clone", "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable", lazypath,
    })
    if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({
            { ("Error cloning lazy.nvim:\n%s\n"):format(result), "ErrorMsg" },
            { "Press any key to exit...", "MoreMsg" },
        }, true, {})
        vim.fn.getchar()
        os.exit(1)
    end
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    spec = { { import = "plugins" } },
    install = { colorscheme = { "tokyonight-night", "habamax" } },
    checker = { enabled = false },                  -- don't auto-check for updates
    change_detection = { notify = false },
    ui = { backdrop = 100 },
    performance = {
        rtp = {
            disabled_plugins = {
                "gzip", "netrwPlugin", "tarPlugin", "tohtml", "zipPlugin",
            },
        },
    },
})
