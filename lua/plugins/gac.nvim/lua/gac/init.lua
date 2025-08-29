local M = {}

local syntax_check = require("gac.syntax_check")

function M.setup()
  -- 检查是否已经加载
  if vim.g.qhira_loaded then
    return
  end
  vim.g.qhira_loaded = true

  -- 注册文件类型
  vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
    pattern = "*.gac",
    callback = function()
      vim.bo.filetype = "gac"
    end,
  })

  -- 设置语法检测
  syntax_check.setup()
end

return M
