-- lua/plugins/treesitter.lua
---@type LazySpec
return {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    build = ":TSUpdate",
    event = { "BufReadPost", "BufNewFile" },
    cmd = { "TSInstall", "TSUpdate", "TSBufEnable", "TSBufDisable", "TSModuleInfo" },
    dependencies = {
        "nvim-treesitter/nvim-treesitter-textobjects",
    },
    opts = {
        ensure_installed = {
            "lua", "vim", "vimdoc", "query",
            "markdown", "markdown_inline",
            "json", "yaml", "toml",
            "bash", "python", "sql",
            "regex", "diff",
            "gitcommit", "git_config", "gitignore",
            "cobol",
        },
        auto_install = false,           -- explicit only
        highlight = { enable = true },
        indent    = { enable = true },
        incremental_selection = {
            enable = true,
            keymaps = {
                init_selection    = "<C-Space>",
                node_incremental  = "<C-Space>",
                scope_incremental = false,
                node_decremental  = "<BS>",
            },
        },
        textobjects = {
            select = {
                enable    = true,
                lookahead = true,
                keymaps = {
                    ["af"] = "@function.outer",   -- COBOL: PARAGRAPH
                    ["if"] = "@function.inner",
                    ["ac"] = "@class.outer",      -- COBOL: SECTION / DIVISION
                    ["ic"] = "@class.inner",
                },
            },
            move = {
                enable        = true,
                set_jumps     = true,
                goto_next_start     = { ["]m"] = "@function.outer", ["]]"] = "@class.outer" },
                goto_next_end       = { ["]M"] = "@function.outer", ["]["] = "@class.outer" },
                goto_previous_start = { ["[m"] = "@function.outer", ["[["] = "@class.outer" },
                goto_previous_end   = { ["[M"] = "@function.outer", ["[]"] = "@class.outer" },
            },
        },
    },
    config = function(_, opts)
        -- Register community COBOL parser (not in nvim-treesitter master registry)
        local parser_config = require("nvim-treesitter.parsers").get_parser_configs()
        parser_config.cobol = {
            install_info = {
                url    = "https://github.com/yutaro-sakamoto/tree-sitter-cobol",
                files  = { "src/parser.c", "src/scanner.c" },
                branch = "main",
                generate_requires_npm          = false,
                requires_generate_from_grammar = false,
            },
            filetype = "cobol",
        }
        require("nvim-treesitter.configs").setup(opts)

        -- Bind the COBOL parser .so under its actual exported symbol name.
        -- yutaro-sakamoto's grammar exports `tree_sitter_COBOL` (uppercase),
        -- but Neovim looks up `tree_sitter_cobol` by default. Override:
        pcall(vim.treesitter.language.add, "cobol", { symbol_name = "COBOL" })
    end,
}
