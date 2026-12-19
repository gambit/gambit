(include "#.scm")

(test-equal #\newline (with-input-from-string "\n" (lambda () (read-char))))

(test-equal #!eof (with-input-from-string "" (lambda () (read-char))))

(test-equal
 '(#\a #\b #!eof)
 (with-input-from-string
  "ab"
  (lambda ()
    (let* ((a (read-char)) (b (read-char)) (c (read-char))) (list a b c)))))

(test-equal
 '(#\a #\b #!eof)
 (call-with-input-string
  "ab"
  (lambda (port)
    (let* ((a (read-char port)) (b (read-char port)) (c (read-char port)))
      (list a b c)))))

(test-error-tail
 wrong-number-of-arguments-exception?
 (read-char (current-input-port) #f))

(test-error-tail type-exception? (read-char #f))

;; characters of 1 to 4 bytes, also when they cross the end of the port's buffer

(define (check-utf8 str)
  (test-equal
   str
   (call-with-input-u8vector
    (list init: (string->utf8 str) char-encoding: 'UTF-8)
    (lambda (port) (read-line port #f)))))

(check-utf8 (string #\a (integer->char #xe9) (integer->char #x20ac)
                    (integer->char #x10000) (integer->char #x1f600)
                    (integer->char #x10ffff)))
(check-utf8 (make-string 2000 (integer->char #x1f600)))
(check-utf8 (string-append "a" (make-string 2000 (integer->char #x1f600))))
(check-utf8 (string-append "ab" (make-string 2000 (integer->char #x1f600))))
(check-utf8 (string-append "abc" (make-string 2000 (integer->char #x1f600))))

;; decoding must not change the u8vector that the port reads from

(let* ((u8vect (u8vector 97 98 195 169 99))
       (port (open-input-u8vector (list init: u8vect char-encoding: 'UTF-8))))
  (test-equal (string #\a #\b (integer->char #xe9) #\c) (read-line port #f))
  (test-assert (eof-object? (read-char port)))
  (test-equal (u8vector 97 98 195 169 99) u8vect))
