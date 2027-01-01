(include "#.scm")

(define original (input-port-readtable (open-input-string "")))

(test-eq 'upcase
         (readtable-case-conversion?
          (readtable-case-conversion?-set original 'upcase)))

;; Setters return modified copies.  Installing one on a port must not
;; change the reader used by a second port.
(let* ((plain (readtable-case-conversion?-set original #f))
       (upper (readtable-case-conversion?-set plain 'upcase))
       (keywords (readtable-keywords-allowed?-set upper 'prefix))
       (p (open-input-string "Ice :snow"))
       (q (open-input-string "Ice")))
  (test-eq #f (readtable-case-conversion? plain))
  (test-eq 'upcase (readtable-case-conversion? keywords))
  (test-eq 'prefix (readtable-keywords-allowed? keywords))
  (test-eq (void) (input-port-readtable-set! p keywords))
  (test-eq (void) (input-port-readtable-set! q plain))
  (test-eq keywords (input-port-readtable p))
  (test-eq (string->symbol "ICE") (read p))
  (test-eq (string->keyword "SNOW") (read p))
  (test-eq (string->symbol "Ice") (read q))
  (close-port p)
  (close-port q))

(test-eq
 (string->symbol "key:")
 (let ((p (open-input-string "key:")))
   (input-port-readtable-set! p (readtable-keywords-allowed?-set original #f))
   (read p)))

(test-eq list (readtable-comment-handler
               (readtable-comment-handler-set original list)))
(test-eq #f (readtable-eval-allowed?
             (readtable-eval-allowed?-set original #f)))
(test-eq #t (readtable-sharing-allowed?
             (readtable-sharing-allowed?-set original #t)))
(test-eq 'six (readtable-start-syntax
               (readtable-start-syntax-set original 'six)))
(test-eq #t (readtable-write-cdr-read-macros?
             (readtable-write-cdr-read-macros?-set original #t)))
(test-eq #f (readtable-write-extended-read-macros?
             (readtable-write-extended-read-macros?-set original #f)))
(test-eqv #\~ (readtable-max-unescaped-char
               (readtable-max-unescaped-char-set original #\~)))

(let* ((p (open-output-string))
       (base (output-port-readtable p))
       (short (readtable-max-write-length-set base 2))
       (shallow (readtable-max-write-level-set base 1)))
  (test-eqv 2 (readtable-max-write-length short))
  (test-eqv 1 (readtable-max-write-level shallow))
  (test-eq (void) (output-port-readtable-set! p short))
  (test-eq short (output-port-readtable p))
  (write '(1 2 3) p)
  (test-equal "(1 2 ...)" (get-output-string p))
  (output-port-readtable-set! p shallow)
  (write '(1 (2 3)) p)
  (test-equal "(1 (...))" (get-output-string p))
  (close-port p))

(test-error range-exception? (readtable-max-write-level-set original -1))
(test-error range-exception? (readtable-max-write-length-set original -1))
(test-error type-exception? (readtable-max-unescaped-char-set original 65))
(test-error type-exception? (input-port-readtable (open-output-string)))
(test-error type-exception? (output-port-readtable-set! (open-output-string) #f))
