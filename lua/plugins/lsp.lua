return {
    -- 1. 代码高亮--treesitter
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        lazy = false,
    },
    {
        "stevearc/dressing.nvim",
        lazy = false,
        opts = {
            input = { enabled = true },
            select = {
                enabled = true,
                backend = { "telescope", "builtin" }, -- 强制尝试调用 telescope
                builtin = {
                    relative = "editor",
                    border = "rounded", -- 让边框圆润一点
                },
            },
        },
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
            local capabilities = require("cmp_nvim_lsp").default_capabilities()

            -- 核心修复：显式声明编码，消除红字报错
            capabilities.offsetEncoding = { "utf-16" }

            -- 标准的插件 setup 流程
            vim.lsp.config("clangd", {
                capabilities = capabilities,
                cmd = {
                    "clangd",
                    "--background-index",
                    "--offset-encoding=utf-16", -- 强制协议一致
                },
            })

            vim.lsp.config("lua_ls", { capabilities = capabilities })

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

            -- find be filename
            vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "查找文件" })
            -- find by keywords
            vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "全局搜索文字" })
            -- open current list
            vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "查看当前打开的列表" })
            -- open help list
            vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "查找帮助文档" })
            -- open references list
            vim.keymap.set("n", "gr", builtin.lsp_references, { buffer = bufnr, desc = "查找应用" })
            -- jump: go to definitions
            vim.keymap.set("n", "gD", builtin.lsp_definitions, { buffer = bufnr, desc = "telescope跳转到定义" })
            -- jump: go to implementations
            vim.keymap.set(
                "n",
                "gi",
                builtin.lsp_implementations,
                { buffer = bufnr, desc = "telescope跳转到实现" }
            )
            -- open document symbols
            vim.keymap.set(
                "n",
                "<leader>ds",
                builtin.lsp_document_symbols,
                { buffer = bufnr, desc = "Document symbols" }
            )
            -- 当前工作目录问题点：
            vim.keymap.set('n', '<leader>dd', builtin.diagnostics, { desc = 'Lists Diagnostics for current workspace' })
            -- 当前文件问题点：
            vim.keymap.set('n', '<leader>df', function()
                builtin.diagnostics({ bufnr = 0 })
            end, { desc = 'Lists Diagnostics for current file' })
        end,
    },
    -- 2. LSP 代码检测 lspconfig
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
            capabilities.offsetEncoding = { "utf-16", "utf-8" }

            vim.lsp.config("clangd", {
                capabilities = capabilities,
                cmd = {
                    "clangd",
                    "--background-index",
                    "--clang-tidy",
                    "--header-insertion=iwyu",
                    "--completion-style=detailed",
                    "--function-arg-placeholders",
                    "--fallback-style=llvm",
                    -- 这一行是核心：强制 clangd 使用 utf-16，绕过协议冲突
                    "--offset-encoding=utf-16",
                },
                filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
                on_attach = function(client, bufnr)
                    -- 这里就是你发出的那段：创建切换头文件的命令
                    vim.api.nvim_buf_create_user_command(bufnr, "ClangdSwitch", function()
                        -- 简单的切换逻辑：
                        local params = vim.lsp.util.make_text_document_params(bufnr)
                        client.request("textDocument/switchSourceHeader", params, function(err, result)
                            if result then
                                vim.cmd.edit(vim.uri_to_fname(result))
                            end
                        end, bufnr)
                    end, { desc = "在源文件和头文件间切换" })

                    -- 绑定快捷键（比如按下 <leader>sw 切换）
                    vim.keymap.set("n", "<leader>sw", "<cmd>ClangdSwitch<cr>", { buffer = bufnr })
                end,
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
            vim.keymap.set("n", "K", vim.lsp.buf.hover, { desc = "显示悬浮说明" })
            vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { desc = "变量重命名" })
            vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "修复建议" })
            vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "跳转到定义" })
            -- 跳转到下一个错误/警告 (Next Diagnostic)
            vim.keymap.set("n", "]d", vim.diagnostic.goto_next, { desc = "Next Diagnostic" })
            -- 跳转到上一个错误/警告 (Previous Diagnostic)
            vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, { desc = "Reverse Diagnostic" })
            -- 弹窗显示当前行的详细错误信息 (类似于鼠标悬停效果)
            vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show Line Diagnostic" })
            -- 将全项目的所有错误列在底部面板中 (Quickfix List)
            vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Open Diagnostic List" })
        end,
    },
    -- 3. CMP 代码自动补全 nvim-cmp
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
    -- 4. 函数提示高亮
    {
        "ray-x/lsp_signature.nvim",
        event = "InsertEnter",
        opts = {
            bind = true,
            handler_opts = {
                border = "rounded",
            },
            floating_window = true,
            hint_enable = true,
        },
    },
}
