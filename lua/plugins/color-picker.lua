return {
  {
    "ziontee113/color-picker.nvim",
    config = function()
      vim.keymap.set("n", "<C-p>", "<cmd>PickColor<cr>", opts)
      vim.keymap.set("i", "<C-p>", "<cmd>PickColorInsert<cr>", opts)
      require("color-picker").setup({
        ["icons"] = { "_", "" },
      })
    end,
  },
}
