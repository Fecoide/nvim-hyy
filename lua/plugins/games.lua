return {
  -- ========
  {
    "tamton-aquib/duck.nvim",
    config = function()
      vim.keymap.set("n", "<leader>dd", function()
        require("duck").hatch("", 5)
      end, { desc = "Duck: Hatch a duck" })

      vim.keymap.set("n", "<leader>dk", function()
        require("duck").cook()
      end, { desc = "Duck: Cook current duck" })

      vim.keymap.set("n", "<leader>da", function()
        require("duck").cook_all()
      end, { desc = "Duck: Cook all ducks" })
    end,
  },
  -- ========
  {
    "Eandrju/cellular-automaton.nvim",
    keys = {
      { "<leader>gor", "<cmd>CellularAutomaton make_it_rain<CR>", desc = "Make it Rain" },
      { "<leader>gol", "<cmd>CellularAutomaton game_of_life<CR>", desc = "Game of Life" },
      { "<leader>gos", "<cmd>CellularAutomaton scramble<CR>", desc = "Scramble" },
    },
  },
  -- ========
}
