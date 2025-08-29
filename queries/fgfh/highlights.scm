; 关键字高亮
"::" @keyword.control
"<-" @keyword.control  
"->" @keyword.control
">>" @keyword.control
"@>" @keyword.control
; "=" @operator
; "<|" @operator
; "|>" @operator
; "+" @operator
; "-" @operator

(fycoide)       @function
(gac_stem)      @punctuation.bracket
(gac_stem_body) @variable
(post_syn)      @type
(post_mini)     @parameter
(type_desc)     @string
(include)       @punctuation.bracket
(include_file)  @string.special
(type_word)     @punctuation.bracket
(quote_comment) @comment
(dash_comment)  @comment
(pointer)       @number
(operator)      @operator


; 分隔符
";" @punctuation.delimiter
"," @punctuation.delimiter
; "\*" @punctuation.delimiter

"{" @punctuation.bracket
"}" @punctuation.bracket
; "[" @punctuation.bracket
; "]" @punctuation.bracket

; "(" @punctuation.bracket
; ")" @punctuation.bracket
; "'" @punctuation.bracket

; ; Include 语法
; (include) @keyword.import
; "#[" @punctuation.special
; (include_file) @string.special
;
; ; 标识符和字符串
; (fycoide 
;   "#(" @punctuation.special
;   ")" @punctuation.special)
; (fycoide (string) @variable)
;
; ; 数据类型
; (type_desc 
;   "'" @punctuation.bracket
;   (string) @type)
;
; (type_word
;   "[" @punctuation.bracket
;   "]" @punctuation.bracket)
;
; ; GAC 字符串组件
; (gac_stem_body) @type
; (pre_mega (name) @keyword.modifier)
; (pre_mini (name) @keyword.modifier) 
; (post_mega (name) @keyword.modifier)
; (post_mini (name) @keyword.modifier)
; (post_syn (name) @keyword.modifier)
;
; ; 语句类型
; (shape) @keyword.function
; (hold) @keyword.storage  
; (shift) @keyword.control
;
; ; 通用字符串
; (string) @string
;
; ; 注释（如果你之后添加注释支持）
; ; (comment) @comment
