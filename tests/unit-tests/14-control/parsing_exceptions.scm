(include "#.scm")

(define (caught thunk)
  (with-exception-catcher (lambda (e) e) thunk))

(let ((e (caught (lambda () (read (open-input-string ")"))))))
  (test-assert (datum-parsing-exception? e))
  (test-eq #f (expression-parsing-exception? e))
  (test-eq 'datum-or-eof-expected (datum-parsing-exception-kind e))
  (test-equal '() (datum-parsing-exception-parameters e))
  (test-assert (datum-parsing-exception-readenv e)))

(let ((e (caught (lambda () (eval '(if))))))
  (test-assert (expression-parsing-exception? e))
  (test-eq #f (datum-parsing-exception? e))
  (test-eq 'ill-formed-special-form (expression-parsing-exception-kind e))
  (test-equal '() (expression-parsing-exception-parameters e))
  (test-equal '(##if) (##desourcify (expression-parsing-exception-source e))))

;; Use eval in a local environment so both the code and the captured
;; environment are available, including when this file is compiled.
(let ((e (caught (lambda () (eval '(let ((x 1)) (not-bound-in-test x)))))))
  (test-assert (unbound-global-exception? e))
  (test-eq 'not-bound-in-test (unbound-global-exception-variable e))
  (test-assert (unbound-global-exception-code e))
  (test-assert (unbound-global-exception-rte e)))

(let ((e (caught (lambda () (eval '(let ((x 2)) (x "a" 1)))))))
  (test-assert (nonprocedure-operator-exception? e))
  (test-eqv 2 (nonprocedure-operator-exception-operator e))
  (test-equal '("a" 1) (nonprocedure-operator-exception-arguments e))
  (test-assert (nonprocedure-operator-exception-code e))
  (test-assert (nonprocedure-operator-exception-rte e)))
