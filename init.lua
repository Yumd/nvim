-- 放在 init.lua 靠前的位置
local ok, ts_utils = pcall(require, "nvim-treesitter.utils")
if ok then
	-- 如果旧函数不存在，就从新位置映射过来
	if not vim.treesitter.ft_to_lang then
		vim.treesitter.ft_to_lang = function(ft)
			return vim.treesitter.language.get_lang(ft) or ft
		end
	end
end
-- 2. 基础配置
-- ==========================================
require("config.options")

-- ==========================================
-- 2. 自动安装 lazy.nvim (Bootstrap)
-- ==========================================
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

require("lazy").setup("plugins")

vim.api.nvim_create_autocmd("FileType", {
	pattern = { "c", "lua", "cpp" },
	callback = function()
		vim.treesitter.start()
	end,
})

vim.lsp.enable("clangd")
vim.lsp.enable("lua_ls")
