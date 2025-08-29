return {
  {
    "NeogitOrg/neogit",
    dependencies = {
      "nvim-lua/plenary.nvim", -- required
      "sindrets/diffview.nvim", -- optional - Diff integration

      -- Only one of these is needed.
      "nvim-telescope/telescope.nvim", -- optional
      "ibhagwan/fzf-lua", -- optional
      "echasnovski/mini.pick", -- optional
      "folke/snacks.nvim", -- optional
    },
    opts = {
      integrations = { diffview = true }, -- 启用 Diff 集成
    },
    keys = { -- 在这里定义快捷键
      -- 基础快捷键
      { "<leader>gs", "<cmd>Neogit<cr>", desc = "Neogit Status" },
      { "<leader>gc", "<cmd>Neogit commit<cr>", desc = "Neogit Commit" },

      -- 高级用法（带参数）
      { "<leader>gg", "<cmd>Neogit cwd=%:p:h<cr>", desc = "Neogit (Current File Dir)" },
      { "<leader>gp", "<cmd>Neogit kind=push<cr>", desc = "Neogit Push" },
    },
  },
}
