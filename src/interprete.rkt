#lang eopl

;; Tema 5 — Intérprete de LET con procedimientos
;; Fundamentos de Interpretación y Compilación de Lenguajes de Programación
;; Universidad del Valle, sede Tuluá
;;
;; Aquí están los cuatro puntos. No modifique la carpeta pruebas/.

(require "ambiente.rkt"
         "sintaxis.rkt")

(provide value-of
         expval->num expval->bool
         closure procedimiento? apply-procedure)

;; ---------------------------------------------------------------------------
;; Valores expresados y valores denotados (EOPL, sección 3.3)
;;
;; En este lenguaje los dos conjuntos coinciden:
;;
;;   ValorExpresado = Int + Bool + Procedimiento
;;   ValorDenotado  = ValorExpresado
;;
;; Un valor expresado se guarda tal cual: los enteros son enteros de Racket,
;; los booleanos son #t y #f, y los procedimientos son valores del TAD del
;; punto 3. Las dos funciones de abajo son las que sacan un número o un
;; booleano de un valor expresado y fallan cuando el valor no es del tipo que
;; se esperaba. Ya están resueltas y se usan más abajo.

;; expval->num : ValorExpresado -> Int
(define expval->num
  (lambda (val)
    (if (number? val)
        val
        (eopl:error 'expval->num "se esperaba un número y llegó ~s" val))))

;; expval->bool : ValorExpresado -> Bool
(define expval->bool
  (lambda (val)
    (if (boolean? val)
        val
        (eopl:error 'expval->bool "se esperaba un booleano y llegó ~s" val))))

;; ---------------------------------------------------------------------------
;; El intérprete
;;
;; value-of : Expresion × Ambiente -> ValorExpresado
;;
;; El análisis del árbol se hace con `cases` sobre el TAD `expresion`. Nada de
;; car, cdr ni cond desarmando el árbol a mano: la variante y sus campos los
;; entrega `cases`, y esa es la única forma admitida en el curso.
;;
;; Las cuatro primeras ramas vienen resueltas y sirven de plantilla del estilo.
;; Las otras cuatro dicen "sin-implementar" y son su trabajo.

(define value-of
  (lambda (exp env)
    (cases expresion exp

      ;; Resuelta. El número que trae el árbol ya es el valor expresado.
      (const-exp (num) num)

      ;; Resuelta. La variable se busca en el ambiente.
      (var-exp (var) (apply-env env var))

      ;; Resuelta. Se evalúan las dos subexpresiones, se exige que las dos
      ;; hayan dado números y se resta.
      (diff-exp (exp1 exp2)
                (let ((val1 (value-of exp1 env))
                      (val2 (value-of exp2 env)))
                  (- (expval->num val1) (expval->num val2))))

      ;; Resuelta. Devuelve un booleano, que es un valor expresado como
      ;; cualquier otro.
      (zero?-exp (exp1)
                 (zero? (expval->num (value-of exp1 env))))

      ;; -----------------------------------------------------------------
      ;; Punto 1: if-exp (EOPL, sección 3.2)
      ;;
      ;; La regla del curso, que las pruebas revisan:
      ;;
      ;;   1. evaluar exp1 con value-of y guardar el resultado;
      ;;   2. comprobar con boolean? que ese resultado es un booleano;
      ;;   3. si no lo es, fallar con eopl:error y un mensaje que diga qué
      ;;      llegó en su lugar;
      ;;   4. solo entonces evaluar exp2 o exp3, la que corresponda.
      ;;
      ;; Nunca le pase el resultado de value-of al `if` de Racket sin haber
      ;; hecho la comprobación: Racket toma cualquier cosa distinta de #f como
      ;; verdadera, y (if 5 then 1 else 2) daría 1 en vez de fallar.
      ;;
      ;; La rama que no se toma no se evalúa.
      (if-exp (exp1 exp2 exp3)
              (eopl:error 'value-of "sin-implementar"))

      ;; -----------------------------------------------------------------
      ;; Punto 2: let-exp (EOPL, sección 3.2)
      ;;
      ;; Se evalúa exp1 en el ambiente que hay, y el cuerpo se evalúa en ese
      ;; mismo ambiente extendido con la ligadura de var al valor obtenido.
      ;; El orden importa: exp1 no ve la variable que el let está ligando.
      (let-exp (var exp1 body)
               (eopl:error 'value-of "sin-implementar"))

      ;; -----------------------------------------------------------------
      ;; Punto 4: proc-exp y call-exp (EOPL, sección 3.3)
      ;;
      ;; proc-exp no evalúa el cuerpo: construye una clausura con el
      ;; parámetro, el cuerpo tal como está y el ambiente en el que se está
      ;; evaluando el proc. Ese tercer campo es lo que hace la diferencia.
      (proc-exp (var body)
                (eopl:error 'value-of "sin-implementar"))

      ;; call-exp evalúa el operador, evalúa el argumento y entrega los dos a
      ;; apply-procedure, que está definido más abajo.
      (call-exp (rator rand)
                (eopl:error 'value-of "sin-implementar")))))

;; ---------------------------------------------------------------------------
;; Punto 3: el TAD de procedimientos (EOPL, sección 3.3)
;;
;; Un procedimiento del lenguaje interpretado no es un procedimiento de Racket.
;; Es un dato con tres partes: el parámetro, el cuerpo sin evaluar y el
;; ambiente que había donde se escribió el proc. Esa terna es la clausura.
;;
;;   closure         : Var × Expresion × Ambiente     -> Procedimiento
;;   apply-procedure : Procedimiento × ValorExpresado -> ValorExpresado
;;
;; Declare el TAD con define-datatype, con este nombre, este constructor y
;; estos campos:
;;
;;   (define-datatype procedimiento procedimiento?
;;     (closure (var ...) (body ...) (env ...)))
;;
;; Los predicados de los tres campos son symbol?, expresion? y ambiente?, que
;; vienen de los otros dos archivos de src/.
;;
;; Al escribir el define-datatype borre las dos definiciones provisionales de
;; abajo: define-datatype ya define `closure` y `procedimiento?`, y el módulo
;; no compila con dos definiciones del mismo nombre.

(define closure
  (lambda (var body env)
    (eopl:error 'closure "sin-implementar")))

(define procedimiento?
  (lambda (dato)
    (eopl:error 'procedimiento? "sin-implementar")))

;; apply-procedure : Procedimiento × ValorExpresado -> ValorExpresado
;; Abre la clausura con `cases`, extiende el ambiente que ella guarda ligando
;; el parámetro al argumento recibido, y evalúa el cuerpo en ese ambiente. El
;; ambiente de quien llama no interviene: de ahí salió ya el valor del
;; argumento y nada más.
(define apply-procedure
  (lambda (proc val)
    (eopl:error 'apply-procedure "sin-implementar")))
