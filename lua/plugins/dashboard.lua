return {
  {
    "nvimdev/dashboard-nvim",
    lazy = false, -- As https://github.com/nvimdev/dashboard-nvim/pull/450, dashboard-nvim shouldn't be lazy-loaded to properly handle stdin.
    opts = function()
      local logo = [[
                                                                   
      ████ ██████           █████      ██                    
     ███████████             █████                            
     █████████ ███████████████████ ███   ███████████  
    █████████  ███    █████████████ █████ ██████████████  
   █████████ ██████████ █████████ █████ █████ ████ █████  
 ███████████ ███    ███ █████████ █████ █████ ████ █████ 
██████  █████████████████████ ████ █████ █████ ████ ██████

You are the most important line in my life's code.
      ]]
      logo = string.rep("\n", 3) .. logo .. string.rep("\n", 3)
      --       local logo = [[
      -- ⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠤⣄⠀⠀⠀⠀⠀
      -- ⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⡇⠀⠀⠀⠀
      -- ⠀⠀⠀⠀⠀⢀⣤⣴⣶⣶⣶⣶⣶⣦⣤⡄⠊⠀⠀⠀⠀⠀
      -- ⠀⠦⣤⣶⣾⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⣄⠀⠀⠀⠀
      -- ⠀⠀⣼⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⡀⠀⠀
      -- ⠀⣸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣧⠀⠀
      -- ⣠⣿⣿⣿⡿⢻⣿⣿⣿⣿⣿⣿⢿⣿⣿⣿⣿⣿⣿⣿⡧⠀
      -- ⠉⢹⣿⣿⢓⣺⡿⠟⠛⠛⢻⣿⣼⣿⣿⣿⣿⣿⣿⣿⣇⠀
      -- ⠀⢸⣿⣿⠉⠀⠀⠀⠀⠀⠀⠀⠈⢀⣿⡿⠿⢿⣿⣿⣿⠀
      -- ⡀⠈⣿⣿⡀⠀⠀⠠⠄⠀⠀⠀⠀⢸⣿⣗⠏⢪⣿⣿⣿⡇
      -- ⠀⢀⡈⣿⣷⣤⣄⣀⠀⠀⠀⢀⣤⣿⣿⣷⣾⣿⣿⣿⣿⣧
      -- ⠀⠘⠉⢹⣿⣿⣿⣿⣿⡇⠀⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿
      -- ⠀⠀⠀⣾⣿⣿⠟⡿⠟⡁⠄⠚⠉⠀⠘⢿⣿⣿⣿⣿⣿⡇
      -- ⠀⠀⠀⣿⠟⠁⠈⠉⠁⠀⠀⠀⠀⠀⠀⠀⠙⡿⠿⠏⠿⠃
      -- ⠀⠀⠀⡜⠀⠀⠀⠀Neovim⠀⠀⠀⠘⡄⠀⠀⠀
      -- ]]
      --       logo = string.rep("\n", 1) .. logo .. string.rep("\n", 1)
      -- Whispering sweet nothings to my code.

      local opts = {
        theme = "doom",
        hide = {
          -- this is taken care of by lualine
          -- enabling this messes up the actual laststatus setting after loading a file
          statusline = false,
        },
        config = {
          header = vim.split(logo, "\n"),
                -- stylua: ignore
                center = {{
                    action = function()
                        vim.api.nvim_input("<cmd>Neotree<cr>")
                    end,
                    desc = " Explorer",
                    icon = "󰙅 ",
                    key = "e"
                }, {
                    action = 'lua LazyVim.pick()()',
                    desc = " Find File",
                    icon = " ",
                    key = "f"
                }, -- {
                --     action = "ene | startinsert",
                --     desc = " New File",
                --     icon = " ",
                --     key = "n"
                -- },
                -- {
                --     action = 'lua LazyVim.pick("oldfiles")()',
                --     desc = " Recent Files",
                --     icon = " ",
                --     key = "r"
                -- },
                {
                    action = 'lua LazyVim.pick("live_grep")()',
                    desc = " Find Text",
                    icon = " ",
                    key = "g"
                }, {
                    action = 'lua LazyVim.pick.config_files()()',
                    desc = " Config",
                    icon = " ",
                    key = "c"
                }, {
                    action = function()
                        vim.api.nvim_input("<cmd>qa<cr>")
                    end,
                    desc = " Quit",
                    icon = " ",
                    key = "q"
                }},
          footer = function()
            -- local stats = require("lazy").stats()
            -- local ms = (math.floor(stats.startuptime * 100 + 0.5) / 100)
            -- return { "⚡ Neovim loaded " .. stats.loaded .. "/" .. stats.count .. " plugins in " .. ms .. "ms" }
            local time = tonumber(os.date("%H")) -- 获取当前小时 (0-23)
            local greeting

            if time >= 5 and time < 12 then
              greeting = "  Good Morning, Lovely!"
            elseif time >= 12 and time < 18 then
              greeting = "  Good Afternoon, Lovely!"
            else
              greeting = "  Good Night, Dear!"
            end

            return { greeting }
          end,
        },
      }

      for _, button in ipairs(opts.config.center) do
        button.desc = button.desc .. string.rep(" ", 43 - #button.desc)
        button.key_format = "  %s"
      end

      -- open dashboard after closing lazy
      if vim.o.filetype == "lazy" then
        vim.api.nvim_create_autocmd("WinClosed", {
          pattern = tostring(vim.api.nvim_get_current_win()),
          once = true,
          callback = function()
            vim.schedule(function()
              vim.api.nvim_exec_autocmds("UIEnter", {
                group = "dashboard",
              })
            end)
          end,
        })
      end

      return opts
    end,
  },
}
