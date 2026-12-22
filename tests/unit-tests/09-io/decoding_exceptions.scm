(include "#.scm")

(define (caught thunk)
  (with-exception-catcher (lambda (e) e) thunk))

(let* ((bytes #u8(65 255 66))
       (e (caught (lambda () (utf8->string bytes 1 2)))))
  (test-assert (invalid-utf8-encoding-exception? e))
  (test-assert (procedure? (invalid-utf8-encoding-exception-procedure e)))
  (test-equal (list bytes 1 2)
              (invalid-utf8-encoding-exception-arguments e))
  (test-equal "A" (utf8->string bytes 0 1)))

;; A peek buffers the decoded character.  A byte read must not silently
;; discard it, and the character must remain available after the error.
(let ((p (open-input-u8vector #u8(65 66))))
  (test-eqv #\A (peek-char p))
  (let ((e (caught (lambda () (read-u8 p)))))
    (test-assert (nonempty-input-port-character-buffer-exception? e))
    (test-eq read-u8
             (nonempty-input-port-character-buffer-exception-procedure e))
    (test-equal (list p)
                (nonempty-input-port-character-buffer-exception-arguments e)))
  (test-eqv #\A (read-char p))
  (test-eqv #\B (read-char p))
  (close-port p))
