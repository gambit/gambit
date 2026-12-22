(include "#.scm")

;; Keep the data and all possible cleanup paths under a fresh directory.
(define (with-directory proc)
  (let ((dir (create-temporary-directory "file-lifecycle-")))
    (dynamic-wind
     (lambda () #f)
     (lambda () (proc dir))
     (lambda () (delete-file-or-directory dir #t)))))

(test-assert (string? (initial-current-directory)))
(test-equal "a/b/" (path-directory "a/b/file"))
(test-equal "file" (path-strip-directory "a/b/file"))
(test-equal "a/b" (path-strip-trailing-directory-separator "a/b/"))
(test-equal "" (path-directory "local"))
(test-equal "plain" (path-strip-trailing-directory-separator "plain"))
(test-error type-exception? (path-strip-directory #f))

(let ((saved (current-directory)))
  (test-assert
   (let ((dir (create-temporary-directory "empty-test-")))
     (and (file-exists? dir)
          (null? (directory-files dir))
          (begin (delete-directory dir) (not (file-exists? dir))))))
  (with-directory
   (lambda (dir)
     (parameterize ((current-directory dir))
       (test-equal (path-expand "item" dir) (path-expand "item"))
       (test-eq (void) (create-directory "sub"))
       (test-assert (file-info? (file-info "sub")))
       (test-equal '("sub") (directory-files (current-directory)))
       (test-equal
        '("sub" #t)
        (let* ((p (open-directory (current-directory)))
               (entry (read p))
               (end (read p)))
          (close-port p)
          (list entry (eof-object? end))))
       (test-eq (void) (delete-file-or-directory "sub"))
       (test-eq #f (file-exists? "sub")))))
  (test-equal saved (current-directory)))

(with-directory
 (lambda (dir)
   (let ((a (path-expand "a" dir))
         (b (path-expand "b" dir))
         (c (path-expand "c" dir))
         (when-written (seconds->time 1000000000)))
     (write-file-string a "first")
     (test-eq (void) (copy-file a b))
     (write-file-string a "changed")
     (test-equal "first" (read-file-string b))
     (test-eq (void) (rename-file b c))
     (test-eq #f (file-exists? b))
     (test-equal "first" (read-file-string c))
     (test-eq (void)
              (file-last-access-and-modification-times-set!
               c when-written when-written))
     (test-eqv 1000000000. (time->seconds (file-last-modification-time c)))
     (test-eq (void) (delete-file a))
     (test-equal '("c") (directory-files dir)))))

(test-error type-exception? (create-link #f "unused"))
(test-error type-exception? (create-symbolic-link "unused" #f))
(test-error type-exception? (create-fifo #t))

;; Links and FIFOs are not implemented on all platforms.
(define (if-supported thunk)
  (with-exception-catcher
   (lambda (e) (if (not (os-unimplemented-exception-string e)) (raise e)))
   thunk))

(with-directory
 (lambda (dir)
   (let ((src (path-expand "original" dir))
         (hard (path-expand "hard" dir))
         (sym (path-expand "sym" dir))
         (fifo (path-expand "fifo" dir)))
     (write-file-string src "content")
     (if-supported
      (lambda ()
        (create-link src hard)
        (test-equal "content" (read-file-string hard))
        (delete-file hard)
        (test-assert (file-exists? src))))
     (if-supported
      (lambda ()
        (create-symbolic-link src sym)
        (test-equal "content" (read-file-string sym))
        (delete-file sym)
        (test-assert (file-exists? src))))
     (if-supported
      (lambda ()
        (create-fifo fifo)
        (test-assert (file-exists? fifo))
        (delete-file fifo))))))
