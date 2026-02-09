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

-- 放在 init.lua 最开头
local util = require("vim.lsp.util")
local old_make_position_params = util.make_position_params

-- 强制重写此函数，确保无论哪个插件调用它，都会带上 offset_encoding
---@diagnostic disable-next-line: duplicate-set-field
util.make_position_params = function(window, offset_encoding)
	-- 如果插件没传 encoding，我们强制给它一个 utf-16
	local params = old_make_position_params(window, offset_encoding or "utf-16")
	return params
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

vim.api.nvim_create_autocmd({ "CursorMoved" }, {
	desc = "Center When Cursor Line Significantly Changed",
	pattern = "*",
	callback = (function()
		local initialCursorPos = vim.fn.getcurpos()
		local prevLine = initialCursorPos[2]
		return function()
			local curr_cursor_pos = vim.fn.getcurpos()
			local currLine = curr_cursor_pos[2]
			if math.abs(prevLine - currLine) > 10 then
				vim.cmd("norm! zz")
			end
			prevLine = currLine
		end
	end)(),
})
