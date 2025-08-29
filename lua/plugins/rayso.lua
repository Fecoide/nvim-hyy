return {
  "TobinPalmer/rayso.nvim",
  config = function()
    require("rayso").setup({
      open_cmd = 'start ""',
      options = {
        logging_path = "D:/zzzz/exe_neovim/nvim-hyy/lua/plugins/rayso/", -- Notices the trailing slash
        logging_file = "rayso",
        logging_enabled = true,
        theme = "midnight",
      },
    })
    vim.keymap.set("v", "<leader>rs", require("lib.create").create_snippet)
  end,
}
