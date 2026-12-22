(include "#.scm")

(test-equal
 '(a (b c) #t)
 (with-input-from-vector '#(a (b c))
   (lambda ()
     (let* ((first (read))
            (second (read)))
       (list first second (eof-object? (read)))))))
(test-equal
 '#(a (b c))
 (with-output-to-vector
   (lambda ()
     (write 'a)
     (write '(b c)))))

(test-equal
 '(#t #t hello)
 (let ((p (open-vector '#(hello))))
   (list (input-port-open? p) (output-port-open? p) (read p))))
(test-eqv #\H (read-char (open-string "Hi")))
(test-eqv 255 (read-u8 (open-u8vector #u8(255))))

(let ((p (open-input-string "a")))
  (test-assert (char-ready? p))
  (test-eqv #\a (read-char p))
  (test-assert (char-ready? p)) ;; reading EOF will not block
  (test-assert (eof-object? (read-char p)))
  (test-eq (void) (port-io-exception-handler-set! p raise))
  (test-error type-exception? (port-io-exception-handler-set! p #f))
  (close-port p))

(let ((p (open-output-string)))
  (display "text" p)
  (test-eq (void) (newline p))
  (test-eq (void) (flush-output-port p))
  (test-equal "text\n" (get-output-string p))
  (close-port p))

(test-eqv 17 (read-u8 (open-input-bytevector #u8(17))))
(test-assert (eof-object? (read-u8 (open-input-u8vector #u8()))))
(let ((p (open-input-u8vector #u8(0 255))))
  (test-assert (u8-ready? p))
  (test-eqv 0 (read-u8 p))
  (test-eqv 255 (read-u8 p))
  (test-assert (u8-ready? p))
  (test-assert (eof-object? (read-u8 p)))
  (close-port p))

(test-equal
 #u8(0 128 255)
 (let ((p (open-output-u8vector)))
   (write-u8 0 p)
   (write-bytevector #u8(128 255) p)
   (get-output-u8vector p)))
(test-error type-exception? (input-port-open? #f))
(test-error type-exception? (output-port-open? (open-input-string "")))
(test-error type-exception? (open-input-bytevector ""))
(test-error type-exception? (get-output-u8vector (open-output-string)))
