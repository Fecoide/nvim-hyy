" 设置基于语法的折叠
setlocal foldmethod=syntax
setlocal foldlevelstart=99

" 自定义折叠文本
function! QhiraFoldText()
    let indent = indent(v:foldstart)
    let indent_str = repeat(' ', indent)
    " let start = substitute(getline(v:foldstart), '[{\[#]', '', 'g')
    let lines_count = v:foldend - v:foldstart + 1
    return indent_str . '"' . lines_count . ' lines here" ' . v:folddashes
endfunction

setlocal foldtext=QhiraFoldText()

    " let line = getline(v:foldstart)
    " let sub = substitute(line, '{', '', 'g')
    " return v:folddashes . sub . ' [ ...' . lines_count . ' lines]'

" and [ 9 lines]

" 基于表达式的折叠
" setlocal foldmethod=expr
" setlocal foldexpr=QhiraFoldLevel(v:lnum)

" 折叠级别计算
" function! QhiraFoldLevel(lnum)
   " let line = getline(a:lnum)
   " if line =~ '^=\s'     | return '>1'
   " elseif line =~ '^==\s' | return '>2'
   " endif
   " return '='
" endfunction



" ======

" 保持默认折叠文本（不显示图标）
" function! QhiraFoldText()
"    let line = getline(v:foldstart)
"    let lines_count = v:foldend - v:foldstart
"    return line . ' [' . lines_count . ' lines]'
" endfunction
" setlocal foldtext=QhiraFoldText()

" 仅在 Normal 模式隐藏 = 并显示图标
" function! SetQhiraConceal()
"     setlocal conceallevel=2
"     setlocal concealcursor=n  " 仅 Normal 模式生效
"     " setlocal concealcursor+=i  " 可选：在插入模式也隐藏（去掉这行则只在 Normal 模式隐藏）
" endfunction
"
" call SetQhiraConceal()
