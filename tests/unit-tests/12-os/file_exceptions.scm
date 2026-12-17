(include "#.scm")

(define (caught thunk)
  (with-exception-catcher (lambda (e) e) thunk))

(define dir (create-temporary-directory "file-error-"))
(define path (path-expand "record" dir))

(dynamic-wind
 (lambda () #f)
 (lambda ()
   (let ((e (caught (lambda () (open-input-file path)))))
     (test-assert (file-error? e))
     (test-assert (no-such-file-or-directory-exception? e))
     (test-eq #f (file-exists-exception? e))
     (test-eq open-input-file
              (no-such-file-or-directory-exception-procedure e))
     (test-equal (list path)
                 (no-such-file-or-directory-exception-arguments e)))

   (let ((e (caught (lambda () (create-directory dir)))))
     (test-assert (file-error? e))
     (test-assert (file-exists-exception? e))
     (test-eq create-directory (file-exists-exception-procedure e))
     (test-equal (list dir) (file-exists-exception-arguments e)))

   ;; Reading a closed file port reports an OS error for the actual port.
   ;; The numeric error code is platform-specific.
   (write-file-string path "item")
   (let ((p (open-input-file path)))
     (close-port p)
     (let ((e (caught (lambda () (read-u8 p)))))
       (test-assert (os-exception? e))
       (test-assert (exact-integer? (os-exception-code e)))
       (test-assert (or (not (os-exception-message e))
                        (string? (os-exception-message e))))
       (test-eq read-u8 (os-exception-procedure e))
       (test-equal (list p) (os-exception-arguments e)))))
 (lambda () (delete-file-or-directory dir #t)))
