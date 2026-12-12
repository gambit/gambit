(include "#.scm")

(test-equal '() (apply list '()))
(test-equal '(a b c d) (apply list 'a 'b '(c d)))
(test-eqv 10 (apply + 1 2 '(3 4)))
(test-error type-exception? (apply list '(a . b)))
(test-error wrong-number-of-arguments-exception? (apply list))

(test-equal
 '(before after)
 (list 'before
       (call-with-current-continuation
        (lambda (escape)
          (escape 'after)
          'unreachable))))

(test-eq #f (continuation? (lambda (x) x)))
(test-assert (continuation-capture (lambda (k) (continuation? k))))
(test-eqv
 43
 (+ 1 (continuation-capture (lambda (k) (continuation-graft k + 40 2)))))
(test-error type-exception? (continuation-graft #f list))
