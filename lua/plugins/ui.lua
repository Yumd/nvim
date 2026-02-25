-- lua/plugins/ui.lua
return {
    {
        "folke/which-key.nvim",
        event = "VeryLazy", -- 只有在你按键时才加载，完全不影响启动速度
        init = function()
            vim.o.timeout = true
            vim.o.timeoutlen = 300 -- 设置弹出等待时间（300毫秒）
        end,
        opts = {
            -- 这里可以放你的个性化设置
        },
    },
    -- 1. 主题插件
    {
        "folke/tokyonight.nvim",
        lazy = false,
        priority = 1000,
        opts = {
        },
        config = function()
            vim.cmd [[colorscheme tokyonight-moon]]
        end,
    },

    -- 2. nvim-tree 配置
    {
        "nvim-tree/nvim-tree.lua",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            require("nvim-tree").setup({
                -- 你的个性化设置
                view = { width = 30 },
                renderer = { group_empty = true },
            })
            -- 快捷键设置
            vim.keymap.set("n", "<leader>t", ":NvimTreeToggle<CR>", { desc = "Toggle NvimTree" })
        end,
    },
}
