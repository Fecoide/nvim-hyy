
(include
  file: (include_file) @name
    (#set! "kind" "File")) @symbol

; ===================

(shape_block
  left: (leftside
    fycoide: (fycoide
      name: (string)))
      fycoide: (fycoide
        (#set! "kind" "Struct")) @name @symbol) 

; (shape_block
;   left: (leftside
;     fycoide: (fycoide
;       name: (string) @name))
;         (#set! "kind" "Class")) @symbol @root

; (shape_pure
;   left: (leftside
;     fycoide: (fycoide))) 

(shape_pure
  left: (leftside
    fycoide: (fycoide) @name )
        (#set! "kind" "Class")) @symbol

; -------------------

(shape_pure
  left: (leftside) @name
    (#set! "kind" "Class")) @symbol

(shape_block
  left: (leftside) @name
    (#set! "kind" "Class")) @symbol

; ===================

(hold_complex
  left: (leftside) @name
      (#set! "kind" "Constructor")) @symbol

(hold_pure
  left: (leftside) @name
      (#set! "kind" "Constructor")) @symbol

; ===================

(shift_block
  left: (leftside) @name 
      (#set! "kind" "Event")) @symbol

(shift_pure
  left: (leftside) @name 
    (#set! "kind" "Event")) @symbol

; ===================

(flow_block
  left: (leftside) @name 
      (#set! "kind" "Enum")) @symbol

(flow_pure
  left: (leftside) @name 
      (#set! "kind" "Enum")) @symbol

; ===================

(melt_block
  left: (leftside) @name 
      (#set! "kind" "Function")) @symbol

(melt_pure
  left: (leftside) @name 
      (#set! "kind" "Function")) @symbol