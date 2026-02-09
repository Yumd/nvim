return {
    {
		"folke/flash.nvim",
		event = "VeryLazy",
		opts = {},
		keys = {
			-- 核心：实现视频中的 e 键跳转逻辑
			{
				"e",
				mode = { "n", "x", "o" },
				function()
					require("flash").jump()
				end,
				desc = "Flash Jump",
			},
		},
	},
}
