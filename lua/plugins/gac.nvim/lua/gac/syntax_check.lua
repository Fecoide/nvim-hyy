local M = {}
-- 存储匹配错误信息 - 按缓冲区号索引
local buffer_errors = {}

local keyword_operators = {
    -- 符号 -> 关键字的映射
    ["::"] = "shapes",
    ["<-"] = "holds",
    ["->"] = "shifts",
    [">>"] = "triggers",
    ["@>"] = "flows",
    -- 反向映射：关键字 -> 符号
    ["shapes"] = "::",
    ["holds"] = "<-",
    ["shifts"] = "->",
    ["triggers"] = ">>",
    ["flows"] = "@>",
    -- 关键字集合（用于检查）
    keywords = {"shapes", "holds", "shifts", "triggers", "flows"}
}

-- 新的数据类型和语法规则检查
local data_types = {
    ["[_]"] = "MORP", -- 单词类型
    ["'_'"] = "DESC" -- 描述类型
}

-- 括号配对表
local bracket_pairs = {
    ["("] = ")",
    ["["] = "]",
    ["{"] = "}"
}

-- 反向括号配对表
local closing_brackets = {
    [")"] = "(",
    ["]"] = "[",
    ["}"] = "{"
}

-- 括号名称映射（用于错误信息）
local bracket_names = {
    ["("] = "Parenthesis '('",
    [")"] = "Parenthesis ')'",
    ["["] = "Bracket '['",
    ["]"] = "Bracket ']'",
    ["{"] = "Curly Brace '{'",
    ["}"] = "Curly Brace '}'"
}

-- 模板相关数据
local templates = {
    defined = {}, -- {name: {line: number, col: number, type: "local"|"imported"}}
    used = {}, -- {name: {line: number, col: number}[]}
    imports = {}, -- {file: string, templates: string[]}
    headers = {} -- 存储头文件引用
}

-- 检查是否为支持的文件类型
local function is_supported_filetype()
    local filename = vim.api.nvim_buf_get_name(0)
    return filename:match("%.gac$") or filename:match("%.fyc$")
end

-- 获取当前缓冲区的错误数组
local function get_current_errors()
    local bufnr = vim.api.nvim_get_current_buf()
    if not buffer_errors[bufnr] then
        buffer_errors[bufnr] = {}
    end
    return buffer_errors[bufnr]
end

-- 检查 Treesitter ERROR 节点
function M.check_treesitter_errors()
    -- 检查当前缓冲区是否有对应的 treesitter parser
    local bufnr = vim.api.nvim_get_current_buf()
    local lang = vim.treesitter.language.get_lang(vim.bo[bufnr].filetype)

    -- 如果没有对应的 parser 或者 parser 不可用，跳过检查
    if not lang or not pcall(vim.treesitter.get_parser, bufnr, lang) then
        return
    end

    local parser = vim.treesitter.get_parser(bufnr, lang)
    if not parser then
        return
    end

    local tree = parser:parse()[1]
    if not tree then
        return
    end

    local root = tree:root()
    local errors = get_current_errors()

    -- 递归查找所有 ERROR 节点
    local function find_error_nodes(node)
        if node:type() == "ERROR" then
            local start_row, start_col, end_row, end_col = node:range()
            table.insert(errors, {
                line = start_row + 1, -- Treesitter 使用 0 索引，转换为 1 索引
                col = start_col + 1,
                end_line = end_row + 1,
                end_col = end_col + 1,
                message = "[ID: TS] Syntax error",
                type = "error"
            })
        end

        -- 递归检查子节点
        for child in node:iter_children() do
            find_error_nodes(child)
        end
    end

    find_error_nodes(root)
end

-- 移除注释的函数
local function remove_comments(line)
    local result = ""
    local i = 1
    local in_string_comment = false
    local len = #line

    while i <= len do
        local char = line:sub(i, i)
        local next_char = line:sub(i + 1, i + 1)
        local next_four = line:sub(i, i + 3)

        -- 检查多行块注释开始
        if next_four == "----" then
            -- 寻找块注释结束
            local end_pos = line:find("----", i + 4)
            if end_pos then
                -- 同一行内有结束标记
                result = result .. string.rep(" ", end_pos + 3 - i) -- 用空格替换保持位置
                i = end_pos + 4
            else
                -- 跨行块注释，移除到行尾
                result = result .. string.rep(" ", len - i + 1)
                break
            end
            -- 检查行尾注释
        elseif char == "-" and next_char == "-" then
            -- 行尾注释，移除到行尾
            result = result .. string.rep(" ", len - i + 1)
            break
            -- 检查字符串注释
        elseif char == '"' then
            if not in_string_comment then
                -- 开始字符串注释
                in_string_comment = true
                result = result .. " " -- 用空格替换
            else
                -- 结束字符串注释
                in_string_comment = false
                result = result .. " " -- 用空格替换
            end
            i = i + 1
        else
            if in_string_comment then
                result = result .. " " -- 字符串注释内容用空格替换
            else
                result = result .. char
            end
            i = i + 1
        end
    end

    return result
end

-- 处理跨行块注释的函数
local function process_multiline_comments(lines)
    local processed_lines = {}
    local in_block_comment = false

    for line_num, line in ipairs(lines) do
        local processed_line = ""
        local i = 1
        local len = #line

        while i <= len do
            local next_four = line:sub(i, i + 3)

            if not in_block_comment then
                -- 不在块注释中
                if next_four == "----" then
                    -- 找到块注释开始
                    in_block_comment = true
                    -- 检查同一行是否有结束标记
                    local end_pos = line:find("----", i + 4)
                    if end_pos then
                        -- 同一行内结束
                        processed_line = processed_line .. string.rep(" ", end_pos + 3 - i)
                        in_block_comment = false
                        i = end_pos + 4
                    else
                        -- 跨行开始
                        processed_line = processed_line .. string.rep(" ", len - i + 1)
                        break
                    end
                else
                    processed_line = processed_line .. line:sub(i, i)
                    i = i + 1
                end
            else
                -- 在块注释中
                if next_four == "----" then
                    -- 找到块注释结束
                    in_block_comment = false
                    processed_line = processed_line .. "    " -- 替换 ----
                    i = i + 4
                else
                    processed_line = processed_line .. " "
                    i = i + 1
                end
            end
        end

        -- 如果还在块注释中，整行替换为空格
        if in_block_comment and processed_line == "" then
            processed_line = string.rep(" ", len)
        end

        table.insert(processed_lines, processed_line)
    end

    return processed_lines
end

-- 检查括号匹配
function M.check_brackets()
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    local stack = {}
    local line_num = 1
    local errors = get_current_errors()

    for _, line in ipairs(lines) do
        local col = 1
        while col <= #line do
            local char = line:sub(col, col)

            -- 检查开括号
            if bracket_pairs[char] then
                table.insert(stack, {
                    line = line_num,
                    col = col,
                    char = char
                })
                -- 检查闭括号
            elseif closing_brackets[char] then
                if #stack == 0 then
                    -- 多余的闭括号
                    table.insert(errors, {
                        line = line_num,
                        col = col,
                        message = "[ID: 1] Redundant " .. bracket_names[char],
                        type = "error"
                    })
                else
                    local last_open = stack[#stack]
                    local expected_close = bracket_pairs[last_open.char]

                    if char == expected_close then
                        -- 匹配正确，出栈
                        table.remove(stack)
                    else
                        -- 括号类型不匹配
                        table.insert(errors, {
                            line = line_num,
                            col = col,
                            message = string.format(
                                "[ID: 2] Bracket mismatch: Expected '%s', but found '%s' (corresponding to the %s at line %d, column %d)",
                                expected_close, -- %s: 期望的闭括号
                                char, -- %s: 实际的闭括号
                                bracket_names[last_open.char], -- %s: 开括号的名称
                                tonumber(last_open.line), -- %d: 将行号转换为数字
                                tonumber(last_open.col) -- %d: 将列号转换为数字
                            ),
                            type = "error"
                        })
                        -- 移除栈顶元素
                        table.remove(stack)
                    end
                end
            end
            col = col + 1
        end
        line_num = line_num + 1
    end

    -- 处理未闭合的开括号
    for _, pos in ipairs(stack) do
        table.insert(errors, {
            line = pos.line,
            col = pos.col,
            message = "[ID: 3] Unclosed " .. bracket_names[pos.char],
            type = "error"
        })
    end
end

-- 标准化运算符的函数（将关键字转换为符号进行统一处理）
local function normalize_operators(line)
    local normalized = line
    -- 将关键字替换为对应的符号
    for keyword, symbol in pairs(keyword_operators) do
        if type(symbol) == "string" and symbol:match("^[:<>@%-]+$") then
            -- 使用单词边界确保完整匹配
            normalized = normalized:gsub("%f[%a]" .. keyword .. "%f[%A]", symbol)
        end
    end
    return normalized
end

-- 添加新的语法检查函数
local function check_syntax_rules(line, line_num)
    local errors = get_current_errors()
    -- 移除注释后的行
    local clean_line = remove_comments(line)

    -- 检查数据类型重复定义
    -- local fycoide_def = clean_line:match("^%s*#%(([^)]+)%)%s*::%s*{(.-)}")

    -- if fycoide_def then
    --     -- 修改：直接获取大括号内的内容
    --     local content = clean_line:match("{(.-)}")
    --     if content then
    --         local found_types = {}
    --         -- 检查所有数据类型定义
    --         for type_str in content:gmatch("['\"]_['\"]") do
    --             local type_key = type_str:match("['\"]_['\"]")
    --             if found_types[type_key] then
    --                 table.insert(errors, {
    --                     line = line_num,
    --                     col = 1,
    --                     message = "Multiple definitions of the same data type in Fycoide definition",
    --                     type = "error"
    --                 })
    --                 break -- 找到一个重复就足够了
    --             end
    --             found_types[type_key] = true
    --         end
    --         -- 检查另一种形式的数据类型定义
    --         for type_str in content:gmatch("%[_+%]") do
    --             local type_key = type_str
    --             if found_types[type_key] then
    --                 table.insert(errors, {
    --                     line = line_num,
    --                     col = 1,
    --                     message = "Multiple definitions of the same data type in Fycoide definition",
    --                     type = "error"
    --                 })
    --                 break
    --             end
    --             found_types[type_key] = true
    --         end
    --     end
    -- end

    -- 检查演化箭头语法
    local clean_line_normalized = normalize_operators(clean_line)
    local evolution = clean_line_normalized:match("^%s*%*?%[([^%]]+)%]%s*([-%>]+)%s*(.+)$")
    if evolution then
        local arrow = clean_line_normalized:match("%]%s*([-%>]+)%s*%[")
        local target_match = clean_line_normalized:match("%]%s*[-%>]+%s*(.+)$")

        -- 检查箭头语法，允许可选的 * 前缀
        if arrow and arrow ~= "->" and arrow ~= ">>" then
            table.insert(errors, {
                line = line_num,
                col = 1,
                message = "[ID: 4] Invalid evolution arrow. Use '->' (or 'shifts') for direct evolution or '>>' (or 'triggers') for conditional evolution",
                type = "error"
            })
        end

        -- 检查目标格式
        if target_match then
            if not (target_match:match("^%*?%[") or target_match:match("^{")) then
                table.insert(errors, {
                    line = line_num,
                    col = 1,
                    message = "[ID: 5] Evolution target must be Fycoides",
                    type = "error"
                })
            end
        end
    end

    -- 检查条件演化语法
    -- local condition = clean_line_normalized:match("^%s*%[(.-)%]%s*>>%s*(.+)$")
    -- if condition then
    --   local target = clean_line_normalized:match("%]%s*>>%s*(.+)$")
    --   -- 添加空值检查
    --   if target then
    --     if not target:match("^%[") then
    --       table.insert(errors, {
    --         line = line_num,
    --         col = 1,
    --         message = "[ID: 6] Conditional evolution target must be enclosed in []",
    --         type = "error",
    --       })
    --     end
    --   else
    --     -- 如果没有找到目标，添加错误提示
    --     table.insert(errors, {
    --       line = line_num,
    --       col = 1,
    --       message = "[ID: 7] Invalid conditional evolution syntax: missing target after '>>' (or 'triggers')",
    --       type = "error",
    --     })
    --   end
    -- end

    -- 检查嵌套条件的标记语法
    if clean_line:match("@%d+") then
        local parent_mark = clean_line:match("@(%d+)")
        local condition_ref = clean_line:match(".*@" .. parent_mark)
        if not condition_ref then
            table.insert(errors, {
                line = line_num,
                col = 1,
                message = "[ID: 8] Missing parent condition reference for @" .. parent_mark,
                type = "error"
            })
        end
    end

    -- 检查数据类型匹配
    -- local fycoide_assign = clean_line:match("#%(([^)]+)%)%s*<%-(.+)")

    -- if fycoide_assign then
    --     local fycoide_name = fycoide_assign:match("^[^)]+")
    --     local value = fycoide_assign:match("<%-%s*(.+)")

    --     -- 检查是否成功获取到值
    --     if value then
    --         -- 检查类型匹配
    --         if templates.defined[fycoide_name] then
    --             local def_type = templates.defined[fycoide_name].type
    --             local value_type = value:match("^'") and "DESC" or "MORP"

    --             if def_type ~= value_type then
    --                 table.insert(errors, {
    --                     line = line_num,
    --                     col = 1,
    --                     message = string.format("Type mismatch: Cannot assign %s type value to %s type Fycoide",
    --                         value_type, def_type),
    --                     type = "error"
    --                 })
    --             end
    --         end
    --     else
    --         -- 如果没有获取到值，添加语法错误提示
    --         table.insert(errors, {
    --             line = line_num,
    --             col = 1,
    --             message = "Invalid assignment syntax: missing value after '<-'",
    --             type = "error"
    --         })
    --     end
    -- end

    -- 提示 Fycoide
    local fycoide_def = clean_line:match("^%s*#%([%w_]+%)%s*::")
    if fycoide_def then
        local fycoide_name = clean_line:match("#%([%w_]+%)")
        table.insert(errors, {
            line = line_num,
            col = 1,
            message = fycoide_name,
            type = "fycoide"
        })
    end

    -- 提示赋值
    -- local fycoide_assign = clean_line:match("#%(([^)]+)%)%s*<%-(.+)")
    -- if fycoide_assign then
    --     local fycoide_name = clean_line:match("#%((%w+)%)")
    --     table.insert(errors, {
    --         line = line_num,
    --         col = 1,
    --         message = "#(" .. fycoide_name .. ")",
    --         type = "fycoide"
    --     })
    -- end

    -- 提示 Entry
    local fycoide_entry = clean_line:match("^%s*%*?%[.*%]%s*::")
    if fycoide_entry then
        local fycoide_name = clean_line:match("*?%[.*%]")
        table.insert(errors, {
            line = line_num,
            col = 1,
            message = fycoide_name,
            type = "fycoide"
        })
    end

    -- 检查引入头文件格式
    local fycoide_header_import = clean_line:match("^#%[.*%]$")
    if fycoide_header_import then
        table.insert(errors, {
            line = line_num,
            col = 1,
            message = "[ID: 0] ';' is expected",
            type = "error"
        })
    end
end

-- 获取此lua文件的目录路径
local function get_script_dir()
    local info = debug.getinfo(1, "S")
    local script_path = info.source:sub(2) -- 移除开头的@符号
    return script_path:match("(.*/)")
end

-- 读取头文件内容并解析模板定义
local function parse_header_file(header_file)
    -- 修改为lua代码同级下的fycoide-lib目录
    local script_dir = get_script_dir() or ""
    local header_path = script_dir .. "fycoide-lib/" .. header_file

    -- 检查文件是否存在
    if vim.fn.filereadable(header_path) == 0 then
        return {}
    end

    local header_templates = {}
    local lines = {}

    -- 读取文件内容
    local file = io.open(header_path, "r")
    if file then
        for line in file:lines() do
            table.insert(lines, line)
        end
        file:close()
    else
        return {}
    end

    -- 处理注释
    lines = process_multiline_comments(lines)

    -- 解析头文件中的模板定义
    for line_num, line in ipairs(lines) do
        -- 移除行内注释
        line = remove_comments(line)

        -- 检查本地模板定义：#(xxx) :: ... ;
        local template_name = line:match("^%s*#%(([^)]+)%)%s*::")
        if template_name and template_name ~= "_" then -- 排除 #(_)
            header_templates[template_name] = {
                line = line_num,
                col = 1,
                type = "header",
                file = header_file
            }
        end
    end

    return header_templates
end

-- 检查模板定义和使用
function M.check_templates()
    -- 重置模板数据
    templates.defined = {}
    templates.used = {}
    templates.imports = {}
    templates.headers = {}

    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    local errors = get_current_errors()

    -- 处理多行块注释
    lines = process_multiline_comments(lines)

    local line_num = 1

    for _, original_line in ipairs(lines) do
        -- 移除行内注释
        local line = remove_comments(original_line)

        -- 检查头文件引用：#[stddef.fyc];
        local header_file = line:match("^%s*#%[([^%]]+)%]%s*;?")
        if header_file then
            -- 检查文件扩展名
            if not (header_file:match("%.gac$") or header_file:match("%.fyc$")) then
                table.insert(errors, {
                    line = line_num,
                    col = 1,
                    message = string.format("[ID: 9] The header '%s' must be *.gac or *.fyc", header_file),
                    type = "error"
                })
            else
                -- 解析头文件中的模板定义
                local header_templates = parse_header_file(header_file)
                for template_name, template_info in pairs(header_templates) do
                    if templates.defined[template_name] then
                        table.insert(errors, {
                            line = line_num,
                            col = 1,
                            message = string.format(
                                "[ID: 1] Fycoide '%s' is defined multiple times (first defined at line %d in %s)",
                                template_name, templates.defined[template_name].line,
                                templates.defined[template_name].file or "this file"),
                            type = "warning"
                        })
                    else
                        templates.defined[template_name] = template_info
                    end
                end

                if not templates.headers[header_file] then
                    templates.headers[header_file] = {}
                end
                for template_name, _ in pairs(header_templates) do
                    table.insert(templates.headers[header_file], template_name)
                end
            end
        end

        -- 检查本地模板定义：#(xxx) :: ... ; 或 #(xxx) shapes ... ;
        local line_normalized = normalize_operators(line)
        local template_name = line_normalized:match("^%s*#%(([^)]+)%)%s*::")
        if template_name and template_name ~= "_" then -- 排除 #(_)
            if templates.defined[template_name] then
                table.insert(errors, {
                    line = line_num,
                    col = 1,
                    message = string.format("[ID: 2] Fycoide '%s' is defined multiple times (first defined at line %d)",
                        template_name, templates.defined[template_name].line),
                    type = "warning"
                })
            else
                templates.defined[template_name] = {
                    line = line_num,
                    col = 1,
                    type = "local"
                }
            end
        end

        -- 检查单个模板引用：#(xxx) << file ;
        local import_template, import_file = line:match("^%s*#%(([^)]+)%)%s*<<%s*([^%s;]+)")
        if import_template and import_file and import_template ~= "_" then -- 排除 #(_)
            -- 检查文件扩展名
            if not (import_file:match("%.gac$") or import_file:match("%.fyc$")) then
                table.insert(errors, {
                    line = line_num,
                    col = 1,
                    message = string.format("[ID: 10] Imported file '%s' must be *.gac or *.fyc", import_file),
                    type = "error"
                })
            else
                if templates.defined[import_template] then
                    table.insert(errors, {
                        line = line_num,
                        col = 1,
                        message = string.format(
                            "[ID: 3] Fycoide '%s' is defined multiple times (first defined at line %d)",
                            import_template, templates.defined[import_template].line),
                        type = "warning"
                    })
                else
                    templates.defined[import_template] = {
                        line = line_num,
                        col = 1,
                        type = "imported"
                    }

                    if not templates.imports[import_file] then
                        templates.imports[import_file] = {}
                    end
                    table.insert(templates.imports[import_file], import_template)
                end
            end
        end

        -- 检查多个模板引用：{ #(xxx), #(xxx), ... } << file ;
        local multi_import_block, multi_import_file = line:match("^%s*{%s*(.-)%s*}%s*<<%s*([^%s;]+)")
        if multi_import_block and multi_import_file then
            -- 检查文件扩展名
            if not (multi_import_file:match("%.gac$") or multi_import_file:match("%.fyc$")) then
                table.insert(errors, {
                    line = line_num,
                    col = 1,
                    message = string.format("[ID: 11] Imported file '%s' must be *.gac or *.fyc", multi_import_file),
                    type = "error"
                })
            else
                -- 解析多个模板名 - 修复逻辑
                local found_templates = {}
                -- 匹配所有 #(template_name) 格式的模板
                for template in multi_import_block:gmatch("#%(([^)]+)%)") do
                    if template ~= "_" then -- 排除 #(_)
                        table.insert(found_templates, template)
                    end
                end

                -- 如果没有找到任何模板，报错
                if #found_templates == 0 then
                    table.insert(errors, {
                        line = line_num,
                        col = 1,
                        message = "[ID: 12] Syntax error in multi-fycoide reference: no valid fycoide name found",
                        type = "error"
                    })
                else
                    -- 处理找到的每个模板
                    for _, template in ipairs(found_templates) do
                        if templates.defined[template] then
                            table.insert(errors, {
                                line = line_num,
                                col = 1,
                                message = string.format(
                                    "[ID: 4] Fycoide '%s' is defined multiple times (first defined at line %d)",
                                    template, templates.defined[template].line),
                                type = "warning"
                            })
                        else
                            templates.defined[template] = {
                                line = line_num,
                                col = 1,
                                type = "imported"
                            }

                            if not templates.imports[multi_import_file] then
                                templates.imports[multi_import_file] = {}
                            end
                            table.insert(templates.imports[multi_import_file], template)
                        end
                    end
                end
            end
        end

        -- 检查模板使用：#(xxx) - 排除 #(_)
        local col = 1
        while col <= #line do
            local start_pos, end_pos, used_template = line:find("#%(([^)]+)%)", col)
            if start_pos and used_template ~= "_" then -- 排除 #(_)
                -- 检查这不是定义或引用语句的一部分
                local before_match = line:sub(1, start_pos - 1)
                local full_line_before = line:sub(1, start_pos - 1):gsub("%s", "")

                -- 更精确的检查：排除定义、引用和头文件引用
                local is_definition = before_match:match("::%s*;$")
                local is_import = before_match:match("<<") or before_match:match("{[^}]*$")
                local is_header = full_line_before:match("^#%[") -- 头文件引用

                if not (is_definition or is_import or is_header) then
                    if not templates.used[used_template] then
                        templates.used[used_template] = {}
                    end
                    table.insert(templates.used[used_template], {
                        line = line_num,
                        col = start_pos
                    })
                end
                col = end_pos + 1
            else
                break
            end
        end

        line_num = line_num + 1
    end

    -- 检查未定义的模板
    for template_name, usage_list in pairs(templates.used) do
        if not templates.defined[template_name] then
            for _, usage in ipairs(usage_list) do
                table.insert(errors, {
                    line = usage.line,
                    col = usage.col,
                    message = string.format("[ID: 13] Fycoide '%s' undefined", template_name),
                    type = "error"
                })
            end
        end
    end

    -- 注释掉未使用模板的警告检查
    -- -- 检查未使用的模板（警告）- 排除头文件中定义的模板
    -- for template_name, definition in pairs(templates.defined) do
    --   if not templates.used[template_name] and definition.type ~= "header" then
    --     table.insert(errors, {
    --       line = definition.line,
    --       col = definition.col,
    --       message = string.format("Fycoide '%s' has been defined but never used", template_name),
    --       type = "warning",
    --     })
    --   end
    -- end
end

-- 完整语法检查
function M.full_check()
    -- 添加文件类型检查
    if not is_supported_filetype() then
        return
    end

    local errors = get_current_errors()
    -- 清空当前缓冲区的错误
    for i = #errors, 1, -1 do
        errors[i] = nil
    end

    -- 首先检查 Treesitter 语法错误
    M.check_treesitter_errors()

    M.check_brackets()
    M.check_templates()

    -- 添加新的语法规则检查
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    for line_num, line in ipairs(lines) do
        check_syntax_rules(line, line_num)
    end

    -- 在 normal 模式下显示错误
    if vim.api.nvim_get_mode().mode == "n" then
        M.display_errors()
    end
end

-- 显示错误
function M.display_errors()
    -- 添加文件类型检查
    if not is_supported_filetype() then
        return
    end

    local errors = get_current_errors()

    -- 先清除之前的虚拟文本和诊断
    vim.api.nvim_buf_clear_namespace(0, M.ns, 0, -1)
    vim.diagnostic.reset(M.ns)

    -- 获取当前缓冲区的所有行
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    local max_line = #lines

    -- 转换错误为诊断格式
    local diagnostics = {}
    for _, err in ipairs(errors) do
        if err.line > 0 and err.line <= max_line then
            -- 根据类型选择高亮组和前缀
            local hl_group, prefix
            local severity = nil -- 默认为nil，不添加到诊断

            if err.type == "warning" then
                hl_group = "WarningMsg"
                prefix = "-- Warning: "
                severity = vim.diagnostic.severity.WARN
            elseif err.type == "error" then
                hl_group = "ErrorMsg"
                prefix = "-- Error: "
                severity = vim.diagnostic.severity.ERROR
            elseif err.type == "info" then
                hl_group = "DiagnosticInfo"
                prefix = "-- Info: "
                severity = vim.diagnostic.severity.INFO
            elseif err.type == "hint" then
                hl_group = "DiagnosticHint"
                prefix = "-- Hint: "
                severity = vim.diagnostic.severity.HINT
            elseif err.type == "todo" then
                hl_group = "Todo"
                prefix = "-- TODO: "
                severity = vim.diagnostic.severity.INFO
            elseif err.type == "fycoide" then
                hl_group = "DiagnosticInfo"
                prefix = "--  Fycoide: "
                -- severity = vim.diagnostic.severity.INFO
            else
                hl_group = "ErrorMsg"
                prefix = "-- Unknown: "
                severity = vim.diagnostic.severity.ERROR
            end

            -- 获取行的长度，用于设置结束列
            local line_length = #lines[err.line] or 0

            -- 添加虚拟文本
            vim.api.nvim_buf_set_extmark(0, M.ns, err.line - 1, 0, {
                virt_text = {{prefix .. err.message, hl_group}},
                virt_text_pos = "eol"
            })

            -- 只有当 severity 不为 nil 时才添加到诊断信息
            if severity ~= nil then
                -- 对于 Treesitter 错误，使用更精确的范围
                local start_col = err.col and (err.col - 1) or 0
                local end_col = err.end_col and (err.end_col - 1) or line_length

                table.insert(diagnostics, {
                    bufnr = 0,
                    lnum = err.line - 1,
                    end_lnum = (err.end_line and (err.end_line - 1)) or (err.line - 1), -- 使用结束行或同一行
                    col = start_col, -- 使用精确的起始列
                    end_col = end_col, -- 使用精确的结束列
                    message = err.message,
                    severity = severity,
                    source = "fycoide"
                })
            end
        end
    end

    -- 设置诊断
    vim.diagnostic.set(M.ns, 0, diagnostics)
end

-- 获取模板统计信息
function M.get_template_stats()
    local stats = {
        defined_count = 0,
        local_count = 0,
        imported_count = 0,
        header_count = 0,
        used_count = 0,
        unused_count = 0,
        undefined_count = 0,
        -- 新增：存储模板名称列表
        local_templates = {},
        imported_templates = {},
        header_templates = {},
        used_templates = {}
    }

    for template_name, def in pairs(templates.defined) do
        stats.defined_count = stats.defined_count + 1
        if def.type == "local" then
            stats.local_count = stats.local_count + 1
            table.insert(stats.local_templates, template_name)
        elseif def.type == "imported" then
            stats.imported_count = stats.imported_count + 1
            table.insert(stats.imported_templates, template_name)
        elseif def.type == "header" then
            stats.header_count = stats.header_count + 1
            table.insert(stats.header_templates, template_name)
        end
    end

    for template_name, _ in pairs(templates.used) do
        table.insert(stats.used_templates, template_name)
        if templates.defined[template_name] then
            stats.used_count = stats.used_count + 1
        else
            stats.undefined_count = stats.undefined_count + 1
        end
    end

    stats.unused_count = stats.defined_count - stats.used_count

    -- 对模板名称列表进行排序
    table.sort(stats.local_templates)
    table.sort(stats.imported_templates)
    table.sort(stats.header_templates)
    table.sort(stats.used_templates)

    return stats
end

-- 手动触发检查的函数
function M.manual_check()
    if not is_supported_filetype() then
        print("Fycoide syntax check only supports .gac and .fyc files")
        return
    end
    M.full_check()
end

-- 获取当前错误数量
function M.get_error_count()
    local errors = get_current_errors()
    local error_count = 0
    local warning_count = 0
    for _, err in ipairs(errors) do
        if err.type == "warning" then
            warning_count = warning_count + 1
        else
            error_count = error_count + 1
        end
    end
    return error_count, warning_count
end

-- 清除所有错误显示
function M.clear_errors()
    if M.ns then
        vim.api.nvim_buf_clear_namespace(0, M.ns, 0, -1)
    end
    local bufnr = vim.api.nvim_get_current_buf()
    if buffer_errors[bufnr] then
        buffer_errors[bufnr] = {}
    end
    templates.defined = {}
    templates.used = {}
    templates.imports = {}
    templates.headers = {}
end

-- 格式化模板名称列表显示
local function format_template_list(templates_list, title)
    if #templates_list == 0 then
        return title .. ": None"
    end
    return title .. " (" .. #templates_list .. "):\n- #(`" .. table.concat(templates_list, "`)\n- #(`") .. "`)"
end

-- 初始化
function M.setup()
    M.ns = vim.api.nvim_create_namespace("fycoide_syntax")

    -- 自动命令组
    local group = vim.api.nvim_create_augroup("FycoideSyntax", {
        clear = true
    })

    -- 保存时检查语法（支持 .gac 和 .fyc 文件）
    vim.api.nvim_create_autocmd("BufWritePost", {
        group = group,
        pattern = {"*.gac", "*.fyc"},
        callback = M.full_check
    })

    -- 进入 normal 模式时显示错误 - 修改这里
    vim.api.nvim_create_autocmd("ModeChanged", {
        group = group,
        pattern = "*:n",
        callback = function()
            -- 只对 .gac 和 .fyc 文件生效，并且只有当前缓冲区有错误时才显示
            if is_supported_filetype() then
                local errors = get_current_errors()
                if #errors > 0 then
                    M.display_errors()
                end
            end
        end
    })

    -- 离开 normal 模式时清除错误显示
    vim.api.nvim_create_autocmd("ModeChanged", {
        group = group,
        pattern = "n:*",
        callback = function()
            if is_supported_filetype() then
                vim.api.nvim_buf_clear_namespace(0, M.ns, 0, -1)
            end
        end
    })

    -- 文件类型检测时触发检查
    vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = {"fycoide", "hyy"},
        callback = M.full_check
    })

    -- 缓冲区进入时检查（如果是支持的文件类型）
    vim.api.nvim_create_autocmd("BufEnter", {
        group = group,
        pattern = {"*.gac", "*.fyc"},
        callback = function()
            -- 延迟执行，确保缓冲区完全加载
            vim.defer_fn(M.full_check, 100)
        end
    })

    -- 添加缓冲区离开时清理错误的事件
    vim.api.nvim_create_autocmd("BufLeave", {
        group = group,
        callback = function()
            if is_supported_filetype() then
                -- 清理当前缓冲区的错误显示
                vim.api.nvim_buf_clear_namespace(0, M.ns, 0, -1)
                vim.diagnostic.reset(M.ns, 0)
            end
        end
    })

    -- 添加缓冲区删除时清理存储的错误
    vim.api.nvim_create_autocmd("BufDelete", {
        group = group,
        callback = function()
            local bufnr = tonumber(vim.fn.expand("<abuf>"))
            if bufnr and buffer_errors[bufnr] then
                buffer_errors[bufnr] = nil
            end
        end
    })

    -- 添加用户命令
    vim.api.nvim_create_user_command("FycoideCheck", M.manual_check, {
        desc = "Manual Fycoide syntax check"
    })

    -- 配置诊断显示
    vim.diagnostic.config({
        virtual_text = false, -- 关闭默认的虚拟文本（因为我们使用自定义的）
        signs = true, -- 启用图标
        underline = true, -- 启用下划线
        update_in_insert = false,
        severity_sort = true
    }, M.ns)

    -- 自定义诊断图标
    local signs = {
        Error = " ", -- 使用你喜欢的图标
        Warn = " ",
        Info = " ",
        Hint = " "
    }

    for type, icon in pairs(signs) do
        local hl = "DiagnosticSign" .. type
        vim.fn.sign_define(hl, {
            text = icon,
            texthl = hl,
            numhl = hl
        })
    end

    vim.api.nvim_create_user_command("FycoideStats", function()
        if not is_supported_filetype() then
            print("Fycoide statistics only available for .gac and .fyc files")
            return
        end

        local stats = M.get_template_stats()
        local error_count, warning_count = M.get_error_count()
        print(string.format([[
**Fycoides' Statistics**

Total Fycoides: %d
Used Fycoides: %d
Undefined Fycoides: %d
%s
%s
%s]], -- error_count,
        -- warning_count,
        stats.defined_count, -- stats.local_count, stats.imported_count, stats.header_count,
        stats.used_count, stats.undefined_count, format_template_list(stats.local_templates, "Local Fycoides"),
            -- format_template_list(stats.imported_templates, "Imported Templates"),
            format_template_list(stats.header_templates, "Header Fycoides"),
            format_template_list(stats.used_templates, "Used Fycoides")))
    end, {
        desc = "Show Fycoide template statistics"
    })
end

return M
