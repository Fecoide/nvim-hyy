return {
    "akinsho/bufferline.nvim",
    version = "*",
    dependencies = "nvim-tree/nvim-web-devicons",
    event = "UIEnter", -- 关键：在所有界面元素加载后初始化

    config = function()
        -- 基础必须配置
        vim.opt.termguicolors = true

        -- 延迟加载确保稳定性
        vim.schedule(function()
            require("bufferline").setup({
                options = {
                    mode = "buffers",
                    separator_style = {'⣿', '⣿'},
                    indicator = {
                        style = "underline"
                    },
                    always_show_bufferline = false, -- 修复空白行问题
                    offsets = {{
                        filetype = "neo-tree",
                        text = "EXPLORER",
                        highlight = "Directory",
                        separator = true
                    }}
                }
            })

            -- 动态显示/隐藏 tabline
            vim.api.nvim_create_autocmd({"BufAdd", "BufEnter"}, {
                callback = function()
                    local buf_count = #vim.fn.getbufinfo({
                        buflisted = 1
                    })
                    vim.opt.showtabline = buf_count > 1 and 2 or 0
                end
            })
        end)
    end
}
