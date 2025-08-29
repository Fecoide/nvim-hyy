-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
-- markdown config
vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function()
    -- 1. 禁用所有自动格式化
    vim.opt_local.formatoptions = ""

    -- 2. 启用视觉软换行
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true

    -- 3. 禁用拼写检查
    vim.opt_local.spell = false

    -- 4. 防止在强调标记处断行
    -- 获取当前的breakat字符串，确保是字符串且不为nil
    local breakat_str = vim.opt_local.breakat:get()
    if type(breakat_str) ~= "string" then
      breakat_str = ""
    end
    breakat_str = breakat_str:gsub("%*", "") -- 移除所有星号
    vim.opt_local.breakat = breakat_str

    -- 将星号视为单词的一部分
    vim.opt_local.iskeyword:append("*")

    -- 5. 可选：设置换行显示
    vim.opt_local.breakindent = true
    -- vim.opt_local.showbreak = "↳ "
  end,
})

-- 添加自定义文件类型检测
vim.filetype.add({
  extension = {
    gac = "gac", -- 将 .gac 文件识别为 gac 文件类型
  },
  pattern = {
    -- 如果有特定的文件名模式，也可以在这里设置
    [".*%.gac$"] = "gac",
  },
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "fyc", "gac" },
  callback = function()
    -- 设置注释格式为破折号注释
    vim.bo.commentstring = '" %s "'
  end,
})
