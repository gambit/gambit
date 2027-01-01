(include "#.scm")

(test-eq #t (boolean=? #t #t))
(test-eq #t (boolean=? #f #f #f))
(test-eq #f (boolean=? #f #t))
(test-eq #f (boolean=? #t #t #f))
(test-error-tail type-exception? (boolean=? 0 #f))
;; A mismatch does not suppress type checking of later arguments.
(test-error-tail type-exception? (boolean=? #t #f 'not-a-boolean))
