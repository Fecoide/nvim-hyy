return {
  -- 1. 配置 mini.icons (LazyVim 默认使用)
  {
    "echasnovski/mini.icons",
    lazy = true,
    opts = {
      -- 自定义文件类型图标
      file = {
        -- [".gitignore"] = { glyph = "", hl = "MiniIconsGrey" },
      },
      -- 自定义文件扩展名图标
      extension = {
        gac = { glyph = "", hl = "MiniIconsPurple" },
        fyc = { glyph = "󱐀", hl = "MiniIconsPurple" },
      },
      -- 自定义文件名图标
      filetype = {
        -- gitcommit = { glyph = "", hl = "MiniIconsRed" },
      },
      -- 自定义目录图标
      directory = {
        -- [".vscode"] = { glyph = "󰨞", hl = "MiniIconsBlue" },
      },
      -- LSP 相关图标
      lsp = {
        -- method = { glyph = "󰆧", hl = "MiniIconsBlue" },
      },
    },
    config = function(_, opts)
      require("mini.icons").setup(opts)
      -- 确保 mini.icons 作为默认图标提供者
      MiniIcons.mock_nvim_web_devicons()
    end,
  },
}
