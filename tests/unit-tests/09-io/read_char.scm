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

(let* ((bytes (u8vector 97 98 195 169 99))
       (port (open-input-u8vector (list init: bytes char-encoding: 'UTF-8))))
  (test-equal (string #\a #\b (integer->char #xe9) #\c) (read-line port #f))
  (test-assert (eof-object? (read-char port))))

;; 3-byte encodings that span two chunks in different ways

(let* ((bytes (u8vector-concatenate
               (map (lambda (i) (u8vector #xE0 #xA0 #x80)) (iota 2000))))
       (port (open-input-u8vector (list init: bytes char-encoding: 'UTF-8))))
  (test-equal (make-string 2000 (integer->char #x800)) (read-line port #f))
  (test-assert (eof-object? (read-char port))))

;; characters that cross the end of the byte buffer of a file port

(define (check-utf8-file str)
  (let ((path "read_char_temp"))
    (write-file-u8vector path (string->utf8 str))
    (test-equal
     str
     (call-with-input-file
      (list path: path char-encoding: 'UTF-8)
      (lambda (port) (read-line port #f))))
    (delete-file path)))

(for-each
 (lambda (c)
   (for-each
    (lambda (prefix)
      (check-utf8-file (string-append prefix (make-string 1500 c))))
    '("" "a" "ab" "abc")))
 (list (integer->char #xe9) (integer->char #x20ac) (integer->char #x1f600)))

;; characters whose bytes are written to a u8vector pipe in two parts

(define (check-utf8-pipe str split)
  (receive (in out) (open-u8vector-pipe '(char-encoding: UTF-8))
    (let* ((bytes (string->utf8 str))
           (len (u8vector-length bytes)))
      (thread-start!
       (make-thread
        (lambda ()
          (write-subu8vector bytes 0 split out)
          (force-output out)
          (thread-sleep! .01) ;; let the reader get the first part
          (write-subu8vector bytes split len out)
          (close-output-port out))))
      (test-equal str (read-line in #f)))))

(check-utf8-pipe (string #\a (integer->char #xe9) #\b) 2)
(check-utf8-pipe (string #\a (integer->char #x20ac) #\b) 2)
(check-utf8-pipe (string #\a (integer->char #x20ac) #\b) 3)
(check-utf8-pipe (string #\a (integer->char #x1f600) #\b) 2)
(check-utf8-pipe (string #\a (integer->char #x1f600) #\b) 3)
(check-utf8-pipe (string #\a (integer->char #x1f600) #\b) 4)
