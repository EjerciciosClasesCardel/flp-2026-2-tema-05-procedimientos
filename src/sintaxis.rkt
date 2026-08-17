#lang eopl

;; Tema 5 — Sintaxis abstracta y concreta del lenguaje
;; Fundamentos de Interpretación y Compilación de Lenguajes de Programación
;; Universidad del Valle, sede Tuluá
;;
;; Este archivo viene resuelto. Léalo antes de tocar el intérprete: los nombres
;; de las variantes y de sus campos son los que hay que usar en `cases`.

(provide expresion expresion?
         const-exp var-exp diff-exp zero?-exp
         if-exp let-exp proc-exp call-exp
         parse)

;; ---------------------------------------------------------------------------
;; La gramática (EOPL, secciones 3.2 y 3.3)
;;
;; A la izquierda, la sintaxis concreta que entiende `parse`, escrita con
;; listas de Scheme. A la derecha, la variante de sintaxis abstracta que le
;; corresponde y los campos que trae.
;;
;;   <número>                          const-exp  (num)
;;   <identificador>                   var-exp    (var)
;;   (- <exp> <exp>)                   diff-exp   (exp1 exp2)
;;   (zero? <exp>)                     zero?-exp  (exp1)
;;   (if <exp> then <exp> else <exp>)  if-exp     (exp1 exp2 exp3)
;;   (let <id> = <exp> in <exp>)       let-exp    (var exp1 body)
;;   (proc (<id>) <exp>)               proc-exp   (var body)
;;   (<exp> <exp>)                     call-exp   (rator rand)
;;
;; El libro escribe la resta como -(x, 11) y la llamada como (f 3). Aquí la
;; resta se escribe (- x 11) para que el programa sea una lista de Scheme y
;; `parse` pueda recorrerlo sin analizador léxico. Las palabras then, else, =
;; e in son las del libro y se conservan.
;;
;; Un programa completo se ve así:
;;
;;   (let f = (proc (x) (- x 11)) in (f (f 77)))
;;
;; y `parse` lo convierte en el árbol
;;
;;   (let-exp 'f
;;            (proc-exp 'x (diff-exp (var-exp 'x) (const-exp 11)))
;;            (call-exp (var-exp 'f) (call-exp (var-exp 'f) (const-exp 77))))

(define-datatype expresion expresion?
  (const-exp
   (num number?))
  (var-exp
   (var symbol?))
  (diff-exp
   (exp1 expresion?)
   (exp2 expresion?))
  (zero?-exp
   (exp1 expresion?))
  (if-exp
   (exp1 expresion?)
   (exp2 expresion?)
   (exp3 expresion?))
  (let-exp
   (var symbol?)
   (exp1 expresion?)
   (body expresion?))
  (proc-exp
   (var symbol?)
   (body expresion?))
  (call-exp
   (rator expresion?)
   (rand expresion?)))

;; ---------------------------------------------------------------------------
;; El analizador sintáctico

;; palabra-clave? : SchemeVal -> Bool
;; Las palabras que la gramática se reserva. Ninguna de ellas puede usarse como
;; identificador ni encabezar una llamada.
(define palabra-clave?
  (lambda (dato)
    (and (symbol? dato)
         (memq dato '(- zero? if then else let = in proc))
         #t)))

;; parse : SexpConcreta -> Expresion
;; Traduce la sintaxis concreta a sintaxis abstracta. Falla con eopl:error
;; cuando la expresión no encaja en ninguna regla de la gramática.
(define parse
  (lambda (dato)
    (cond
      ((number? dato)
       (const-exp dato))
      ((symbol? dato)
       (if (palabra-clave? dato)
           (eopl:error 'parse "~s es una palabra reservada" dato)
           (var-exp dato)))
      ((and (list? dato) (not (null? dato)))
       (parse-lista dato))
      (else
       (eopl:error 'parse "no se reconoce la expresión ~s" dato)))))

;; parse-lista : ListaNoVacia -> Expresion
(define parse-lista
  (lambda (dato)
    (let ((cabeza (car dato))
          (tamano (length dato)))
      (cond
        ((and (eqv? cabeza '-) (= tamano 3))
         (diff-exp (parse (list-ref dato 1))
                   (parse (list-ref dato 2))))
        ((and (eqv? cabeza 'zero?) (= tamano 2))
         (zero?-exp (parse (list-ref dato 1))))
        ((and (eqv? cabeza 'if) (= tamano 6)
              (eqv? (list-ref dato 2) 'then)
              (eqv? (list-ref dato 4) 'else))
         (if-exp (parse (list-ref dato 1))
                 (parse (list-ref dato 3))
                 (parse (list-ref dato 5))))
        ((and (eqv? cabeza 'let) (= tamano 6)
              (symbol? (list-ref dato 1))
              (eqv? (list-ref dato 2) '=)
              (eqv? (list-ref dato 4) 'in))
         (let-exp (list-ref dato 1)
                  (parse (list-ref dato 3))
                  (parse (list-ref dato 5))))
        ((and (eqv? cabeza 'proc) (= tamano 3)
              (list? (list-ref dato 1))
              (= (length (list-ref dato 1)) 1)
              (symbol? (car (list-ref dato 1))))
         (proc-exp (car (list-ref dato 1))
                   (parse (list-ref dato 2))))
        ((and (= tamano 2) (not (palabra-clave? cabeza)))
         (call-exp (parse (list-ref dato 0))
                   (parse (list-ref dato 1))))
        (else
         (eopl:error 'parse "no se reconoce la expresión ~s" dato))))))
