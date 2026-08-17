;; Tema 5 — configuración del verificador de reglas del curso.
;;
;; archivos      los que escribe el estudiante
;; prohibidos    construcciones que este ejercicio no admite
;; exigen-cases  funciones que reciben un dato del TAD y lo analizan con cases
;;
;; src/sintaxis.rkt y src/ambiente.rkt vienen resueltos y no se revisan: lo que
;; se le informa al estudiante es sobre el código que él escribió.
;;
;; apply-procedure abre la clausura, que también es un define-datatype, así que
;; le aplica la misma regla que a value-of.

((archivos "src/interprete.rkt")
 (prohibidos set! set-car! set-cdr! vector-set! hash-set!)
 (exigen-cases value-of apply-procedure))
