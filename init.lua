vim.opt.number = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.hlsearch = true
vim.opt.wildmenu = true
vim.opt.termguicolors = true
vim.opt.background = "dark"



-- set runtime path to include lazy.nvim
vim.opt.rtp:prepend("~/.local/share/nvim/lazy/lazy.nvim")

require("lazy").setup({
    {
        "nvim-treesitter/nvim-treesitter",
        branch = 'master', 
        lazy = false, 
        build = ":TSUpdate",
    },
    "neovim/nvim-lspconfig",
    {
        "hrsh7th/nvim-cmp",
        dependencies = {
            "hrsh7th/cmp-nvim-lsp",      -- LSP source
            "hrsh7th/cmp-buffer",        -- Buffer completions
            "hrsh7th/cmp-path",          -- File path completions
            "hrsh7th/cmp-cmdline",       -- Command line completions
            "L3MON4D3/LuaSnip",          -- Snippets
            "saadparwaiz1/cmp_luasnip",  -- LuaSnip completions
            "ray-x/lsp_signature.nvim",  -- LSP signature hint
            "windwp/nvim-autopairs",     -- Autopairs
            "rafamadriz/friendly-snippets" -- Preconfigured snippets
        },
    },
    {
        "nvim-telescope/telescope.nvim",
        dependencies = {
            {
                'nvim-telescope/telescope-fzf-native.nvim', 
                build = 'cmake -S. -Bbuild -DCMAKE_BUILD_TYPE=Release -DCMAKE_POLICY_VERSION_MINIMUM=3.5 && cmake --build build --config=Release && cmake --install build' 
            },
            "nvim-telescope/telescope-file-browser.nvim"
        }
        
    },
    {
        "nvim-tree/nvim-tree.lua",
        dependencies = {
            "nvim-tree/nvim-web-devicons"
        }
    },

    "nvim-lualine/lualine.nvim",
    "lewis6991/gitsigns.nvim",
    "akinsho/toggleterm.nvim",
    "akinsho/bufferline.nvim",
    "folke/trouble.nvim",
    "rachartier/tiny-inline-diagnostic.nvim",
    "windwp/nvim-ts-autotag",
    "mhartington/formatter.nvim",
    "lukas-reineke/indent-blankline.nvim",

    -- themes
    "nyoom-engineering/oxocarbon.nvim",
    "folke/tokyonight.nvim",
    "catppuccin/nvim",
    "rebelot/kanagawa.nvim",
    "rose-pine/neovim"
})



-- set colorscheme
vim.cmd.colorscheme "catppuccin"

vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalNC", { bg = "none" })

vim.api.nvim_set_hl(0, "NvimTreeNormal", { bg = "none" })

local line_nr_hl = vim.api.nvim_get_hl(0, {name = "LineNr"})
local cursor_line_nr_hl = vim.api.nvim_get_hl(0, {name = "CursorLineNr"})

vim.api.nvim_set_hl(0, "LineNr", {
  fg = line_nr_hl.fg,
  bg = "NONE",
})

vim.api.nvim_set_hl(0, "CursorLineNr", {
  fg = cursor_line_nr_hl.fg,
  bg = "NONE",
})



-- setup nvim-treesitter
require('nvim-treesitter.configs').setup({
    ensure_installed = { "lua", "c", "cpp", "rust", "python", "javascript", "typescript" },
    sync_install = false,
    highlight = {
        enable = true,
        additional_vim_regex_higlighting = false
    },
    indent = {
        enable = true
    }
})



-- nvim-cmp setup
local cmp = require('cmp')
local cmp_autopairs = require('nvim-autopairs.completion.cmp')

cmp.setup({
  snippet = {
    expand = function(args)
      require('luasnip').lsp_expand(args.body)         -- Use LuaSnip for snippet expansion
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ['<C-d>'] = cmp.mapping.scroll_docs(-4),           -- Scroll docs up
    ['<C-f>'] = cmp.mapping.scroll_docs(4),            -- Scroll docs down
    ['<C-Space>'] = cmp.mapping.complete(),            -- Trigger completion menu
    ['<C-e>'] = cmp.mapping.abort(),                   -- Abort completion
    ['<CR>'] = cmp.mapping.confirm({ select = true }), -- Confirm selection
  }),
  sources = cmp.config.sources({
    { name = 'nvim_lsp' },   -- LSP completions
    { name = 'luasnip' },    -- Snippets
  }, {
    { name = 'buffer' },     -- Buffer words
  })
})

cmp.event:on(
    'confirm_done',
    cmp_autopairs.on_confirm_done()
)



-- set up autopairs
require('nvim-autopairs').setup()



-- set up autotags
require('nvim-ts-autotag').setup({
    opts = {
        enable_close = true,
        enable_rename = true,
        enable_close_on_slash = true
  },
})



--- set up formatter
require('formatter').setup()



-- setup telescope
require('telescope').setup({
    extensions = {
        fzf = {
            fuzzy = true,
            override_generic_sorter = true,
            override_file_sorter = true,
            case_mode = "smart_case"
        },
        file_browser = {
            layout_strategy = "horizontal",
            theme = "ivy",
            hijack_netrw = true
        }
    }
})

require('telescope').load_extension('fzf')
require('telescope').load_extension('file_browser')



-- setup nvim-tree
require('nvim-tree').setup()



-- set up lsps
local capabilities = require('cmp_nvim_lsp').default_capabilities()

require('lspconfig')['pyright'].setup {
    capabilities = capabilities,
}
require('lspconfig')['ts_ls'].setup {
    capabilities = capabilities,
}
require('lspconfig')['clangd'].setup {
    capabilities = capabilities,
}
require('lspconfig')['html'].setup {
    capabilities = capabilities,
}


-- set up luasnip
require("luasnip.loaders.from_vscode").lazy_load()


-- set up lsp signature hint
local cfg = {
    bind = true,
    floating_window = true,
    hint_enable = true,
}
require('lsp_signature').setup(cfg)



-- set up status line
require('lualine').setup({
    options = {
        theme = "catppuccin"
    }
})



-- set up gitsigns
require('gitsigns').setup()



-- set up toggleterm
require('toggleterm').setup({
    open_mapping = [[<leader>t]],
    shade_terminals = true,
    shading_factor = 10,
    start_in_insert = true,
    insert_mappings = true,
    terminal_mappings = true,
})



-- set up bufferline
require('bufferline').setup({
    options = {
        diagnostics = "nvim_lsp",
        diagnostics_indicator = function(count, level, diagnostics_dict, context)
            local icon = level:match("error") and " " or " "
            return " " .. icon .. count
        end,
        numbers = "ordinal",
        show_buffer_close_icons = true,
        show_close_icon = true,
        offsets = {{filetype = "NvimTree", text = "File Explorer"}},
    }
})



-- set up diagnostics
require('trouble').setup()
require('tiny-inline-diagnostic').setup()
vim.diagnostic.config({
  virtual_text = false,
  signs = true,
  underline = true,
  update_in_insert = true,
})

-- setup indent indent-blankline
require('ibl').setup({
    scope = {
        enabled = false
    }
})

-- custom keymaps
local opts = { noremap = true, silent = true }

vim.api.nvim_set_keymap('n', '<leader>ff', '<cmd>Telescope find_files<cr>', opts)
vim.api.nvim_set_keymap('n', '<leader>fg', '<cmd>Telescope live_grep<cr>', opts)
vim.api.nvim_set_keymap('n', '<leader>fb', '<cmd>Telescope buffers<cr>', opts)
vim.api.nvim_set_keymap('n', '<leader>fh', '<cmd>Telescope help_tags<cr>', opts)
vim.api.nvim_set_keymap('n', '<space>fb', '<cmd>Telescope file_browser<cr>', opts)
vim.api.nvim_set_keymap('n', '<leader>e', '<cmd>NvimTreeToggle<cr>', opts)
vim.api.nvim_set_keymap('n', '<leader>fe', '<cmd>NvimTreeFocus<CR>', opts)
vim.api.nvim_set_keymap('n', '<leader>xx', '<cmd>Trouble diagnostics toggle<CR>', opts)
vim.api.nvim_set_keymap('n', '<leader>t', '<cmd>ToggleTerm<CR>', opts)
for i = 1, 9 do
  vim.api.nvim_set_keymap('n', '<leader>' .. i, ':' .. i .. 'ToggleTerm<CR>', opts)
end
vim.api.nvim_set_keymap('t', '<Esc>', [[<C-\><C-n>]], opts)
