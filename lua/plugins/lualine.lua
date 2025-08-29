return {
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    lazy = true,
    config = function()
      require("lualine").setup({
        options = {
          section_separators = {
            left = "",
            right = "",
          },
          component_separators = {
            left = "",
            right = "",
          },
          disabled_filetypes = {
            statusline = { "dashboard" },
          },
        },
        sections = {
          lualine_a = {
            {
              "mode",
              fmt = function(str)
                local mode_map = {
                  ["NORMAL"] = "",
                  ["INSERT"] = "",
                  ["VISUAL"] = "󰈈",
                  ["V-LINE"] = "󱀦",
                  ["V-BLOCK"] = "󰡫",
                  ["REPLACE"] = "󰛔",
                  ["COMMAND"] = "󰘳",
                  ["O-PENDING"] = "",
                  ["TERMINAL"] = "",
                }
                return mode_map[str] or str
              end,
            },
          },
          lualine_b = { "branch", "diff", "diagnostics" },
          lualine_c = {
            {
              "filename",
              symbols = {
                modified = "", -- Text to show when the file is modified.
                readonly = "", -- Text to show when the file is non-modifiable or readonly.
                unnamed = "󰄮", -- Text to show for unnamed buffers.
                newfile = "󰈔", -- Text to show for newly created file before first write
              },
            },
            {
              "datetime",
              -- options: default, us, uk, iso, or your own format string ("%H:%M", etc..)
              style = "%H:%M",
            },
          },
          lualine_x = {
            { "encoding" },
            {
              "fileformat",
              symbols = {
                unix = "", -- e712
                -- dos = '', -- e70f
                dos = "󰍳", -- e70f
                mac = "", -- e711
              },
            },
            { "filetype" },
          },
          lualine_y = { "progress" },
          lualine_z = { "location" },
        },
        inactive_sections = {
          lualine_a = {},
          lualine_b = {},
          lualine_c = { "filename" },
          lualine_x = { "location" },
          lualine_y = {},
          lualine_z = {},
        },
        tabline = {},
        winbar = {},
        inactive_winbar = {},
        extensions = {},
      })
    end,
  },
}
