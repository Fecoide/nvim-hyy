" gacira 语法高亮定义
if exists("b:current_syntax")
  finish
endif

" 大小写敏感
syntax case match

" 命令行
syntax match gacCommandLine "\v^\>.*"
highlight link gacCommandLine Special

" 注释
syntax region gacComment start="\"" end="\"" contains=@Spell
highlight default link gacComment Comment
syntax match gacCommentInline "\v-- +.*" contains=@Spell
highlight default link gacCommentInline Comment
syntax region gacCommentBlock start="----" end="----" contains=@Spell
highlight default link gacCommentBlock Comment

" 描述
syntax match gacDesc "\v'[^']*'"
highlight link gacDesc String



" 取地址
syntax match gacAddress "\v\@[0-9]*"
highlight link gacAddress @markup.raw

" 运算符
syntax match gacOperator "\v((\-\>)|(\>\>)|(\@\>)|(\<\-)|(::))"
highlight link gacOperator Keyword
" syntax keyword gacKeywordOperator define assign evolve when apply
" syntax keyword gacKeywordOperator def is to if map
syntax keyword gacKeywordOperator shapes holds shifts flows melts
highlight link gacKeywordOperator Keyword

" ::struct 结构高亮
syntax region gacStructContent start="\v#?\[" end="\]"
      \ contains=gacStructAO, gacStructTail, gacStructDefault, gacStructConector, gacComment, gacDesc, gacAddress, gacKeywords, gacStructNumber, gacPutSmall
      \ keepend
syntax match gacStructConector "\v[|&!\[\]{}\.,\-=\?]" contained
highlight link gacStructConector @punctuation.delimiter
syntax match gacStructAO "\v(\+a|\+o)" contained
highlight link gacStructAO Default
syntax match gacStructTail "\v(\|\>(os|ar|ser))|(\<\|)" contained
highlight link gacStructTail @type.builtin
syntax match gacStructDefault "\v[a-zA-Zâáàäêéèëîíìïôóòöûúùüæœθðʃʒɣŋɹ_]" contained
highlight link gacStructDefault String
syntax match gacStructNumber "\v[0-9]" contained
highlight link gacStructNumber @markup.raw
syntax match gacKeywords "\v#\[<(\w+)>(\.gac|\.fyc)\]" contained
highlight link gacKeywords @constant.builtin
syntax match gacPutSmall "\v#\(\w+\)"
highlight link gacPutSmall @function

" 调用
syntax match gacPut "\v#\([a-zA-Z0-9_\-]+\)"
highlight link gacPut @function.builtin 
syntax match gacPutBig "\v#\(\w+\)"
highlight link gacPutBig @variable.builtin



" 定义折叠区域
syntax region gacFoldStruct
      \ start="\[" end="\]"
      \ transparent fold
      \ contains=gacFoldStruct, gacFoldBlock, gacStructAO, gacStructTail, gacStructDefault, gacComment, gacStructConector, gacCommentInline, gacCommentBlock, gacDesc, gacAddress, gacKeywords, gacStructNumber, gacPutSmall
      \ keepend extend

syntax region gacFoldBlock
      \ start="{" end="}"
      \ transparent fold
      \ contains=gacFoldBlock, gacFoldStruct, gacPut, gacComment, gacKeywords, gacCommentInline, gacCommentBlock, gacDesc, gacAddress, gacOperator, gacKeywordOperator, gacStructNumber, gacStructConector, gacPutSmall, gacPausePunc
      \ keepend extend


syntax match gacEndPunc ";"
highlight link gacEndPunc @punctuation.delimiter
syntax match gacPausePunc "\v[,*]"
highlight link gacPausePunc @punctuation.delimiter

" syntax region gacxFunctionFold 
""      \ start="fn\s\+\w\+\s*(" end="}" 
""      \ transparent fold 
""      \ keepend extend

" 注释块折叠
" syntax region gacxCommentFold 
""      \ start="/\*" end="\*/" 
""      \ transparent fold 
""      \ keepend extend


let b:current_syntax = "gac"


