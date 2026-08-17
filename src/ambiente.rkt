#lang eopl

;; Tema 5 — Ambientes
;; Fundamentos de Interpretación y Compilación de Lenguajes de Programación
;; Universidad del Valle, sede Tuluá
;;
;; Este archivo viene resuelto. Es el TAD del tema 2, con la representación de
;; listas. No hay nada que escribir aquí.

(provide empty-env extend-env apply-env ambiente? init-env)

;; ---------------------------------------------------------------------------
;; La interfaz del TAD (EOPL, sección 2.2)
;;
;;   empty-env  : ()                        -> Ambiente
;;   extend-env : Var × ValorDenotado × Ambiente -> Ambiente
;;   apply-env  : Ambiente × Var            -> ValorDenotado
;;
;; El ambiente se representa como una lista de pares. Cada par es una lista de
;; dos elementos, la variable y el valor ligado a ella:
;;
;;   (extend-env 'y 2 (extend-env 'x 1 (empty-env)))  =>  ((y 2) (x 1))
;;
;; La ligadura más reciente queda adelante, así que `apply-env` encuentra
;; primero la que tapa a las otras.

;; empty-env : () -> Ambiente
(define empty-env
  (lambda ()
    '()))

;; extend-env : Var × ValorDenotado × Ambiente -> Ambiente
;; Construye un ambiente nuevo. El que recibe no se modifica.
(define extend-env
  (lambda (var val env)
    (cons (list var val) env)))

;; apply-env : Ambiente × Var -> ValorDenotado
(define apply-env
  (lambda (env var)
    (cond
      ((null? env)
       (eopl:error 'apply-env "no hay ligadura para ~s" var))
      ((eqv? (car (car env)) var)
       (cadr (car env)))
      (else
       (apply-env (cdr env) var)))))

;; ambiente? : SchemeVal -> Bool
;; Reconoce la representación de arriba. Sirve como predicado del campo que
;; guarda el ambiente de definición cuando se declara el TAD de procedimientos.
(define ambiente?
  (lambda (dato)
    (list? dato)))

;; ---------------------------------------------------------------------------
;; init-env : () -> Ambiente
;; El ambiente inicial de EOPL, sección 3.2: [i=1, v=5, x=10]. Todo programa
;; del lenguaje se evalúa en él, así que estas tres variables están ligadas
;; desde el principio.
(define init-env
  (lambda ()
    (extend-env 'i 1
                (extend-env 'v 5
                            (extend-env 'x 10
                                        (empty-env))))))
