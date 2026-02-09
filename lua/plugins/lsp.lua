return {
	-- 1. 核心高亮插件
	{
		"nvim-treesitter/nvim-treesitter",
		build = ":TSUpdate",
		lazy = false,
	},
	{
		"nvim-telescope/telescope.nvim",
		branch = "0.1.x",
		dependencies = {
			"nvim-lua/plenary.nvim",
			-- 推荐安装这个来提升搜索速度
			{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
		},
		config = function()
			local builtin = require("telescope.builtin")
			local actions = require("telescope.actions")

			-- 基础配置
			require("telescope").setup({
				defaults = {
					mappings = {
						i = {
							["<C-j>"] = "move_selection_next",
							["<C-k>"] = "move_selection_previous",
						},
						n = {
							["q"] = actions.close,
						},
					},
					preview = {
						treesitter = false,
					},
				},
			})

			-- 核心快捷键：空格 + s (search) 开头
			vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "查找文件" })
			vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "全局搜索文字" })
			vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "查看当前打开的列表" })
			vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "查找帮助文档" })
		end,
	},
	-- 2. LSP 基础配置
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			"williamboman/mason.nvim", -- 你已经有了
			"williamboman/mason-lspconfig.nvim",
			"hrsh7th/cmp-nvim-lsp",
		},
		config = function()
			require("mason").setup()
			require("mason-lspconfig").setup({
				ensure_installed = { "clangd", "lua_ls" },
			})

			local capabilities = require("cmp_nvim_lsp").default_capabilities()

			vim.lsp.config("clangd", {
				capabilities = capabilities,
			})

			vim.lsp.config("lua_ls", {
				capabilities = capabilities,
				settings = {
					Lua = {
						diagnostics = { globals = { "vim" } },
					},
				},
			})

			-- 这里放 LSP 的快捷键，比如 gd 跳转到定义
			vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "跳转到定义" })
			vim.keymap.set("n", "K", vim.lsp.buf.hover, { desc = "显示悬浮说明" })
			vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { desc = "变量重命名" })
		end,
	},
	{
		"hrsh7th/nvim-cmp",
		dependencies = {
			"hrsh7th/cmp-nvim-lsp",
			"hrsh7th/cmp-path",
			"L3MON4D3/LuaSnip",
			"saadparwaiz1/cmp_luasnip",
		},
		config = function()
			local cmp = require("cmp")
			local luasnip = require("luasnip")

			cmp.setup({
				snippet = {
					expand = function(args)
						luasnip.lsp_expand(args.body)
					end,
				},
				mapping = cmp.mapping.preset.insert({
					["<Tab>"] = cmp.mapping.select_next_item(),
					["<S-Tab>"] = cmp.mapping.select_prev_item(),
					["<CR>"] = cmp.mapping.confirm({ select = true }),
					["<C-Space>"] = cmp.mapping.complete(),
				}),
				sources = cmp.config.sources({
					{ name = "nvim_lsp" },
					{ name = "luasnip" },
				}, {
					{ name = "path" },
				}),
			})
		end,
	},
}
