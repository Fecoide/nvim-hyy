; 复杂语句的大括号块
(shape_complex 
  "{" @fold.start
  "}" @fold.end) @fold

(hold_complex 
  "{" @fold.start  
  "}" @fold.end) @fold

(shift_complex 
  "{" @fold.start
  "}" @fold.end) @fold

; 整个文件作为顶级折叠
; (fgfh_file) @fold

; 多行语句（如果跨多行）
(statement) @fold