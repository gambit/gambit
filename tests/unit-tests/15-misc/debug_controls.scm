(include "#.scm")

;; eval gives us a fresh interpreted procedure even in a compiled test.
;; Never invoke it while a breakpoint is installed.
(define f (eval '(lambda (x) (+ x 1))))

(dynamic-wind
 (lambda () #f)
 (lambda ()
   (test-eq (void) (trace f))
   (test-eq (void) (trace f))
   (test-eqv 1 (count (lambda (p) (eq? p f)) (trace)))
   (test-eq (void) (break f))
   (test-eq (void) (break f))
   (test-eqv 1 (count (lambda (p) (eq? p f)) (break)))
   (test-eq (void) (untrace f))
   (test-eq #f (memq f (trace)))
   (test-assert (memq f (break)))
   (test-eq (void) (unbreak f))
   (test-eq #f (memq f (break))))
 (lambda ()
   (untrace f)
   (unbreak f)))
(test-eqv 3 (f 2))

;; Check the noninteractive error paths without opening the debugger,
;; invoking the interrupt handler or launching a documentation viewer.
(test-error wrong-number-of-arguments-exception? (step 0))
(test-error range-exception? (step-level-set! -1))
(test-error range-exception? (step-level-set! 8))
(test-error type-exception? (step-level-set! #f))
(test-error wrong-number-of-arguments-exception? (help 'car 'cdr))
(test-error wrong-number-of-arguments-exception?
            (default-user-interrupt-handler 'extra))
(test-error type-exception? (transcript-on #f))
(test-error wrong-number-of-arguments-exception? (transcript-off #f))
(test-eq (void) (transcript-off))
