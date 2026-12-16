(include "#.scm")

;; The returns of a deep recursion must not overflow the stack of the host
;; language of the universal backend.

(define (make-list-to n)
  (let loop ((i n) (lst '()))
    (if (= i 0) lst (loop (- i 1) (cons i lst)))))

(define (map-safe f lst)
  (if (null? lst)
      '()
      (let* ((x (f (car lst)))
             (rest (map-safe f (cdr lst))))
        (cons x rest))))

(define (map-no-intr f lst)
  (declare (not interrupts-enabled))
  (if (null? lst)
      '()
      (let* ((x (f (car lst)))
             (rest (map-no-intr f (cdr lst))))
        (cons x rest))))

(define (sum n)
  (if (= n 0) 0 (+ 1 (sum (- n 1)))))

(define lst (make-list-to 100000))

(test-equal lst (map-safe (lambda (x) x) lst))
(test-equal lst (map-no-intr (lambda (x) x) lst))
(test-equal lst (map (lambda (x) x) lst))
(test-eqv 100000 (sum 100000))
