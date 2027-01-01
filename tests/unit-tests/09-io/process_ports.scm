(include "#.scm")

;; The interpreter runs both source tests and the dynamically compiled
;; files produced by run-unit-tests.scm -gsc.  Do not re-execute a
;; standalone program as its own child.
(define interpreter (executable-path))

(if (not (string=? (path-strip-extension (path-strip-directory interpreter))
                   "gsi"))
    (exit 0))

(define (child expr)
  (list path: interpreter arguments: (list "-f" "-e" expr)))

(define sender (child "(write 23)"))
(define receiver (child "(exit (if (equal? (read) 17) 0 1))"))

;; A child blocked waiting for input cannot finish until the parent
;; supplies it.  This makes the zero-timeout cases independent of speed.
(define (round-trip p)
  (dynamic-wind
   (lambda () #f)
   (lambda ()
     (test-assert (positive? (process-pid p)))
     (test-eq 'waiting (process-status p 0 'waiting))
     (let ((e (with-exception-catcher (lambda (e) e)
                (lambda () (process-status p 0)))))
       (test-assert (unterminated-process-exception? e))
       (test-eq process-status (unterminated-process-exception-procedure e))
       (test-equal (list p) (unterminated-process-exception-arguments e)))
     (write 22 p)
     (close-output-port p)
     (input-port-timeout-set! p 10.)
     (test-eqv 23 (read p))
     (process-status p 10 'timeout))
   (lambda () (close-port p))))

(test-eqv
 0
 (round-trip
  (exit0-when-unimplemented-operation-os-exception
   (lambda () (open-process (child "(write (+ 1 (read)))"))))))

(test-equal
 '(23 0)
 (let* ((p (open-input-process sender))
        (x (read p))
        (status (process-status p 10 'timeout)))
   (close-port p)
   (list x status)))

(test-eqv
 0
 (let ((p (open-output-process receiver)))
   (write 17 p)
   (close-output-port p)
   (process-status p 10 'timeout)))

(test-eqv 23 (call-with-input-process sender read))
(test-eq 'sent
         (call-with-output-process receiver
           (lambda (p) (write 17 p) 'sent)))

(let ((in (current-input-port))
      (out (current-output-port)))
  (test-eqv 23 (with-input-from-process sender read))
  (test-eq 'done
           (with-output-to-process receiver (lambda () (write 17) 'done)))
  (test-eq in (current-input-port))
  (test-eq out (current-output-port)))
