(define (check value message)
  (if (not value) (error message)))

(define (contains? text fragment)
  (let ((limit (- (string-length text) (string-length fragment))))
    (let loop ((i 0))
      (and (<= i limit)
           (or (string=? fragment (substring text i (+ i (string-length fragment))))
               (loop (+ i 1)))))))

;; A fast global call carries an explicit fixed-entry assertion. A call to
;; the very same global without it must still check the arguments.
(let ((target "fixed-entries.c"))
  (check (compile-file-to-target
          "fixed-entries.scm" output: target
          expression:
          '(begin
             (declare (standard-bindings) (extended-bindings) (safe))
             (define (known x) (##fast-call external x))
             (define (ordinary x) (external x))
             (define (unary x) (exact->inexact x))
             (define (optional x) (log x 2))
             (define (variadic x) (string-append x x))))
         "could not compile fixed entries")
  (let ((code (call-with-input-file target (lambda (port) (read-line port #f)))))
    (for-each
     (lambda (instruction)
       (check (contains? code instruction) (string-append "missing " instruction)))
     '("___JUMPGLOFIXED(___SET_NARGS(1)"
       "___JUMPGLOSAFE(___SET_NARGS(1)"
       "___JUMPPRMFIXED(___SET_NARGS(1),___PRM_exact_2d__3e_inexact)"
       "___JUMPPRM(___SET_NARGS(2),___PRM_log)"
       "___JUMPPRM(___SET_NARGS(2),___PRM_string_2d_append)")))
  (delete-file target))
