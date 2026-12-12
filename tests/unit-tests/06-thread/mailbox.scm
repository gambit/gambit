(include "#.scm")

(define self (current-thread))

;; Scanning without extraction must preserve the queue.
(test-eq 'empty (thread-receive 0 'empty))
(test-eq (void) (thread-send self 'a))
(test-eq (void) (thread-send self 'b))
(test-eq (void) (thread-send self 'c))
(test-eq 'a (thread-mailbox-next 0))
(test-eq 'b (thread-mailbox-next 0))
(test-eq (void) (thread-mailbox-rewind))
(test-eq 'a (thread-mailbox-next 0))
(test-eq 'b (thread-mailbox-next 0))

;; Remove just the middle message.  A second extraction without a scan
;; does not remove anything else.
(test-eq (void) (thread-mailbox-extract-and-rewind))
(test-eq (void) (thread-mailbox-extract-and-rewind))
(test-eq 'a (thread-receive 0))
(test-eq 'c (thread-receive 0))
(test-eq 'empty (thread-mailbox-next 0 'empty))

;; Receiving after a scan takes the *next* message and rewinds the cursor.
(thread-send self 'one)
(thread-send self 'two)
(test-eq 'one (thread-mailbox-next 0))
(test-eq 'two (thread-receive 0))
(test-eq 'one (thread-receive 0))

(define (caught thunk)
  (with-exception-catcher (lambda (e) e) thunk))

(let ((e (caught (lambda () (thread-receive 0)))))
  (test-assert (mailbox-receive-timeout-exception? e))
  (test-eq thread-receive (mailbox-receive-timeout-exception-procedure e))
  (test-equal '(0) (mailbox-receive-timeout-exception-arguments e)))

(let ((e (caught (lambda () (thread-mailbox-next 0)))))
  (test-assert (mailbox-receive-timeout-exception? e))
  (test-eq thread-mailbox-next (mailbox-receive-timeout-exception-procedure e))
  (test-equal '(0) (mailbox-receive-timeout-exception-arguments e)))

(test-error type-exception? (thread-send #f 'message))
