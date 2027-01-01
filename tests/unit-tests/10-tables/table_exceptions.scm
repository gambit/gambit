(include "#.scm")

(define (caught thunk)
  (with-exception-catcher (lambda (e) e) thunk))

(let* ((t (make-table))
       (e (caught (lambda () (table-ref t 'missing)))))
  (test-assert (unbound-key-exception? e))
  (test-eq table-ref (unbound-key-exception-procedure e))
  (test-equal (list t 'missing) (unbound-key-exception-arguments e))
  (test-eq #f (invalid-hash-number-exception? e))
  (test-eq 'fallback (table-ref t 'missing 'fallback)))

;; Report the user-supplied hash function and the key it received.
(define (bad-hash key) 'not-a-fixnum)

(let* ((t (make-table test: equal? hash: bad-hash))
       (e (caught (lambda () (table-set! t 'key 1)))))
  (test-assert (invalid-hash-number-exception? e))
  (test-eq bad-hash (invalid-hash-number-exception-procedure e))
  (test-equal '(key) (invalid-hash-number-exception-arguments e))
  (test-eqv 0 (table-length t)))
