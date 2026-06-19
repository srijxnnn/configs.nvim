vim.cmd("set expandtab")
vim.cmd("set tabstop=2")
vim.cmd("set softtabstop=2")
vim.cmd("set shiftwidth=2")
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.termguicolors = true
vim.opt.autoread = true
vim.opt.winborder = "rounded"
vim.opt.fillchars = vim.tbl_extend("force", vim.opt.fillchars:get(), { vert = "▎" })

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
	group = vim.api.nvim_create_augroup("auto_reload", { clear = true }),
	callback = function()
		vim.cmd("checktime")
	end,
})

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
	if vim.v.shell_error ~= 0 then
		vim.api.nvim_echo({
			{ "Failed to clone lazy.nvim:\n", "ErrorMsg" },
			{ out, "WarningMsg" },
			{ "\nPress any key to exit..." },
		}, true, {})
		vim.fn.getchar()
		os.exit(1)
	end
end
vim.opt.rtp:prepend(lazypath)

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
-- This is also a good place to setup other settings (vim.opt)
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

vim.keymap.set("n", "<leader>t", function()
	vim.g.term_prev_win = vim.api.nvim_get_current_win()
	vim.g.term_prev_buf = vim.api.nvim_get_current_buf()
	vim.cmd.terminal()
end, { desc = "Open terminal" })

vim.api.nvim_create_autocmd("TermOpen", {
	group = vim.api.nvim_create_augroup("user_terminal", { clear = true }),
	callback = function()
		vim.cmd.startinsert()

		local opts = { buffer = 0, nowait = true, desc = "Exit terminal and return to previous buffer" }
		local exit_terminal = function()
			vim.cmd.stopinsert()

			local prev_win = vim.g.term_prev_win
			local cur_win = vim.api.nvim_get_current_win()

			if prev_win and vim.api.nvim_win_is_valid(prev_win) and prev_win ~= cur_win then
				vim.api.nvim_set_current_win(prev_win)
			else
				local prev_buf = vim.g.term_prev_buf
				if prev_buf and vim.api.nvim_buf_is_valid(prev_buf) then
					vim.api.nvim_win_set_buf(cur_win, prev_buf)
				end
			end
		end
		vim.keymap.set("t", "<Esc>", exit_terminal, opts)
		vim.keymap.set("t", "<C-[>", exit_terminal, opts)
	end,
})

-- Setup lazy.nvim
require("lazy").setup({
	spec = {
		{
			"catppuccin/nvim",
			name = "catppuccin",
			lazy = false,
			priority = 1000,
			config = function()
				require("catppuccin").setup({
					flavour = "mocha",
					background = {
						light = "latte",
						dark = "mocha",
					},
					transparent_background = false,
					term_colors = true,
					integrations = {
						neo_tree = true,
						telescope = true,
						gitsigns = true,
						cmp = true,
					},
					styles = {
						comments = { "italic" },
						keywords = { "italic" },
					},
				})
				vim.opt.background = "dark"
				vim.cmd.colorscheme("catppuccin")

				local function uniform_cmp_kinds()
					for kind in pairs(vim.lsp.protocol.CompletionItemKind) do
						if type(kind) == "string" then
							vim.api.nvim_set_hl(0, "CmpItemKind" .. kind, { link = "CmpItemMenu" })
							vim.api.nvim_set_hl(0, "CmpItemKind" .. kind .. "Icon", { link = "CmpItemMenu" })
						end
					end
				end

				uniform_cmp_kinds()

				local kitty_themes = {
					catppuccin = "Catppuccin-Mocha",
					["catppuccin-latte"] = "Catppuccin-Latte",
					["catppuccin-frappe"] = "Catppuccin-Frappe",
					["catppuccin-macchiato"] = "Catppuccin-Macchiato",
					["catppuccin-mocha"] = "Catppuccin-Mocha",
				}

				local function sync_kitty_theme()
					if not vim.env.KITTY_WINDOW_ID then
						return
					end

					local theme = kitty_themes[vim.g.colors_name]
						or (vim.o.background == "light" and "Catppuccin-Latte" or "Catppuccin-Mocha")
					vim.fn.jobstart({
						"kitty",
						"+kitten",
						"themes",
						"--config-file-name",
						"kitty.conf",
						"--reload-in=all",
						theme,
					}, { detach = true })
				end

				sync_kitty_theme()

				vim.api.nvim_create_autocmd("ColorScheme", {
					group = vim.api.nvim_create_augroup("kitty_theme", { clear = true }),
					pattern = "catppuccin*",
					callback = function()
						sync_kitty_theme()
						uniform_cmp_kinds()
					end,
				})
			end,
		},
		{
			"nvim-telescope/telescope.nvim",
			version = "*",
			cmd = "Telescope",
			keys = {
				{ "<leader>ff", desc = "Telescope find files" },
				{ "<leader>fg", desc = "Telescope live grep" },
				{ "<leader>fb", desc = "Telescope buffers" },
				{ "<leader>fh", desc = "Telescope help tags" },
			},
			dependencies = {
				"nvim-lua/plenary.nvim",
				{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
				"nvim-telescope/telescope-ui-select.nvim",
			},
			config = function()
				local builtin = require("telescope.builtin")
				vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Telescope find files" })
				vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Telescope live grep" })
				vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Telescope buffers" })
				vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Telescope help tags" })

				require("telescope").setup({
					extensions = {
						["ui-select"] = {
							require("telescope.themes").get_dropdown({}),
						},
					},
				})
				require("telescope").load_extension("ui-select")
			end,
		},
		{
			"nvim-treesitter/nvim-treesitter",
			event = { "BufReadPost", "BufNewFile" },
			build = ":TSUpdate",
			config = function()
				local treesitter = require("nvim-treesitter")

				treesitter.setup({})

				vim.api.nvim_create_autocmd("FileType", {
					group = vim.api.nvim_create_augroup("treesitter", { clear = true }),
					callback = function(args)
						pcall(vim.treesitter.start, args.buf)
						vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
					end,
				})
			end,
		},
		{
			"nvimtools/none-ls.nvim",
			event = { "BufReadPost", "BufNewFile" },
			dependencies = { "nvim-lua/plenary.nvim" },
			config = function()
				local null_ls = require("null-ls")
				null_ls.setup({
					sources = {
						null_ls.builtins.formatting.stylua,
						null_ls.builtins.formatting.prettier,
						-- eslint_d moved to none-ls-extras; ts_ls handles JS/TS diagnostics
					},
					debug = false,
				})
			end,
		},
		{
			"nvim-neo-tree/neo-tree.nvim",
			branch = "v3.x",
			cmd = "Neotree",
			keys = {
				{ "<leader>e", desc = "Neo-tree reveal" },
				{ "<leader>q", desc = "Neo-tree close" },
			},
			dependencies = {
				"nvim-lua/plenary.nvim",
				"MunifTanjim/nui.nvim",
				"nvim-tree/nvim-web-devicons",
				"s1n7ax/nvim-window-picker",
				"Crysthamus/nvim-file-operations",
			},
			config = function()
				require("neo-tree").setup({
					hide_root_node = true,
					enable_opened_markers = true,
					default_component_configs = {
						indent = {
							with_markers = true,
							indent_marker = "│",
							last_indent_marker = "└",
							expander_collapsed = "",
							expander_expanded = "",
						},
						icon = {
							folder_closed = "",
							folder_open = "",
							folder_empty = "󰉖",
							folder_empty_open = "󰷏",
						},
						name = {
							highlight_opened_files = true,
							use_git_status_colors = true,
						},
						git_status = {
							symbols = {
								added = "󰐕",
								modified = "󰏫",
								deleted = "󰆴",
								renamed = "󰁕",
								untracked = "󰄨",
								ignored = "󰈝",
								unstaged = "󰄱",
								staged = "󰄳",
								conflict = "󰉸",
							},
						},
						file_size = { enabled = false },
						type = { enabled = false },
						last_modified = { enabled = false },
					},
					filesystem = {
						use_libuv_file_watcher = true,
						follow_current_file = {
							enabled = true,
							leave_dirs_open = false,
						},
						group_empty_dirs = true,
						window = {
							width = 32,
							min_width = 28,
							max_width = 50,
						},
					},
				})
				vim.keymap.set("n", "<leader>e", "<cmd>Neotree filesystem reveal<cr>", { desc = "Neo-tree reveal" })
				vim.keymap.set("n", "<leader>q", "<cmd>Neotree close<cr>", { desc = "Neo-tree close" })
			end,
		},
		{
			"Crysthamus/nvim-file-operations",
			config = function()
				require("nvim-file-operations").setup()
			end,
		},
		{
			"s1n7ax/nvim-window-picker",
			version = "2.*",
			config = function()
				require("window-picker").setup({
					filter_rules = {
						include_current_win = false,
						autoselect_one = true,
						bo = {
							filetype = { "neo-tree", "neo-tree-popup", "notify" },
							buftype = { "terminal", "quickfix" },
						},
					},
				})
			end,
		},
		{
			"nvim-lualine/lualine.nvim",
			event = "VimEnter",
			dependencies = {
				"catppuccin/nvim",
				"nvim-tree/nvim-web-devicons",
			},
			opts = {
				options = {
					theme = "catppuccin-nvim",
				},
			},
		},
		{
			"rachartier/tiny-inline-diagnostic.nvim",
			event = "VeryLazy",
			priority = 1000,
			config = function()
				require("tiny-inline-diagnostic").setup({
					transparent_bg = true,
					options = {
						show_all_diags_on_cursorline = true,
						overwrite_events = { "BufEnter", "LspAttach" },
					},
				})
				vim.diagnostic.config({ virtual_text = false })

				vim.schedule(function()
					for _, buf in ipairs(vim.api.nvim_list_bufs()) do
						if vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buftype == "" then
							vim.api.nvim_exec_autocmds({ "BufEnter", "LspAttach" }, { buffer = buf, modeline = false })
						end
					end
				end)
			end,
		},
		{
			"mason-org/mason-lspconfig.nvim",
			event = "VeryLazy",
			opts = {
				ensure_installed = { "lua_ls", "rust_analyzer", "ts_ls" },
			},
			dependencies = {
				{ "mason-org/mason.nvim", opts = {} },
				"neovim/nvim-lspconfig",
				"hrsh7th/cmp-nvim-lsp",
			},
			config = function(_, opts)
				vim.lsp.config("*", {
					capabilities = require("cmp_nvim_lsp").default_capabilities(),
				})

				require("mason-lspconfig").setup(opts)

				vim.lsp.config("lua_ls", {
					on_init = function(client)
						local root = client.workspace_folders and client.workspace_folders[1].name
						if
							root
							and root ~= vim.fn.stdpath("config")
							and (vim.uv.fs_stat(root .. "/.luarc.json") or vim.uv.fs_stat(root .. "/.luarc.jsonc"))
						then
							return
						end

						local library = {
							vim.env.VIMRUNTIME,
							"${3rd}/luv/library",
							vim.fn.stdpath("data") .. "/lazy/lazy.nvim",
						}

						client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua or {}, {
							runtime = {
								version = "LuaJIT",
								path = {
									"lua/?.lua",
									"lua/?/init.lua",
								},
							},
							workspace = {
								checkThirdParty = false,
								library = library,
							},
							completion = {
								callSnippet = "Replace",
								keywordSnippet = "Both",
							},
							hint = {
								enable = true,
								setType = true,
							},
						})
					end,
				})
			end,
		},
		{
			"hrsh7th/nvim-cmp",
			event = "InsertEnter",
			dependencies = {
				"hrsh7th/cmp-nvim-lsp",
				"hrsh7th/cmp-buffer",
				"hrsh7th/cmp-path",
				"hrsh7th/cmp-cmdline",
				"L3MON4D3/LuaSnip",
				"saadparwaiz1/cmp_luasnip",
				"ray-x/lsp_signature.nvim",
				"rafamadriz/friendly-snippets",
				"onsails/lspkind.nvim",
				{ "windwp/nvim-autopairs", config = true },
			},
			config = function()
				local cmp_autopairs = require("nvim-autopairs.completion.cmp")
				local cmp = require("cmp")

				cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())
				require("luasnip.loaders.from_vscode").lazy_load()

				local lspkind = require("lspkind")
				cmp.setup({
					snippet = {
						expand = function(args)
							require("luasnip").lsp_expand(args.body) -- For `luasnip` users.
						end,
					},
					window = {
						completion = {
							border = "none",
							winhighlight = "Normal:Pmenu,FloatBorder:Pmenu,CursorLine:PmenuSel,Search:None",
						},
						documentation = {
							border = "none",
							winhighlight = "Normal:NormalFloat,FloatBorder:NormalFloat",
						},
					},
					formatting = {
						fields = { "icon", "abbr", "kind", "menu" },
						format = lspkind.cmp_format({
							maxwidth = {
								-- prevent the popup from showing more than provided characters (e.g 50 will not show more than 50 characters)
								-- can also be a function to dynamically calculate max width such as
								-- menu = function() return math.floor(0.45 * vim.o.columns) end,
								menu = 50, -- leading text (labelDetails)
								abbr = 50, -- actual suggestion item
							},
							ellipsis_char = "...", -- when popup menu exceed maxwidth, the truncated part would show ellipsis_char instead (must define maxwidth first)
							show_labelDetails = true, -- show labelDetails in menu. Disabled by default

							-- The function below will be called before any actual modifications from lspkind
							-- so that you can provide more controls on popup customization. (See [#30](https://github.com/onsails/lspkind-nvim/pull/30))
							before = function(entry, vim_item)
								-- ...
								return vim_item
							end,
						}),
					},
					mapping = cmp.mapping.preset.insert({
						["<C-b>"] = cmp.mapping.scroll_docs(-4),
						["<C-d>"] = cmp.mapping.scroll_docs(4), -- C-f is Kitty search
						["<C-Space>"] = cmp.mapping.complete(),
						["<C-e>"] = cmp.mapping.abort(),
						["<CR>"] = cmp.mapping.confirm({ select = true }), -- Accept currently selected item. Set `select` to `false` to only confirm explicitly selected items.
					}),
					sources = cmp.config.sources({
						{ name = "nvim_lsp" },
						{ name = "luasnip" }, -- For luasnip users.
					}, {
						{ name = "buffer" },
					}),
				})
			end,
		},
		{
			"lewis6991/gitsigns.nvim",
			event = { "BufReadPost", "BufNewFile" },
			config = function()
				require("gitsigns").setup({
					signs = {
						add = { text = "┃" },
						change = { text = "┃" },
						delete = { text = "_" },
						topdelete = { text = "‾" },
						changedelete = { text = "~" },
						untracked = { text = "┆" },
					},
					signs_staged = {
						add = { text = "┃" },
						change = { text = "┃" },
						delete = { text = "_" },
						topdelete = { text = "‾" },
						changedelete = { text = "~" },
						untracked = { text = "┆" },
					},
					signs_staged_enable = true,
					signcolumn = true,
					numhl = false,
					linehl = false,
					word_diff = false,
					watch_gitdir = {
						follow_files = true,
					},
					auto_attach = true,
					attach_to_untracked = false,
					current_line_blame = false,
					current_line_blame_opts = {
						virt_text = true,
						virt_text_pos = "eol",
						delay = 1000,
						ignore_whitespace = false,
						virt_text_priority = 100,
						use_focus = true,
					},
					current_line_blame_formatter = "<author>, <author_time:%R> - <summary>",
					sign_priority = 6,
					update_debounce = 100,
					max_file_length = 40000,
					preview_config = {
						style = "minimal",
						relative = "cursor",
						row = 0,
						col = 1,
					},
					on_attach = function(bufnr)
						local gitsigns = require("gitsigns")

						local function map(mode, l, r, opts)
							opts = opts or {}
							opts.buffer = bufnr
							vim.keymap.set(mode, l, r, opts)
						end

						map("n", "]c", function()
							if vim.wo.diff then
								vim.cmd.normal({ "]c", bang = true })
							else
								gitsigns.nav_hunk("next")
							end
						end)

						map("n", "[c", function()
							if vim.wo.diff then
								vim.cmd.normal({ "[c", bang = true })
							else
								gitsigns.nav_hunk("prev")
							end
						end)

						map("n", "<leader>hs", gitsigns.stage_hunk)
						map("n", "<leader>hr", gitsigns.reset_hunk)

						map("v", "<leader>hs", function()
							gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
						end)

						map("v", "<leader>hr", function()
							gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
						end)

						map("n", "<leader>hS", gitsigns.stage_buffer)
						map("n", "<leader>hR", gitsigns.reset_buffer)
						map("n", "<leader>hp", gitsigns.preview_hunk)
						map("n", "<leader>hi", gitsigns.preview_hunk_inline)

						map("n", "<leader>hb", function()
							gitsigns.blame_line({ full = true })
						end)

						map("n", "<leader>hd", gitsigns.diffthis)
						map("n", "<leader>hD", function()
							gitsigns.diffthis("~")
						end)

						map("n", "<leader>hQ", function()
							gitsigns.setqflist("all")
						end)
						map("n", "<leader>hq", gitsigns.setqflist)

						map("n", "<leader>tb", gitsigns.toggle_current_line_blame)
						map("n", "<leader>tw", gitsigns.toggle_word_diff)

						map({ "o", "x" }, "ih", gitsigns.select_hunk)
					end,
				})
			end,
		},
	},
	-- Configure any other settings here. See the documentation for more details.
	-- colorscheme that will be used when installing plugins.
	install = { colorscheme = { "catppuccin" } },
	-- automatically check for plugin updates
	checker = { enabled = false },
})

vim.lsp.handlers["textDocument/hover"] = function(err, result, ctx, config)
	return vim.lsp.handlers.hover(
		err,
		result,
		ctx,
		vim.tbl_extend("force", config or {}, {
			border = "rounded",
			max_width = 80,
			max_height = 25,
		})
	)
end

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("user_lsp_keymaps", { clear = true }),
	callback = function(args)
		local map = function(mode, lhs, rhs, desc)
			vim.keymap.set(mode, lhs, rhs, { buffer = args.buf, desc = desc })
		end

		map("n", "K", vim.lsp.buf.hover, "LSP hover")
		map("n", "gd", vim.lsp.buf.definition, "Go to definition")
		map("n", "gr", vim.lsp.buf.references, "References")
		map("n", "gi", vim.lsp.buf.implementation, "Go to implementation")
		map("n", "<leader>ca", vim.lsp.buf.code_action, "Code action")
		map("n", "<leader>rn", vim.lsp.buf.rename, "Rename")
		map("n", "[d", function()
			vim.diagnostic.jump({ count = -1 })
		end, "Prev diagnostic")
		map("n", "]d", function()
			vim.diagnostic.jump({ count = 1 })
		end, "Next diagnostic")
		map("n", "<leader>gf", function()
			vim.lsp.buf.format({
				async = true,
			})
		end, "Format buffer")
	end,
})
