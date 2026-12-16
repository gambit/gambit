(include "#.scm")

;; Let the compiler recognize ##fast-call while keeping the globals visible.
(declare (extended-bindings))
(define (zero) 0)
(define (six a b c d e f) (list a b c d e f))
(define (count-down n)
  (if (= n 0) n (##fast-call count-down (- n 1))))

(test-equal 0 (##fast-call zero))
(test-equal '(1 2 3 4 5 6) (##fast-call six 1 2 3 4 5 6))
(test-equal 1 (+ 1 (##fast-call count-down 100000)))
(test-equal 42 (apply ##fast-call (list abs -42)))
(test-equal 42 (let ((x 40)) (##fast-call (lambda (y) (+ x y)) 2)))
(test-error-tail wrong-number-of-arguments-exception? (zero 1))
