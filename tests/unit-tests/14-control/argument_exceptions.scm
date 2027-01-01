(include "#.scm")

(define (caught thunk)
  (with-exception-catcher (lambda (e) e) thunk))

(let ((e (caught (lambda () (quotient 9 0)))))
  (test-assert (divide-by-zero-exception? e))
  (test-eq quotient (divide-by-zero-exception-procedure e))
  (test-equal '(9 0) (divide-by-zero-exception-arguments e))
  (test-eq #f (fixnum-overflow-exception? e)))

(let* ((n (##greatest-fixnum))
       (e (caught (lambda () (fx+ n 1)))))
  (test-assert (fixnum-overflow-exception? e))
  (test-eq fx+ (fixnum-overflow-exception-procedure e))
  (test-equal (list n 1) (fixnum-overflow-exception-arguments e)))

(let ((e (caught (lambda () (car 99)))))
  (test-assert (type-exception? e))
  (test-eq #f (range-exception? e))
  (test-eq car (type-exception-procedure e))
  (test-equal '(99) (type-exception-arguments e))
  (test-equal '(1 . pair) (type-exception-arg-id e))
  (test-eq 'pair (type-exception-type-id e)))

(let ((e (caught (lambda () (vector-ref '#(a b) 2)))))
  (test-assert (range-exception? e))
  (test-eq #f (type-exception? e))
  (test-eq vector-ref (range-exception-procedure e))
  (test-equal '(#(a b) 2) (range-exception-arguments e))
  (test-equal '(2 . k) (range-exception-arg-id e)))

(define (two a b) (list a b))

(let ((e (caught (lambda () (apply two '(only-one))))))
  (test-assert (wrong-number-of-arguments-exception? e))
  (test-eq two (wrong-number-of-arguments-exception-procedure e))
  (test-equal '(only-one) (wrong-number-of-arguments-exception-arguments e)))

(define (option #!key (color #f)) color)

(let ((e (caught (lambda () (option 'color 'red)))))
  (test-assert (keyword-expected-exception? e))
  (test-eq #f (unknown-keyword-argument-exception? e))
  (test-eq option (keyword-expected-exception-procedure e))
  (test-equal '(color red) (keyword-expected-exception-arguments e)))

(let ((e (caught (lambda () (option size: 42)))))
  (test-assert (unknown-keyword-argument-exception? e))
  (test-eq #f (keyword-expected-exception? e))
  (test-eq option (unknown-keyword-argument-exception-procedure e))
  (test-equal '(size: 42) (unknown-keyword-argument-exception-arguments e)))

;; In strict mode the offending argument is the longer vector.
(let* ((saved ##allow-length-mismatch?)
       (e (dynamic-wind
           (lambda () (set! ##allow-length-mismatch? #f))
           (lambda ()
             (caught (lambda () (vector-fold + 0 '#(1) '#(2 3)))))
           (lambda () (set! ##allow-length-mismatch? saved)))))
  (test-assert (length-mismatch-exception? e))
  (test-eq vector-fold (length-mismatch-exception-procedure e))
  (test-equal (list + 0 '#(1) '#(2 3)) (length-mismatch-exception-arguments e))
  (test-eqv 4 (length-mismatch-exception-arg-id e)))
