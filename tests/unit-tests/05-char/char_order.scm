(include "#.scm")

;; Case-sensitive comparisons use character codes and check every pair.
(test-eq #t (char=? #\a #\a #\a))
(test-eq #f (char=? #\a #\a #\A))
(test-eq #t (char<? #\A #\a #\z))
(test-eq #f (char<? #\a #\b #\b))
(test-eq #t (char<=? #\A #\A #\b))
(test-eq #f (char<=? #\a #\b #\a))
(test-eq #t (char>? #\z #\a #\A))
(test-eq #f (char>? #\b #\b #\a))
(test-eq #t (char>=? #\b #\a #\a))
(test-eq #f (char>=? #\b #\a #\b))
(test-eq #t (char-ci>=? #\Z #\z #\A))
(test-eq #f (char-ci>=? #\Z #\a #\B))
(test-error-tail type-exception? (char=? #\a 'a))
(test-error-tail type-exception? (char<? 0 #\b))
(test-error-tail type-exception? (char>=? #\a #\a #f))

(test-eqv 0 (char->integer (integer->char 0)))
(test-eqv 65 (char->integer #\A))
(test-eqv #\z (integer->char 122))
(test-eqv #x10ffff (char->integer (integer->char #x10ffff)))
(test-error-tail range-exception? (integer->char -1))
(test-error-tail range-exception? (integer->char #xd800))
(test-error-tail range-exception? (integer->char #x110000))
(test-error-tail type-exception? (char->integer "x"))

;; A linear-update operation may reuse the base set or return a new one.
(test-assert
 (char-set= (char-set #\x #\a #\b)
            (string->char-set! "aaba" (char-set #\x #\b))))
(test-assert (char-set= (char-set #\z) (string->char-set! "" (char-set #\z))))
(test-error type-exception? (string->char-set! "xy" 0))
