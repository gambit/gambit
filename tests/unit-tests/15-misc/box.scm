(include "#.scm")

(define b (box 5))

(test-assert (box? b))
(test-assert (box? (box 0)))
(test-eq #f (box? 5))
(test-eq 5 (unbox b))
(test-eq (void) (set-box! b 7))
(test-eq 7 (unbox b))

(test-error-tail type-exception? (unbox 1))
(test-error-tail type-exception? (set-box! 1 2))
(test-error-tail wrong-number-of-arguments-exception? (box))
(test-error-tail wrong-number-of-arguments-exception? (box 1 2))
(test-error-tail wrong-number-of-arguments-exception? (unbox))
(test-error-tail wrong-number-of-arguments-exception? (set-box! b))

;;; Code that is never executed must still be valid in the target language.
;;; With the js target (set-box! -5 1) must generate (-5).a = 1 because
;;; -5 .a = 1 is not a valid assignment.

(define (set-box-of-non-box! execute?)
  (declare (not safe))
  (if execute?
      (set-box! -5 1)
      'not-executed))

(test-eq 'not-executed (set-box-of-non-box! #f))
