(include "#.scm")

;;; The special cases are those of the pow function of C (C99, annex F.9.4.4), see:
;;; https://en.cppreference.com/w/c/numeric/math/pow

;; ordinary values, where the result is exact

(test-eqv 1024. (##flexpt 2. 10.))
(test-eqv .125 (##flexpt 2. -3.))
(test-eqv -8. (##flexpt -2. 3.))
(test-eqv 4. (##flexpt -2. 2.))
(test-eqv -.5 (##flexpt -2. -1.))
(test-eqv 3. (##flexpt 9. .5))
(test-eqv 1.5 (##flexpt 1.5 1.))

(test-eqv 1024. (flexpt 2. 10.))
(test-eqv .125 (flexpt 2. -3.))
(test-eqv -8. (flexpt -2. 3.))
(test-eqv 4. (flexpt -2. 2.))
(test-eqv -.5 (flexpt -2. -1.))
(test-eqv 3. (flexpt 9. .5))
(test-eqv 1.5 (flexpt 1.5 1.))

;; the result is too large or too small for a flonum

(test-eqv +inf.0 (##flexpt 2. 1024.))
(test-eqv +inf.0 (##flexpt -2. 1024.))
(test-eqv -inf.0 (##flexpt -2. 1025.))
(test-eqv 0. (##flexpt 2. -1080.))
(test-eqv 0. (##flexpt -2. -1080.))
(test-eqv -0. (##flexpt -2. -1081.))

(test-eqv +inf.0 (flexpt 2. 1024.))
(test-eqv +inf.0 (flexpt -2. 1024.))
(test-eqv -inf.0 (flexpt -2. 1025.))
(test-eqv 0. (flexpt 2. -1080.))
(test-eqv 0. (flexpt -2. -1080.))
(test-eqv -0. (flexpt -2. -1081.))

;; pow(+/-0, y) returns +/-inf if y is a negative odd integer

(test-eqv +inf.0 (##flexpt 0. -3.))
(test-eqv -inf.0 (##flexpt -0. -3.))
(test-eqv +inf.0 (##flexpt 0. -1.))
(test-eqv -inf.0 (##flexpt -0. -1.))

(test-eqv +inf.0 (flexpt 0. -3.))
(test-eqv -inf.0 (flexpt -0. -3.))
(test-eqv +inf.0 (flexpt 0. -1.))
(test-eqv -inf.0 (flexpt -0. -1.))

;; pow(+/-0, y) returns +inf if y is negative and finite, and an even integer or not an integer

(test-eqv +inf.0 (##flexpt 0. -4.))
(test-eqv +inf.0 (##flexpt -0. -4.))
(test-eqv +inf.0 (##flexpt 0. -3.5))
(test-eqv +inf.0 (##flexpt -0. -3.5))

(test-eqv +inf.0 (flexpt 0. -4.))
(test-eqv +inf.0 (flexpt -0. -4.))
(test-eqv +inf.0 (flexpt 0. -3.5))
(test-eqv +inf.0 (flexpt -0. -3.5))

;; pow(+/-0, -inf) returns +inf

(test-eqv +inf.0 (##flexpt 0. -inf.0))
(test-eqv +inf.0 (##flexpt -0. -inf.0))

(test-eqv +inf.0 (flexpt 0. -inf.0))
(test-eqv +inf.0 (flexpt -0. -inf.0))

;; pow(+/-0, y) returns +/-0 if y is a positive odd integer

(test-eqv 0. (##flexpt 0. 3.))
(test-eqv -0. (##flexpt -0. 3.))
(test-eqv 0. (##flexpt 0. 1.))
(test-eqv -0. (##flexpt -0. 1.))

(test-eqv 0. (flexpt 0. 3.))
(test-eqv -0. (flexpt -0. 3.))
(test-eqv 0. (flexpt 0. 1.))
(test-eqv -0. (flexpt -0. 1.))

;; pow(+/-0, y) returns +0 if y is positive, and an even integer or not an integer

(test-eqv 0. (##flexpt 0. 4.))
(test-eqv 0. (##flexpt -0. 4.))
(test-eqv 0. (##flexpt 0. 3.5))
(test-eqv 0. (##flexpt -0. 3.5))
(test-eqv 0. (##flexpt 0. +inf.0))
(test-eqv 0. (##flexpt -0. +inf.0))

(test-eqv 0. (flexpt 0. 4.))
(test-eqv 0. (flexpt -0. 4.))
(test-eqv 0. (flexpt 0. 3.5))
(test-eqv 0. (flexpt -0. 3.5))
(test-eqv 0. (flexpt 0. +inf.0))
(test-eqv 0. (flexpt -0. +inf.0))

;; pow(-1, +/-inf) returns 1

(test-eqv 1. (##flexpt -1. +inf.0))
(test-eqv 1. (##flexpt -1. -inf.0))

(test-eqv 1. (flexpt -1. +inf.0))
(test-eqv 1. (flexpt -1. -inf.0))

;; pow(+1, y) returns 1 for any y, even when y is NaN

(test-eqv 1. (##flexpt 1. 0.))
(test-eqv 1. (##flexpt 1. -0.))
(test-eqv 1. (##flexpt 1. 2.5))
(test-eqv 1. (##flexpt 1. -2.5))
(test-eqv 1. (##flexpt 1. +inf.0))
(test-eqv 1. (##flexpt 1. -inf.0))
(test-eqv 1. (##flexpt 1. +nan.0))

(test-eqv 1. (flexpt 1. 0.))
(test-eqv 1. (flexpt 1. -0.))
(test-eqv 1. (flexpt 1. 2.5))
(test-eqv 1. (flexpt 1. -2.5))
(test-eqv 1. (flexpt 1. +inf.0))
(test-eqv 1. (flexpt 1. -inf.0))
(test-eqv 1. (flexpt 1. +nan.0))

;; pow(x, +/-0) returns 1 for any x, even when x is NaN

(test-eqv 1. (##flexpt 0. 0.))
(test-eqv 1. (##flexpt 0. -0.))
(test-eqv 1. (##flexpt -0. 0.))
(test-eqv 1. (##flexpt -0. -0.))
(test-eqv 1. (##flexpt -2.5 0.))
(test-eqv 1. (##flexpt -2.5 -0.))
(test-eqv 1. (##flexpt +inf.0 0.))
(test-eqv 1. (##flexpt +inf.0 -0.))
(test-eqv 1. (##flexpt -inf.0 0.))
(test-eqv 1. (##flexpt -inf.0 -0.))
(test-eqv 1. (##flexpt +nan.0 0.))
(test-eqv 1. (##flexpt +nan.0 -0.))

(test-eqv 1. (flexpt 0. 0.))
(test-eqv 1. (flexpt 0. -0.))
(test-eqv 1. (flexpt -0. 0.))
(test-eqv 1. (flexpt -0. -0.))
(test-eqv 1. (flexpt -2.5 0.))
(test-eqv 1. (flexpt -2.5 -0.))
(test-eqv 1. (flexpt +inf.0 0.))
(test-eqv 1. (flexpt +inf.0 -0.))
(test-eqv 1. (flexpt -inf.0 0.))
(test-eqv 1. (flexpt -inf.0 -0.))
(test-eqv 1. (flexpt +nan.0 0.))
(test-eqv 1. (flexpt +nan.0 -0.))

;; pow(x, y) returns NaN if x is finite and negative, and y is finite and not an integer

(test-assert (flnan? (##flexpt -8. .5)))
(test-assert (flnan? (##flexpt -8. -.5)))
(test-assert (flnan? (##flexpt -.5 2.5)))
(test-assert (flnan? (##flexpt -1. 1.5)))

(test-assert (flnan? (flexpt -8. .5)))
(test-assert (flnan? (flexpt -8. -.5)))
(test-assert (flnan? (flexpt -.5 2.5)))
(test-assert (flnan? (flexpt -1. 1.5)))

;; pow(x, -inf) returns +inf if |x| < 1, and +0 if |x| > 1

(test-eqv +inf.0 (##flexpt .5 -inf.0))
(test-eqv +inf.0 (##flexpt -.5 -inf.0))
(test-eqv 0. (##flexpt 1.5 -inf.0))
(test-eqv 0. (##flexpt -1.5 -inf.0))
(test-eqv 0. (##flexpt +inf.0 -inf.0))
(test-eqv 0. (##flexpt -inf.0 -inf.0))

(test-eqv +inf.0 (flexpt .5 -inf.0))
(test-eqv +inf.0 (flexpt -.5 -inf.0))
(test-eqv 0. (flexpt 1.5 -inf.0))
(test-eqv 0. (flexpt -1.5 -inf.0))
(test-eqv 0. (flexpt +inf.0 -inf.0))
(test-eqv 0. (flexpt -inf.0 -inf.0))

;; pow(x, +inf) returns +0 if |x| < 1, and +inf if |x| > 1

(test-eqv 0. (##flexpt .5 +inf.0))
(test-eqv 0. (##flexpt -.5 +inf.0))
(test-eqv +inf.0 (##flexpt 1.5 +inf.0))
(test-eqv +inf.0 (##flexpt -1.5 +inf.0))
(test-eqv +inf.0 (##flexpt +inf.0 +inf.0))
(test-eqv +inf.0 (##flexpt -inf.0 +inf.0))

(test-eqv 0. (flexpt .5 +inf.0))
(test-eqv 0. (flexpt -.5 +inf.0))
(test-eqv +inf.0 (flexpt 1.5 +inf.0))
(test-eqv +inf.0 (flexpt -1.5 +inf.0))
(test-eqv +inf.0 (flexpt +inf.0 +inf.0))
(test-eqv +inf.0 (flexpt -inf.0 +inf.0))

;; pow(-inf, y) returns -0 if y is a negative odd integer, and +0 if y is any other negative number

(test-eqv -0. (##flexpt -inf.0 -3.))
(test-eqv 0. (##flexpt -inf.0 -4.))
(test-eqv 0. (##flexpt -inf.0 -3.5))

(test-eqv -0. (flexpt -inf.0 -3.))
(test-eqv 0. (flexpt -inf.0 -4.))
(test-eqv 0. (flexpt -inf.0 -3.5))

;; pow(-inf, y) returns -inf if y is a positive odd integer, and +inf if y is any other positive number

(test-eqv -inf.0 (##flexpt -inf.0 3.))
(test-eqv +inf.0 (##flexpt -inf.0 4.))
(test-eqv +inf.0 (##flexpt -inf.0 3.5))

(test-eqv -inf.0 (flexpt -inf.0 3.))
(test-eqv +inf.0 (flexpt -inf.0 4.))
(test-eqv +inf.0 (flexpt -inf.0 3.5))

;; pow(+inf, y) returns +0 if y is negative, and +inf if y is positive

(test-eqv 0. (##flexpt +inf.0 -3.))
(test-eqv 0. (##flexpt +inf.0 -3.5))
(test-eqv +inf.0 (##flexpt +inf.0 3.))
(test-eqv +inf.0 (##flexpt +inf.0 3.5))

(test-eqv 0. (flexpt +inf.0 -3.))
(test-eqv 0. (flexpt +inf.0 -3.5))
(test-eqv +inf.0 (flexpt +inf.0 3.))
(test-eqv +inf.0 (flexpt +inf.0 3.5))

;; otherwise, the result is NaN if one of the arguments is NaN

(test-assert (flnan? (##flexpt +nan.0 1.)))
(test-assert (flnan? (##flexpt +nan.0 +inf.0)))
(test-assert (flnan? (##flexpt +nan.0 +nan.0)))
(test-assert (flnan? (##flexpt 2. +nan.0)))
(test-assert (flnan? (##flexpt 0. +nan.0)))
(test-assert (flnan? (##flexpt -1. +nan.0)))
(test-assert (flnan? (##flexpt +inf.0 +nan.0)))

(test-assert (flnan? (flexpt +nan.0 1.)))
(test-assert (flnan? (flexpt +nan.0 +inf.0)))
(test-assert (flnan? (flexpt +nan.0 +nan.0)))
(test-assert (flnan? (flexpt 2. +nan.0)))
(test-assert (flnan? (flexpt 0. +nan.0)))
(test-assert (flnan? (flexpt -1. +nan.0)))
(test-assert (flnan? (flexpt +inf.0 +nan.0)))

;;; Test exceptions

(test-error-tail type-exception? (flexpt 0 1.))
(test-error-tail type-exception? (flexpt 1/2 1.))
(test-error-tail type-exception? (flexpt 'a 1.))
(test-error-tail type-exception? (flexpt 1. 0))
(test-error-tail type-exception? (flexpt 1. 1/2))
(test-error-tail type-exception? (flexpt 1. 'a))

(test-error-tail wrong-number-of-arguments-exception? (flexpt))
(test-error-tail wrong-number-of-arguments-exception? (flexpt 1.))
(test-error-tail wrong-number-of-arguments-exception? (flexpt 1. 1. 1.))
