(include "#.scm")

(test-assert (string? (path-expand "foo.bar")))
(test-equal ".bar" (path-extension "foo.bar"))
(test-assert (string? (path-normalize "foo.bar")))
(test-equal "foo" (path-strip-extension "foo.bar"))
(test-assert (string? (path-strip-volume (path-expand "foo.bar"))))
(test-assert (string? (path-volume (path-expand "foo.bar"))))
(test-error-tail type-exception? (path-expand 1))
(test-error-tail wrong-number-of-arguments-exception? (path-expand))

;; ##path-expand with expand-tilde? #f joins a name to a directory
;; literally

(define dir/ (current-directory))
(define dir (substring dir/ 0 (- (string-length dir/) 1)))

(for-each
 (lambda (name)
   (test-equal (string-append dir/ name) (##path-expand name dir/ #f))
   (test-equal (string-append dir/ name) (##path-expand name dir #f)))
 '("foo" "~" "~~" "~~lib" "~nosuchuser" "~/foo"))

;; by default a leading "~" is expanded, even with an origin
(test-equal (path-expand "~~lib") (path-expand "~~lib" dir))
(test-equal (path-expand "~~lib") (##path-expand "~~lib" dir/))
