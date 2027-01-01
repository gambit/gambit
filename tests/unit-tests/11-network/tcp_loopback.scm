(include "#.scm")

;; Use only the IPv4 loopback interface and let the OS assign the port.
(define interface "127.0.0.1")
(define settings (list local-address: interface local-port-number: 0))

(define (with-port p proc)
  (dynamic-wind
   (lambda () #f)
   (lambda () (proc p))
   (lambda () (close-port p))))

(define (check-pair client peer number)
  (test-assert (positive? number))
  (test-equal #u8(127 0 0 1)
              (socket-info-address (tcp-client-peer-socket-info client)))
  (test-eqv number
            (socket-info-port-number (tcp-client-peer-socket-info client)))
  (test-eqv number
            (socket-info-port-number (tcp-client-self-socket-info peer)))
  (test-eqv
   (socket-info-port-number (tcp-client-peer-socket-info peer))
   (socket-info-port-number (tcp-client-local-socket-info client)))
  (input-port-timeout-set! peer 5.)
  (write-u8 42 client)
  (force-output client)
  (read-u8 peer))

(test-eqv
 42
 (with-port
  (exit0-when-unimplemented-operation-os-exception
   (lambda () (open-tcp-server settings)))
  (lambda (server)
    (let* ((address (tcp-server-socket-info server))
           (number (socket-info-port-number address)))
      (input-port-timeout-set! server 5.)
      (with-port
       (open-tcp-client (list server-address: interface port-number: number))
       (lambda (client)
         (with-port (read server)
           (lambda (peer) (check-pair client peer number)))))))))

;; The registration key is the settings supplied by the caller.  Removing
;; the service twice must leave no service thread behind.
(test-assert
 (let ((worker (tcp-service-register! settings (lambda () #f))))
   (tcp-service-unregister! settings)
   (and (thread? worker)
        (thread-state-abnormally-terminated? (thread-state worker)))))
(test-eq (void) (tcp-service-unregister! settings))
(test-error type-exception? (tcp-service-register! settings #f))
(test-error type-exception? (tcp-server-socket-info (open-input-string "")))
