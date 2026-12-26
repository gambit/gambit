(include "#.scm")

;; The names of the entries of a directory must be taken literally by a
;; recursive delete-file-or-directory. If it expands them, an entry named
;; "~" deletes the content of the home directory and "~~" the content of
;; the installation directory. So HOME is a temporary directory here, and
;; "~~" is only tried when nothing went wrong with the other names.

(define top (path-expand "" (create-temporary-directory)))
(define (in-top name) (string-append top name))

(define home (in-top "home/"))
(define keep (string-append home "keep"))

(define (touch path) (write-file-string path "x"))
(define (home-intact?) (and (file-exists? keep) (file-exists? home)))

;; Create a directory containing an entry called name which is a file, or
;; a directory with a file and a nested entry of the same name.

(define (make-tree dir name directory?)
  (let ((entry (string-append dir "/" name)))
    (create-directory dir)
    (touch (string-append dir "/file"))
    (if directory?
        (begin
          (create-directory entry)
          (touch (string-append entry "/file"))
          (touch (string-append entry "/" name)))
        (touch entry))))

;; Delete such a tree through path and check that only the tree is gone.

(define (deletes? path name directory?)
  (let ((dir (in-top "tree")))
    (make-tree dir name directory?)
    (with-exception-catcher
     (lambda (e) #f)
     (lambda ()
       (delete-file-or-directory path #t)
       (and (not (file-exists? dir))
            (home-intact?))))))

(define (cleanup)
  (for-each (lambda (name)
              (let ((dir (string-append (in-top "tree/") name)))
                (for-each (lambda (file)
                            (if (file-exists? file) (delete-file file)))
                          (list (string-append dir "/file")
                                (string-append dir "/" name)))
                (if (file-exists? dir)
                    (if (eq? (file-type dir) 'directory)
                        (delete-directory dir)
                        (delete-file dir)))))
            '("~" "~nosuchuser" "~~nosuchdir" "~~"))
  (for-each (lambda (file) (if (file-exists? file) (delete-file file)))
            (list (in-top "tree/file") keep))
  (for-each (lambda (dir) (if (file-exists? dir) (delete-directory dir)))
            (list (in-top "tree") home top)))

(define (check name directory?)
  (deletes? (in-top "tree") name directory?))

(create-directory home)
(touch keep)
(setenv "HOME" (in-top "home"))

(if (not (equal? (path-normalize keep) (path-normalize "~/keep")))

    (##failed-test "HOME has no effect on path-expand" (path-expand "~/keep"))

    (begin

      (test-assert (check "~" #f))

      (if (not ##failed-test?)
          (begin
            (test-assert (check "~" #t))
            (test-assert (check "~nosuchuser" #f))
            (test-assert (check "~nosuchuser" #t))
            (test-assert (check "~~nosuchdir" #f))
            (test-assert (check "~~nosuchdir" #t))))

      (if (not ##failed-test?)
          (begin
            (test-assert (check "~~" #f))
            (test-assert (check "~~" #t))

            ;; other forms of the path of the directory
            (test-assert (deletes? (in-top "tree/") "~" #t))
            (parameterize ((current-directory top))
              (test-assert (deletes? "tree" "~" #t))
              (test-assert (deletes? "./tree/" "~" #t)))

            ;; the path that is passed is still expanded
            (test-assert (deletes? "~/../tree" "~" #t))))))

(cleanup)

(test-error-tail type-exception? (delete-file-or-directory #f))
(test-error-tail type-exception? (delete-file-or-directory #f #t))

(test-error-tail wrong-number-of-arguments-exception? (delete-file-or-directory))
(test-error-tail wrong-number-of-arguments-exception? (delete-file-or-directory "foo" #t #f))
