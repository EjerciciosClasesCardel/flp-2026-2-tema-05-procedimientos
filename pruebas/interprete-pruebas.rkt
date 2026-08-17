#lang racket

;; Pruebas del tema 5. No modifique este archivo.
;;
;; Cada punto tiene su propia batería. El primer grupo, "Entorno", queda en
;; verde apenas clone: comprueba que los tres módulos cargan y que las ramas
;; ya resueltas de value-of evalúan lo que deben.
;;
;; Se corren con `raco test pruebas/` desde la raíz del repositorio, o desde
;; DrRacket abriendo este archivo y pulsando Ejecutar.

(require rackunit
         rackunit/text-ui
         "../src/ambiente.rkt"
         "../src/sintaxis.rkt"
         "../src/interprete.rkt")

;; Una llamada sin implementar falla con un mensaje legible en vez de tumbar
;; la corrida entera.
(define-syntax-rule (verificar nombre esperado expresion)
  (test-case nombre
    (check-equal? (with-handlers ([exn:fail? (lambda (e) (list 'sin-implementar))])
                    expresion)
                  esperado)))

;; Para los casos que deben fallar no basta con que salte un error: el cuerpo
;; sin implementar también lanza uno. Se exige que el error sea otro.
(define-syntax-rule (verificar-error nombre expresion)
  (test-case nombre
    (define resultado
      (with-handlers ([exn:fail? (lambda (e) (cons 'error (exn-message e)))])
        (list 'sin-error expresion)))
    (cond
      [(not (pair? resultado)) (fail "resultado inesperado")]
      [(eq? (car resultado) 'sin-error)
       (fail (format "se esperaba un error y devolvió ~s" (cadr resultado)))]
      [(regexp-match? #rx"sin-implementar" (cdr resultado))
       (fail "la operación todavía está sin implementar")]
      [else (check-true #t)])))

;; Analiza y evalúa un programa concreto en el ambiente inicial [i=1, v=5,
;; x=10]. Es lo mismo que escribir (value-of (parse programa) (init-env)).
(define (evaluar programa)
  (value-of (parse programa) (init-env)))

;; ---------------------------------------------------------------------------

(define suite-entorno
  (test-suite
   "Entorno"

   (test-case "los módulos cargan y parse construye un árbol"
     (check-true (expresion? (parse '(- 5 3)))))

   (verificar "resta"
              2 (evaluar '(- 5 3)))

   (verificar "resta anidada, con variables del ambiente inicial"
              -4 (evaluar '(- v (- x i))))

   (verificar "zero? sobre una resta que da cero"
              #t (evaluar '(zero? (- v 5))))

   (verificar "zero? cuando la resta no da cero"
              #f (evaluar '(zero? (- v 4))))))

(define suite-punto-1
  (test-suite
   "Punto 1 — if-exp"

   (verificar "la prueba en verdadero toma la rama then"
              1 (evaluar '(if (zero? 0) then 1 else 2)))

   (verificar "la prueba en falso toma la rama else"
              2 (evaluar '(if (zero? 1) then 1 else 2)))

   (verificar "la prueba se evalúa, no se mira el árbol"
              33 (evaluar '(if (zero? (- i 1)) then 33 else 44)))

   (verificar "las ramas también se evalúan"
              4 (evaluar '(if (zero? (- x 10)) then (- v 1) else (- v 2))))

   (verificar "la rama que no se toma no se evalúa"
              7 (evaluar '(if (zero? 0) then 7 else (- 1 (zero? 0)))))

   (verificar-error "un número en la prueba no vale como verdadero"
                    (evaluar '(if 5 then 1 else 2)))

   (verificar-error "una prueba que da un número por una resta también falla"
                    (evaluar '(if (- 3 1) then 1 else 2)))))

(define suite-punto-2
  (test-suite
   "Punto 2 — let-exp"

   (verificar "el cuerpo ve la variable ligada"
              5 (evaluar '(let y = 5 in y)))

   (verificar "la ligadura tapa la del ambiente inicial"
              3 (evaluar '(let x = 3 in x)))

   (verificar "el cuerpo también ve lo que estaba ligado afuera"
              4 (evaluar '(let y = 5 in (- y i))))

   (verificar "la expresión ligada se evalúa en el ambiente de afuera"
              9 (evaluar '(let x = (- x 1) in x)))

   (verificar "lets anidados"
              -5 (evaluar '(let x = 7 in (let y = 2 in (let x = (- x y) in (- (- x 8) y))))))

   (verificar "el valor ligado puede ser un booleano"
              #t (evaluar '(let b = (zero? 0) in b)))

   (verificar "la extensión solo vale dentro del let"
              -9 (evaluar '(- (let x = 1 in x) x)))))

(define suite-punto-3
  (test-suite
   "Punto 3 — el TAD de procedimientos"

   (verificar "el constructor produce un procedimiento"
              #t (procedimiento? (closure 'y (parse 'y) (init-env))))

   (verificar "apply-procedure liga el parámetro al argumento"
              4 (apply-procedure (closure 'y (parse '(- y 1)) (init-env)) 5))

   (verificar "el cuerpo se evalúa en el ambiente guardado en la clausura"
              -99 (apply-procedure (closure 'z
                                            (parse '(- z w))
                                            (extend-env 'w 100 (empty-env)))
                                   1))

   (verificar "el parámetro tapa la ligadura del ambiente guardado"
              7 (apply-procedure (closure 'w
                                          (parse 'w)
                                          (extend-env 'w 100 (empty-env)))
                                 7))

   (verificar "el argumento puede ser un booleano"
              #t (apply-procedure (closure 'y (parse 'y) (init-env)) #t))))

(define suite-punto-4
  (test-suite
   "Punto 4 — proc-exp y call-exp"

   (verificar "evaluar un proc da un procedimiento"
              #t (procedimiento? (evaluar '(proc (y) y))))

   (verificar "aplicar un proc escrito en el sitio"
              44 (evaluar '((proc (y) (- y 11)) 55)))

   (verificar "el argumento se evalúa antes de la llamada"
              5 (evaluar '((proc (y) (- y 1)) (- 10 4))))

   (verificar "un proc ligado con let, llamado dos veces"
              55 (evaluar '(let f = (proc (y) (- y 11)) in (f (f 77)))))

   (verificar "un procedimiento que devuelve otro procedimiento"
              7 (evaluar '(let f = (proc (a) (proc (b) (- a b))) in ((f 10) 3))))

   (verificar "el cuerpo del proc puede tener un if"
              100 (evaluar '(let p = (proc (y) (if (zero? y) then 100 else 200)) in (p 0))))

   (verificar "alcance estático: gana el ambiente donde se escribió el proc"
              1 (evaluar '(let a = 1 in (let f = (proc (z) a) in (let a = 2 in (f 0))))))

   (verificar "alcance estático, el ejemplo de la sección 3.3"
              -100 (evaluar '(let x = 200
                               in (let f = (proc (z) (- z x))
                                    in (let x = 100
                                         in (let g = (proc (z) (- z x))
                                              in (- (f 1) (g 1))))))))

   (verificar-error "llamar a algo que no es un procedimiento"
                    (evaluar '(5 6)))))

(module+ test
  (run-tests suite-entorno)
  (run-tests suite-punto-1)
  (run-tests suite-punto-2)
  (run-tests suite-punto-3)
  (run-tests suite-punto-4))
