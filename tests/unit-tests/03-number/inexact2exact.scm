(include "#.scm")

(test-equal 123 (inexact->exact 123))
(test-equal 1/2 (inexact->exact 1/2))
(test-equal 123 (inexact->exact 123.))
(test-equal 1/2 (inexact->exact .5))
(test-equal 1/2+3/4i (inexact->exact .5+.75i))
;;; Whole numbers around the limits of fixnums and of the mantissa

(test-equal 0 (inexact->exact 0.))
(test-equal 0 (inexact->exact -0.))

(for-each
 (lambda (n)
   (for-each
    (lambda (i)
      (test-equal (+ n i) (inexact->exact (exact->inexact (+ n i))))
      (test-equal (- (+ n i)) (inexact->exact (exact->inexact (- (+ n i))))))
    '(-1 0 1)))
 (list (expt 2 14) (expt 2 28) (expt 2 29) (expt 2 30) (expt 2 31) (expt 2 32)
       1765900000 (expt 2 52) (- (expt 2 53) 2)))

(test-equal (expt 2 53) (inexact->exact 9007199254740992.))
(test-equal (expt 2 100) (inexact->exact (expt 2. 100)))
(test-equal 2469/2 (inexact->exact 1234.5))
(test-equal -2469/2 (inexact->exact -1234.5))

;;; Test exceptions

(test-error-tail type-exception? (inexact->exact 'a))

