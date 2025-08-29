-- ~/.config/nvim/lua/plugins/git.lua
return {
  {
    "sindrets/diffview.nvim",
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Diff View" },
    },
  },
}
