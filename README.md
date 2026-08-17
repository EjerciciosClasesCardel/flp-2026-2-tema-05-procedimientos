# Tema 5 — Condicionales, ligaduras locales y procedimientos

Fundamentos de Interpretación y Compilación de Lenguajes de Programación
Escuela de Ingeniería de Sistemas y Computación, Universidad del Valle
Carlos Andrés Delgado Saavedra

Ejercicio de autoseguimiento del tema 5. No se califica y no hay que
entregarlo: las pruebas le dicen solas si va bien.

Es el intérprete de LET con procedimientos de *Essentials of Programming
Languages*, secciones 3.2 y 3.3. El analizador sintáctico y el ambiente ya
están escritos. Falta el intérprete, y sobre todo la clausura: de ella depende
que el lenguaje tenga alcance estático.

## De qué se trata

El lenguaje es este:

```
<número>                          const-exp  (num)
<identificador>                   var-exp    (var)
(- <exp> <exp>)                   diff-exp   (exp1 exp2)
(zero? <exp>)                     zero?-exp  (exp1)
(if <exp> then <exp> else <exp>)  if-exp     (exp1 exp2 exp3)
(let <id> = <exp> in <exp>)       let-exp    (var exp1 body)
(proc (<id>) <exp>)               proc-exp   (var body)
(<exp> <exp>)                     call-exp   (rator rand)
```

A la izquierda la sintaxis concreta, escrita con listas de Scheme para que
`parse` pueda recorrerla sin analizador léxico. A la derecha la variante de
sintaxis abstracta y sus campos. Un programa se ve así:

```racket
(let f = (proc (x) (- x 11)) in (f (f 77)))   ; => 55
```

Los valores expresados son enteros, booleanos y procedimientos, y los valores
denotados son los mismos. Todo programa se evalúa en el ambiente inicial de la
sección 3.2, `[i=1, v=5, x=10]`.

Ya viene resuelto:

- `src/sintaxis.rkt`, con el `define-datatype` de las ocho variantes y `parse`;
- `src/ambiente.rkt`, con el TAD de ambientes del tema 2 en su representación
  de listas, más `init-env`;
- en `src/interprete.rkt`, las funciones `expval->num` y `expval->bool` y las
  ramas de `value-of` para `const-exp`, `var-exp`, `diff-exp` y `zero?-exp`.
  Léalas: son la plantilla del estilo con que se escriben las otras cuatro.

## Cómo está organizado

```
src/sintaxis.rkt                el AST y parse, resueltos
src/ambiente.rkt                el TAD de ambientes, resuelto
src/interprete.rkt              los cuatro puntos
pruebas/interprete-pruebas.rkt  las pruebas, que no se modifican
```

## Cómo empezar

1. **Haga fork.** Botón *Fork* arriba a la derecha. El fork queda en su cuenta
   y usted trabaja ahí.

2. **Active las Actions.** Al hacer fork, GitHub deja los workflows apagados.
   Entre a la pestaña *Actions* de **su** fork y pulse el botón verde
   *I understand my workflows, go ahead and enable them*. Sin esto puede hacer
   todos los push que quiera y nunca se va a correr nada.

3. **Clone su fork:**

   ```bash
   git clone https://github.com/SU-USUARIO/flp-2026-2-tema-05-procedimientos.git
   cd flp-2026-2-tema-05-procedimientos
   ```

4. **Resuelva** los cuatro puntos en `src/interprete.rkt`.

5. **Haga push.** Cada push dispara las pruebas.

## Cómo se ejecutan las pruebas

```bash
raco test pruebas/
```

O desde DrRacket, abriendo `pruebas/interprete-pruebas.rkt` y pulsando
*Ejecutar*. Si necesita instalar Racket, use la distribución completa de
[racket-lang.org](https://racket-lang.org): la mínima no trae `#lang eopl`.

Para probar un programa suelto, cree un archivo en la raíz del repositorio con
esto y llame a `evaluar` desde la ventana de interacciones:

```racket
#lang eopl
(require "src/sintaxis.rkt" "src/ambiente.rkt" "src/interprete.rkt")
(define evaluar
  (lambda (programa) (value-of (parse programa) (init-env))))
```

## El punto de partida

Al clonar hay 33 pruebas: 5 en verde y 28 en rojo. Las verdes comprueban que
los tres módulos cargan y que las ramas ya resueltas de `value-of` evalúan
bien una resta y un `zero?`, o sea que Racket y `eopl` quedaron bien
instalados.

## Los cuatro puntos

Los cuatro van en `src/interprete.rkt`, donde dice `sin-implementar`.

### 1. La rama `if-exp`

Sección 3.2. La regla del curso, que las pruebas revisan:

1. evaluar la expresión de prueba con `value-of` y guardar el resultado;
2. comprobar con `boolean?` que ese resultado es un booleano;
3. si no lo es, fallar con `eopl:error` y un mensaje que diga qué llegó en su
   lugar;
4. solo entonces evaluar la rama que corresponda.

Nunca le pase el resultado de `value-of` al `if` de Racket sin haber hecho la
comprobación. Racket toma como verdadera cualquier cosa distinta de `#f`, así
que `(if 5 then 1 else 2)` devolvería 1 tranquilamente cuando lo que debe
hacer es fallar. Hay una prueba con ese programa exacto y otra con
`(if (- 3 1) then 1 else 2)`; las dos exigen error, y exigen además que el
error no sea el de `sin-implementar`.

La rama que no se toma no se evalúa. También hay prueba para eso.

### 2. La rama `let-exp`

Sección 3.2. La expresión ligada se evalúa en el ambiente que hay, y el cuerpo
se evalúa en ese ambiente extendido con la nueva ligadura. El orden es lo que
las pruebas miran: en `(let x = (- x 1) in x)` la resta usa la `x` de afuera,
que vale 10, y el resultado es 9.

### 3. El TAD de procedimientos

Sección 3.3. Un procedimiento del lenguaje interpretado no es un procedimiento
de Racket. Es un dato con tres partes: el parámetro, el cuerpo sin evaluar y el
ambiente que había donde se escribió el `proc`. Esa terna es la clausura.

```
closure         : Var × Expresion × Ambiente     -> Procedimiento
apply-procedure : Procedimiento × ValorExpresado -> ValorExpresado
```

Declárelo con `define-datatype`, con el nombre `procedimiento`, el constructor
`closure` y los campos `var`, `body` y `env` en ese orden. Las pruebas llaman
al constructor con esos tres argumentos. `apply-procedure` abre la clausura con
`cases`, extiende el ambiente guardado ligando el parámetro al argumento y
evalúa el cuerpo ahí.

El archivo trae dos definiciones provisionales de `closure` y
`procedimiento?`. Bórrelas al escribir el `define-datatype`, que ya define
esos dos nombres.

### 4. Las ramas `proc-exp` y `call-exp`

Sección 3.3. `proc-exp` no evalúa el cuerpo: construye la clausura con el
ambiente en que se está evaluando. `call-exp` evalúa el operador, evalúa el
argumento y se los pasa a `apply-procedure`.

## Lo que las pruebas revisan y suele olvidarse

- **El árbol se analiza con `cases`.** Nada de `car`, `cdr` ni `cond`
  desarmando la expresión a mano: la variante y sus campos los entrega
  `cases`, y así es como se escribe todo intérprete de aquí en adelante.

- **El `if` con una prueba que no es booleana falla.** Es la regla del punto 1
  y aplica a todos los intérpretes del curso.

- **Manda el ambiente de definición, no el de la llamada.** El caso que lo
  separa es este, de la sección 3.3:

  ```racket
  (let x = 200
    in (let f = (proc (z) (- z x))
         in (let x = 100
              in (let g = (proc (z) (- z x))
                   in (- (f 1) (g 1))))))
  ```

  `f` se escribió donde `x` valía 200 y `g` donde valía 100, y las dos se
  llaman en el mismo sitio. Si la clausura guarda su ambiente, el resultado es
  -100. Si `apply-procedure` usa el ambiente de quien llama, las dos funciones
  devuelven lo mismo y el resultado es 0. Hay otra prueba más corta con la
  misma idea, por si conviene arrancar por ella.
