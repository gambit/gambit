(include "#.scm")

;;; Code that is never executed must still be valid in the target language.
;;; With the js target (vector-length 11) used to generate 11.length .

(define (length-of-non-vector execute?)
  (declare (not safe))
  (if execute?
      (vector-length 11)
      'not-executed))

(test-equal 'not-executed (length-of-non-vector #f))
