return { -- 确保 nvim-treesitter 插件已正确配置
{
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
        -- 确保 ensure_installed 表存在
        if not opts.ensure_installed then
            opts.ensure_installed = {}
        end
        -- 将自定义解析器添加到自动安装列表
        table.insert(opts.ensure_installed, "fgfh") -- 替换 "zimbu" 为你的解析器名称

        -- 获取解析器配置
        local parser_config = require("nvim-treesitter.parsers").get_parser_configs()
        -- 定义你的自定义解析器
        parser_config.fgfh = { -- 将 "zimbu" 替换为你的解析器名称
            install_info = {
                url = "D:/zzzz/dev_treesitter/tree-sitter-fgfh", -- 本地路径或 Git 仓库地址
                files = {"src/parser.c"} -- 必需的文件列表
                -- 可选字段：
                -- branch = "main", -- 如果 Git 仓库默认分支不是 master
                -- generate_requires_npm = false, -- 如果解析器不依赖 npm
                -- requires_generate_from_grammar = false, -- 如果目录已包含预生成的 parser.c
                -- revision = "specific_commit_hash", -- 如果想锁定特定提交
            },
            filetype = "gac" -- 如果文件类型与解析器名称不匹配，则在此指定
        }
    end
}}

-- D:\zzzz\exe_neovim\zzzz_dev\tree-sitter-fgfh
