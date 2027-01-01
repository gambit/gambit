(include "#.scm")

(define (caught thunk)
  (with-exception-catcher (lambda (e) e) thunk))

;; The Gambit and R7RS accessors describe the same error.
(let ((e (caught (lambda () (error "bad input" 'field 42)))))
  (test-assert (error-exception? e))
  (test-assert (error-object? e))
  (test-equal "bad input" (error-exception-message e))
  (test-equal "bad input" (error-object-message e))
  (test-equal '(field 42) (error-exception-parameters e))
  (test-equal '(field 42) (error-object-irritants e))
  (test-eq #f (file-error? e)))
(test-eq #f (error-object? "bad input"))

;; A handler returning from abort must receive a noncontinuable exception
;; carrying the original reason.  Escape on the second invocation.
(let ((e (continuation-capture
          (lambda (k)
            (with-exception-handler
             (lambda (obj)
               (if (eq? obj 'stop) #f (continuation-return k obj)))
             (lambda () (abort 'stop)))))))
  (test-assert (noncontinuable-exception? e))
  (test-eq 'stop (noncontinuable-exception-reason e)))

(let ((e (caught (lambda ()
                   (define-values (x y) (values 1 2 3))
                   (list x y)))))
  (test-assert (wrong-number-of-values-exception? e))
  (test-equal '(1 2 3)
              (call-with-values
               (lambda () (wrong-number-of-values-exception-vals e))
               list)))

(test-error not-in-compilation-context-exception? (compilation-target))
