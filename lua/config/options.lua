-- ==========================================
-- 1. 基础全局配置 (必须放在最前面)
-- ==========================================
-- leader键设置
vim.g.mapleader = " " -- 设置空格为 Leader 键
-- 行号设置
vim.opt.number = true -- 显示行号
vim.opt.relativenumber = true -- 显示相对行号（Vim 核心体验）
vim.opt.cursorline = true -- 高亮当前行
-- 剪贴板设置
vim.opt.clipboard = "unnamedplus" -- 共享系统剪贴板
-- 基础缩进设置
vim.opt.tabstop = 4 -- 一个 Tab 等于 4 个空格的宽度
vim.opt.softtabstop = 4 -- 编辑模式下按退格键退回 4 个空格
vim.opt.shiftwidth = 4 -- 每一级缩进的宽度
vim.opt.expandtab = true -- 把 Tab 自动转换为空格（推荐，避免不同编辑器乱码）
