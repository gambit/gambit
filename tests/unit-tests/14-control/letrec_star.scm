(include "#.scm")

(declare (standard-bindings))

(define g 0)
(define trace '())

(define (add-trace! x)
  (set! trace (cons x trace))
  x)

;;-----------------------------------------------------------------------------

;; an init must observe the side-effects of the inits that precede it

(define (set-parameter x)
  (define d (set! x (+ x 1)))
  (define e (set! x (+ x 1)))
  (define y x)
  y)

(test-equal 3 (set-parameter 1))

(test-equal
 3
 (let ((x 1))
   (letrec* ((d (set! x (+ x 1)))
             (e (set! x (+ x 1)))
             (y x))
     y)))

(define (set-by-closure x)
  (define (inc!) (set! x (+ x 1)))
  (define d (inc!))
  (define e (inc!))
  (define y x)
  y)

(test-equal 3 (set-by-closure 1))

(define (set-internal-variable)
  (define x 1)
  (define (inc!) (set! x (+ x 1)))
  (define d (inc!))
  (define e (inc!))
  (define y x)
  y)

(test-equal 3 (set-internal-variable))

(define (set-after-body)
  (let ((x 1) (inc! #f))
    (define (f)
      (define d (inc!))
      (define e (inc!))
      (define y x)
      y)
    (set! inc! (lambda () (set! x (+ x 1))))
    (f)))

(test-equal 3 (set-after-body))

(define (set-global)
  (define d (set! g 1))
  (define e (set! g 2))
  (define y g)
  y)

(test-equal 2 (set-global))

(define (set-then-test x)
  (define d (set! x (not x)))
  (define e (set! x (not x)))
  (define y (if x 1 2))
  (define z (and x 1))
  (define t (or x 2))
  (define u (let ((v x)) (lambda () v)))
  (list y z t (u)))

(test-equal '(1 1 #t #t) (set-then-test #t))
(test-equal '(2 #f 2 #f) (set-then-test #f))

(define (mutate-data p v s b)
  (define d (add-trace! 0))
  (define e (set-car! p 1))
  (define f (vector-set! v 0 2))
  (define h (string-set! s 0 #\3))
  (define i (set-box! b 4))
  (define w (car p))
  (define x (vector-ref v 0))
  (define y (string-ref s 0))
  (define z (unbox b))
  (list w x y z))

(test-equal
 '(1 2 #\3 4)
 (mutate-data (list 0) (vector 0) (string #\0) (box 0)))

;;-----------------------------------------------------------------------------

;; an init must not observe the side-effects of the inits that follow it

(define (set-parameter-after x)
  (define w x)
  (define y (list w x))
  (define d (set! x (+ x 1)))
  y)

(test-equal '(1 1) (set-parameter-after 1))

(define (mutate-data-after v)
  (define w (vector-ref v 0))
  (define y (+ w (vector-ref v 0)))
  (define d (vector-set! v 0 10))
  y)

(test-equal 2 (mutate-data-after (vector 1)))

;;-----------------------------------------------------------------------------

;; the order must be preserved when the inits have circular references

(define (circular-side-effects)
  (define a (begin (add-trace! 1) (lambda () (list b c))))
  (define b (add-trace! 2))
  (define c (add-trace! 3))
  (a))

(set! trace '())
(test-equal '(2 3) (circular-side-effects))
(test-equal '(3 2 1) trace)

(define (circular-set-parameter x)
  (define a (begin (set! x (+ x 1)) (lambda () b)))
  (define b x)
  (a))

(test-equal 2 (circular-set-parameter 1))

;;-----------------------------------------------------------------------------

;; constants, procedures and variables that are never assigned don't
;; depend on the side-effects of the preceding inits, so the compiler
;; must still propagate them to the inits that refer to them (p then has
;; no free variables and is not allocated as a closure)

(define (constants-after-side-effect)
  (define p (add-trace! (lambda () (list c d (e)))))
  (define c 42)
  (define d c)
  (define e (let ((x 1)) (lambda () x)))
  p)

(let ((p (constants-after-side-effect)))
  (test-equal '(42 42 1) (p))
  (test-assert (or (##interp-procedure? p)
                   (not (##closure? p)))))
