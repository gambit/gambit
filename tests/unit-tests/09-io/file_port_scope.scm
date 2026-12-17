(include "#.scm")

(define dir (create-temporary-directory "port-scope-"))
(define data (path-expand "data" dir))
(define input (current-input-port))
(define output (current-output-port))

(dynamic-wind
 (lambda () #f)
 (lambda ()
   (test-eq 'written
            (call-with-output-file data
              (lambda (p)
                (write '(1 2) p)
                'written)))
   (test-equal '(1 2) (call-with-input-file data read))
   (test-equal
    '(1 2)
    (let* ((p (open-file (list path: data direction: 'input)))
           (x (read p)))
      (close-port p)
      x))
   (test-eq 'done
            (with-output-to-file data
              (lambda ()
                (write 'replacement)
                'done)))
   (test-eq 'replacement (with-input-from-file data read))
   (test-eq input (current-input-port))
   (test-eq output (current-output-port))
   (test-error error-exception?
               (with-input-from-file data (lambda () (error "stop"))))
   (test-eq input (current-input-port))

   ;; Loading a source path returns the path, not the last form's value.
   (let ((source (path-expand "one.scm" dir)))
     (write-file-string source "(+ 1 2)")
     (test-equal source (load source))))
 (lambda () (delete-file-or-directory dir #t)))
