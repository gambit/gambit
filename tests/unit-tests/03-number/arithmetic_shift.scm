(include "#.scm")

;; The arguments are passed through procedures so that the calls are not
;; constant-folded when this file is compiled.

(define (##shift x y) (##arithmetic-shift x y))
(define (shift x y) (arithmetic-shift x y))
(define (shift-left-3 x) (arithmetic-shift x 3))
(define (shift-right-3 x) (arithmetic-shift x -3))

(test-eqv 56 (shift-left-3 7))
(test-eqv -64 (shift-left-3 -8))
(test-eqv 1 (shift-right-3 15))
(test-eqv -2 (shift-right-3 -9))

(test-eqv 5 (shift 5 0))
(test-eqv 40 (##shift 5 3))
(test-eqv -3 (##shift -5 -1))

;; Left shifts. For each shift count k and fixnum width (30 bits with 32
;; bit words, 62 bits with 64 bit words, both with 2 tag bits), the
;; largest and smallest n for which the result is a fixnum, and the next n
;; for which it is not.

(test-eqv 268435456 (shift 1 28))
(test-eqv 536870912 (shift 2 28))
(test-eqv -536870912 (shift -2 28))
(test-eqv -805306368 (shift -3 28))
(test-eqv 2305843008945258496 (shift 8589934591 28))
(test-eqv 2305843009213693952 (shift 8589934592 28))
(test-eqv -2305843009213693952 (shift -8589934592 28))
(test-eqv -2305843009482129408 (shift -8589934593 28))

(test-eqv 0 (shift 0 29))
(test-eqv 536870912 (shift 1 29))
(test-eqv -536870912 (shift -1 29))
(test-eqv -1073741824 (shift -2 29))
(test-eqv 2305843008676823040 (shift 4294967295 29))
(test-eqv 2305843009213693952 (shift 4294967296 29))
(test-eqv -2305843009213693952 (shift -4294967296 29))
(test-eqv -2305843009750564864 (shift -4294967297 29))

(test-eqv 0 (shift 0 30))
(test-eqv 1073741824 (shift 1 30))
(test-eqv -1073741824 (shift -1 30))
(test-eqv 2305843008139952128 (shift 2147483647 30))
(test-eqv 2305843009213693952 (shift 2147483648 30))
(test-eqv -2305843009213693952 (shift -2147483648 30))
(test-eqv -2305843010287435776 (shift -2147483649 30))

(test-eqv 0 (shift 0 31))
(test-eqv 2147483648 (shift 1 31))
(test-eqv -2147483648 (shift -1 31))
(test-eqv 2305843007066210304 (shift 1073741823 31))
(test-eqv 2305843009213693952 (shift 1073741824 31))
(test-eqv -2305843009213693952 (shift -1073741824 31))
(test-eqv -2305843011361177600 (shift -1073741825 31))

(test-eqv 0 (shift 0 32))
(test-eqv 4294967296 (shift 1 32))
(test-eqv -4294967296 (shift -1 32))
(test-eqv 2305843004918726656 (shift 536870911 32))
(test-eqv 2305843009213693952 (shift 536870912 32))
(test-eqv -2305843009213693952 (shift -536870912 32))
(test-eqv -2305843013508661248 (shift -536870913 32))

(test-eqv 0 (shift 0 33))
(test-eqv 8589934592 (shift 1 33))
(test-eqv -8589934592 (shift -1 33))
(test-eqv 2305843000623759360 (shift 268435455 33))
(test-eqv 2305843009213693952 (shift 268435456 33))
(test-eqv -2305843009213693952 (shift -268435456 33))
(test-eqv -2305843017803628544 (shift -268435457 33))

(test-eqv 0 (shift 0 60))
(test-eqv 1152921504606846976 (shift 1 60))
(test-eqv -1152921504606846976 (shift -1 60))
(test-eqv 2305843009213693952 (shift 2 60))
(test-eqv -2305843009213693952 (shift -2 60))
(test-eqv -3458764513820540928 (shift -3 60))

(test-eqv 0 (shift 0 61))
(test-eqv 2305843009213693952 (shift 1 61))
(test-eqv -2305843009213693952 (shift -1 61))
(test-eqv -4611686018427387904 (shift -2 61))

(test-eqv 0 (shift 0 62))
(test-eqv 4611686018427387904 (shift 1 62))
(test-eqv -4611686018427387904 (shift -1 62))

(test-eqv 0 (shift 0 63))
(test-eqv 9223372036854775808 (shift 1 63))
(test-eqv -9223372036854775808 (shift -1 63))

(test-eqv 0 (shift 0 64))
(test-eqv 18446744073709551616 (shift 1 64))
(test-eqv -18446744073709551616 (shift -1 64))

(test-eqv 0 (shift 0 65))
(test-eqv 36893488147419103232 (shift 1 65))
(test-eqv -36893488147419103232 (shift -1 65))

;; Right shifts. The n around which the result changes from 0 to 1 and
;; from -1 to -2, and the largest and smallest fixnums of the width that is
;; near the shift count.

(test-eqv 0 (shift 268435455 -28))
(test-eqv 1 (shift 268435456 -28))
(test-eqv -1 (shift -268435456 -28))
(test-eqv -2 (shift -268435457 -28))
(test-eqv 1 (shift 536870911 -28))
(test-eqv -2 (shift -536870912 -28))

(test-eqv 0 (shift 536870911 -29))
(test-eqv 1 (shift 536870912 -29))
(test-eqv -1 (shift -536870912 -29))
(test-eqv -2 (shift -536870913 -29))

(test-eqv 0 (shift 1073741823 -30))
(test-eqv 1 (shift 1073741824 -30))
(test-eqv -1 (shift -1073741824 -30))
(test-eqv -2 (shift -1073741825 -30))
(test-eqv 0 (shift 536870911 -30))
(test-eqv -1 (shift -536870912 -30))

(test-eqv 0 (shift 2147483647 -31))
(test-eqv 1 (shift 2147483648 -31))
(test-eqv -1 (shift -2147483648 -31))
(test-eqv -2 (shift -2147483649 -31))
(test-eqv 0 (shift 536870911 -31))
(test-eqv -1 (shift -536870912 -31))

(test-eqv 0 (shift 4294967295 -32))
(test-eqv 1 (shift 4294967296 -32))
(test-eqv -1 (shift -4294967296 -32))
(test-eqv -2 (shift -4294967297 -32))
(test-eqv 0 (shift 536870911 -32))
(test-eqv -1 (shift -536870912 -32))

(test-eqv 0 (shift 8589934591 -33))
(test-eqv 1 (shift 8589934592 -33))
(test-eqv -1 (shift -8589934592 -33))
(test-eqv -2 (shift -8589934593 -33))
(test-eqv 0 (shift 536870911 -33))
(test-eqv -1 (shift -536870912 -33))

(test-eqv 0 (shift 1152921504606846975 -60))
(test-eqv 1 (shift 1152921504606846976 -60))
(test-eqv -1 (shift -1152921504606846976 -60))
(test-eqv -2 (shift -1152921504606846977 -60))
(test-eqv 1 (shift 2305843009213693951 -60))
(test-eqv -2 (shift -2305843009213693952 -60))

(test-eqv 0 (shift 2305843009213693951 -61))
(test-eqv 1 (shift 2305843009213693952 -61))
(test-eqv -1 (shift -2305843009213693952 -61))
(test-eqv -2 (shift -2305843009213693953 -61))

(test-eqv 0 (shift 4611686018427387903 -62))
(test-eqv 1 (shift 4611686018427387904 -62))
(test-eqv -1 (shift -4611686018427387904 -62))
(test-eqv -2 (shift -4611686018427387905 -62))
(test-eqv 0 (shift 2305843009213693951 -62))
(test-eqv -1 (shift -2305843009213693952 -62))

(test-eqv 0 (shift 9223372036854775807 -63))
(test-eqv 1 (shift 9223372036854775808 -63))
(test-eqv -1 (shift -9223372036854775808 -63))
(test-eqv -2 (shift -9223372036854775809 -63))
(test-eqv 0 (shift 2305843009213693951 -63))
(test-eqv -1 (shift -2305843009213693952 -63))

(test-eqv 0 (shift 18446744073709551615 -64))
(test-eqv 1 (shift 18446744073709551616 -64))
(test-eqv -1 (shift -18446744073709551616 -64))
(test-eqv -2 (shift -18446744073709551617 -64))
(test-eqv 0 (shift 2305843009213693951 -64))
(test-eqv -1 (shift -2305843009213693952 -64))

(test-eqv 0 (shift 36893488147419103231 -65))
(test-eqv 1 (shift 36893488147419103232 -65))
(test-eqv -1 (shift -36893488147419103232 -65))
(test-eqv -2 (shift -36893488147419103233 -65))
(test-eqv 0 (shift 2305843009213693951 -65))
(test-eqv -1 (shift -2305843009213693952 -65))

;; Shift counts that are not fixnums.

(test-eqv 0 (shift 5 (- (expt 2 100))))
(test-eqv -1 (shift -5 (- (expt 2 100))))

(test-error-tail type-exception? (arithmetic-shift 0. 1))
(test-error-tail type-exception? (arithmetic-shift .5 1))
(test-error-tail type-exception? (arithmetic-shift 1 .5))
(test-error-tail type-exception? (arithmetic-shift 1 1/2))

(test-error-tail wrong-number-of-arguments-exception? (arithmetic-shift))
(test-error-tail wrong-number-of-arguments-exception? (arithmetic-shift 1))
(test-error-tail wrong-number-of-arguments-exception? (arithmetic-shift 1 1 1))
