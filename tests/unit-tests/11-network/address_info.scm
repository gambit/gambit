(include "#.scm")

;; Numeric host and service avoid any dependence on external DNS or on
;; the machine's service-name database.  No connection is made.
(define (check-address records)
  (test-assert (pair? records))
  (for-each
   (lambda (a)
     (test-assert (address-info? a))
     (test-eq 'INET (address-info-family a))
     (test-eq 'STREAM (address-info-socket-type a))
     (test-eq 'TCP (address-info-protocol a))
     (test-eqv 12345 (socket-info-port-number (address-info-socket-info a)))
     (test-equal #u8(127 0 0 1)
                 (socket-info-address (address-info-socket-info a))))
   records)
  (length records))

(test-eq #f (address-info? '()))
(test-error type-exception? (address-info-family #f))
(test-error type-exception? (address-info-socket-info #f))
(test-assert
 (positive?
  (check-address
   (exit0-when-unimplemented-operation-os-exception
    (lambda ()
      (address-infos host: "127.0.0.1"
                     service: "12345"
                     family: 'INET
                     socket-type: 'STREAM
                     protocol: 'TCP))))))
