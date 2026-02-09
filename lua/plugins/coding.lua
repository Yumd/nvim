return {
    {
		"stevearc/conform.nvim",
		event = { "BufWritePre" }, -- 绝招：保存文件时自动格式化
		cmd = { "ConformInfo" },
		keys = {
			{
				"<leader>f", -- 快捷键设为空格+f
				function()
					require("conform").format({ async = true, lsp_fallback = true })
				end,
				mode = "",
				desc = "Format buffer",
			},
		},
		opts = {
			formatters_by_ft = {
				lua = { "stylua" },
				c = { "clang-format" }, -- 适合你的 test.c
				cpp = { "clang-format" },
				python = { "isort", "black" },
			},
			-- 保存时自动格式化的开关
			format_on_save = { timeout_ms = 500, lsp_fallback = true },
		},
	},
	{
		"mason-org/mason.nvim",
		ui = {
			icons = {
				package_installed = "✓",
				package_pending = "➜",
				package_uninstalled = "✗",
			},
		},
		config = function()
			require("mason").setup()
		end,
	},
}
