;;;============================================================================

;;; File: "#.scm"

;;; Copyright (c) 2013-2026 by Marc Feeley, All Rights Reserved.

;;;============================================================================

(define ##failed-test? #f)

(define (##failed-test msg #!optional (actual-result ##failed-test-absent))
  (println
   (call-with-output-string
    ""
    (lambda (port)
      (##display msg port)
      (if (##not (##eq? actual-result ##failed-test-absent))
          (begin
            (##display " GOT " port)
            (##write actual-result port))))))
  (set! ##failed-test? #t))

(define ##failed-test-absent '$$fake-absent-object$$)

(define (##test-error-proc error-type test-expr-thunk msg tail-exn?)
  (##continuation-capture
   (lambda (return)
     (with-exception-handler
      (lambda (e)
        (##continuation-capture
         (lambda (cont)
           (##continuation-graft
            return
            (lambda ()
              (let ((creator (##continuation-creator cont)))
                (cond ((and (##procedure? error-type)
                            (##not (error-type e)))
                       (##failed-test msg e))
                      ((and tail-exn?
                            (##not (##eq? creator ##call-thunk)))
                       (##failed-test
                        msg
                        (##list 'nontail-exception-raised-in creator))))))))))
      (lambda ()
        (##failed-test msg (##call-thunk test-expr-thunk)))))))

(define (##call-thunk thunk)
  ;; make sure continuation of thunk has ##call-thunk as creator
  (##first-argument (thunk)))

(define (##test-approximate-proc expected test-expr-value error msg)

  (define (isnan? x)
    (##not (##= x x)))

  (define (similar? x y)
    (or (and (isnan? x)
             (isnan? y))
        (and (##infinite? x)
             (##infinite? y)
             (##= x y))
        (and (##finite? x)
             (##finite? y)
             (##<= (##abs (##- x y)) error))))

  (if (##not (and (##number? expected)
                  (##number? test-expr-value)
                  (similar? (##real-part expected)
                            (##real-part test-expr-value))
                  (similar? (##imag-part expected)
                            (##imag-part test-expr-value))))
      (begin
        #; (pp (list expected test-expr-value))  ;; for debugging purposes
        (##failed-test msg test-expr-value))))

(##define-macro (##setup-test)

  (define tested-procs (cons #f '()))

  (eval `(##begin

           (define ##enable-tests?
             (make-parameter #t))

           (define ##tested-procs-tbl
             (##make-table 'test: ##eq?))

           (define ##tested-procs ',tested-procs)

           (define (##determine-tested-procedures src)

             (define (walk-cond-clauses clauses)
               (for-each
                (lambda (clause)
                  (if (pair? clause)
                      (begin
                        (if (not (eq? (car clause) 'else))
                            (walk (car clause)))
                        (if (pair? (cdr clause))
                            (begin
                              (if (not (eq? (cadr clause) '=>))
                                  (walk (cadr clause)))
                              (for-each walk (cddr clause)))))))
                clauses))

             (define (walk-let-bindings bindings)
               (if (list? bindings)
                   (for-each
                    (lambda (b)
                      (if (and (pair? b) (pair? (cdr b)))
                          (walk (cadr b))))
                    bindings)))

             (define (walk expr)
               ;; This parses a subset of Scheme expressions that
               ;; probably covers all the forms of expressions that might
               ;; occur in test expressions. Extend as needed.
               (if (pair? expr)
                   (case (car expr)
                     ((quote quasiquote)
                      #f)
                     ((lambda set! define define-values)
                      (for-each walk (cddr expr)))
                     ((if and or begin when unless delay delay-force)
                      (for-each walk (cdr expr)))
                     ((let)
                      (if (and (pair? (cdr expr)) (symbol? (cadr expr)))
                          (set! expr (cdr expr)))
                      (if (pair? (cdr expr))
                          (begin
                            (walk-let-bindings (cadr expr))
                            (for-each walk (cddr expr)))))
                     ((let* letrec letrec*)
                      (if (pair? (cdr expr))
                          (begin
                            (walk-let-bindings (cadr expr))
                            (for-each walk (cddr expr)))))
                     ((let-values let*-values)
                      (if (pair? (cdr expr))
                          (begin
                            (walk-let-bindings (cadr expr))
                            (for-each walk (cddr expr)))))
                     ((cond)
                      (walk-cond-clauses (cdr expr)))
                     ((case)
                      (if (pair? (cdr expr))
                          (begin
                            (walk (cadr expr))
                            (for-each
                             (lambda (clause)
                               (if (pair? clause)
                                   (for-each walk (cdr clause))))
                             (cddr expr)))))
                     ((do)
                      (if (pair? (cdr expr))
                          (begin
                            (if (list? (cadr expr))
                                (for-each
                                 (lambda (b)
                                   (if (pair? b)
                                       (begin
                                         (if (pair? (cdr b)) (walk (cadr b)))
                                         (if (and (pair? (cdr b))
                                                  (pair? (cddr b)))
                                             (walk (caddr b))))))
                                 (cadr expr)))
                            (if (pair? (cddr expr))
                                (begin
                                  (if (list? (caddr expr))
                                      (for-each walk (caddr expr)))
                                  (for-each walk (cdddr expr)))))))
                     ((parameterize)
                      (if (pair? (cdr expr))
                          (begin
                            (if (list? (cadr expr))
                                (for-each
                                 (lambda (b)
                                   (if (pair? b)
                                       (begin
                                         (walk (car b))
                                         (if (pair? (cdr b))
                                             (walk (cadr b))))))
                                 (cadr expr)))
                            (for-each walk (cddr expr)))))
                     ((guard)
                      (if (and (pair? (cdr expr)) (pair? (cadr expr)))
                          (walk-cond-clauses (cdr (cadr expr))))
                      (if (pair? (cdr expr))
                          (for-each walk (cddr expr))))
                     ((receive)
                      (for-each walk (cddr expr)))
                     ((case-lambda)
                      (for-each
                       (lambda (clause)
                         (if (pair? clause)
                             (for-each walk (cdr clause))))
                       (cdr expr)))
                     (else
                      (let ((first (car expr)))
                        (if (symbol? first)
                            (if (not (table-ref ##tested-procs-tbl first #f))
                                (begin
                                  (set-cdr! ##tested-procs
                                            (cons first (cdr ##tested-procs)))
                                  (table-set! ##tested-procs-tbl first #t))))
                        (for-each walk expr))))))

             (if (getenv "GAMBIT_COVERAGE" #f)
                 (walk (##desourcify src))))

           (define (##expand-test-relation src positive? relation)
             (##deconstruct-call
              src
              -2
              (lambda (a #!optional (b '$absent$) (c '$absent$))
                (let ((test-name
                       (if (eq? c '$absent$) #f a))
                      (expected
                       (if (eq? c '$absent$) (if (eq? b '$absent$) #t a) b))
                      (test-expr
                       (if (eq? c '$absent$) (if (eq? b '$absent$) a b) c)))
                  (##determine-tested-procedures test-expr)
                  (let ((report (##failed-test-gen src '$actual-result$)))
                    `(let (($expected-result$ ,(##sourcify expected src))
                           ($actual-result$ ,(##sourcify test-expr src)))
                       (if (,relation $expected-result$ $actual-result$)
                           ,(if positive? #f report)
                           ,(if positive? report #f))))))))

           (define (##expand-test-assert src positive?)
             (##deconstruct-call
              src
              -1
              (lambda (a #!optional (b '$absent$))
                (let ((test-name
                       (if (eq? b '$absent$) #f a))
                      (expression
                       (if (eq? b '$absent$) a b)))
                  (##determine-tested-procedures expression)
                  (let ((report (##failed-test-gen src #f)))
                    `(if (##not ,expression)
                         ,report
                         #f))))))

           (define (##expand-test-error src tail-exn?)
             (##deconstruct-call
              src
              -2
              (lambda (a #!optional (b '$absent$) (c '$absent$))
                (let ((test-name
                       (if (eq? c '$absent$) #f a))
                      (error-type
                       (if (eq? c '$absent$) (if (eq? b '$absent$) #t a) b))
                      (test-expr
                       (if (eq? c '$absent$) (if (eq? b '$absent$) a b) c)))
                  (##determine-tested-procedures test-expr)
                  (let ((msg (##failed-test-msg src)))
                    (##sourcify
                     (list (##sourcify '##test-error-proc src)
                           (##sourcify error-type src)
                           (##sourcify `(lambda () ,test-expr) src)
                           (##sourcify msg src)
                           (##sourcify tail-exn? src))
                     src))))))

           (define (##expand-test-approximate src)
             (##deconstruct-call
              src
              -3
              (lambda (a b c #!optional (d '$absent$))
                (let ((test-name
                       (if (eq? d '$absent$) #f a))
                      (expected
                       (if (eq? d '$absent$) a b))
                      (test-expr
                       (if (eq? d '$absent$) b c))
                      (error
                       (if (eq? d '$absent$) c d)))
                  (##determine-tested-procedures test-expr)
                  (let ((msg (##failed-test-msg src)))
                    (##sourcify
                     (list (##sourcify '##test-approximate-proc src)
                           (##sourcify expected src)
                           (##sourcify test-expr src)
                           (##sourcify error src)
                           (##sourcify msg src))
                     src))))))

           (define (##expand-test src)
             (if (not (##enable-tests?))
                 '(##begin)
                 (let ((form (##source-strip src)))
                   (case (##source-strip (car form))

                     ((test-assert)
                      (##expand-test-assert src #t))
                     ((test-equal)
                      (##expand-test-relation src #t '##equal?))
                     ((test-eqv)
                      (##expand-test-relation src #t '##eqv?))
                     ((test-eq)
                      (##expand-test-relation src #t '##eq?))

                     ((test-approximate)
                      (##expand-test-approximate src))

                     ((test-error)
                      (##expand-test-error src #f))
                     ((test-error-tail)
                      (##expand-test-error src #t))

                     (else
                      (##raise-expression-parsing-exception
                       'ill-formed-special-form
                       src))))))

           (define (##failed-test-msg src)
             (call-with-output-string
              ""
              (lambda (port)
                (let ((locat (##source-locat src)))
                  (if locat
                      (begin
                        (##display-locat locat #t port)
                        (display ": " port))))
                (display "FAILED " port)
                (write (##desourcify src) port))))

           (define (##failed-test-gen src actual-result)
             (##sourcify
              (list (##sourcify '##failed-test src)
                    (##sourcify (##failed-test-msg src) src)
                    (##sourcify actual-result src))
              src))
           ))

  `(define ##tested-procs (##cdr ',tested-procs)))

(##setup-test)

;; SRFI 64 compatible forms:

(##define-syntax test-assert      (lambda (src) (##expand-test src)))
(##define-syntax test-equal       (lambda (src) (##expand-test src)))
(##define-syntax test-eqv         (lambda (src) (##expand-test src)))
(##define-syntax test-eq          (lambda (src) (##expand-test src)))
(##define-syntax test-approximate (lambda (src) (##expand-test src)))
(##define-syntax test-error       (lambda (src) (##expand-test src)))

;; SRFI 64 extension:

(##define-syntax test-error-tail  (lambda (src) (##expand-test src)))

(define epsilon 0)

;; at exit, verify if any tests failed
(let ((##exit-old ##exit))
  (set! ##exit
        (lambda rest
          (if (pair? rest)
              (##exit-old (car rest))
              (begin

                (if (##getenv "GAMBIT_COVERAGE" #f)
                    (let ((coverage (##make-table 'test: ##eq?)))
                      (##for-each
                       (lambda (proc)
                         (##table-set! coverage proc #t))
                       (if (##file-exists? "gambit-coverage")
                           (##with-input-from-file "gambit-coverage" read-all)
                           '()))
                      (##for-each
                       (lambda (proc)
                         (##table-set! coverage proc #t))
                       ##tested-procs)
                      (##with-output-to-file
                          "gambit-coverage"
                        (lambda ()
                          (##for-each
                           (lambda (proc)
                             (##pretty-print proc))
                           (##list-sort
                            (lambda (x y)
                              (##string<=? (##symbol->string x)
                                           (##symbol->string y)))
                            (##map ##car (##table->list coverage))))))))

                (##exit-cleanup)
                (##exit-with-err-code-no-cleanup
                 (if ##failed-test? 2 1)))))))

(define (exception-description-string e)
  (##with-input-from-string
    (##call-with-output-string
      (lambda (port) (##display-exception e port)))
    ##read-line))

(define (os-unimplemented-exception-string e)
  (and (os-exception? e)
       (let ((err-string (##os-err-code->string (os-exception-code e))))
         (and (string=? err-string "Unimplemented operation")
              err-string))))

(define (exit0-when-unimplemented-operation-os-exception thunk)
  (with-exception-catcher
   (lambda (e)
     (if (os-unimplemented-exception-string e)
         (exit 0)
         (raise e)))
   thunk))

;;;============================================================================
