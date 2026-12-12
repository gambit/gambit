(include "#.scm")

(define left (list->table '((a . 1) (b . #f))))
(define right (list->table '((b . 2) (c . 3))))

;; A stored false value is still an existing binding.
(test-equal
 '(1 #f 3)
 (let ((merged (table-merge left right)))
   (list (table-ref merged 'a)
         (table-ref merged 'b)
         (table-ref merged 'c))))
(test-eqv 2 (table-ref (table-merge left right #t) 'b))
(test-eqv 2 (table-length left))
(test-eqv 2 (table-length right))
(test-eq #f (table-ref left 'b))
(test-eq 'absent (table-ref left 'c 'absent))

(let ((t (table-copy left)))
  (test-eq t (table-merge! t right))
  (test-eq #f (table-ref t 'b))
  (test-eq t (table-merge! t right #t))
  (test-eqv 2 (table-ref t 'b))
  (test-eqv 3 (table-length t))
  (test-eq (void) (table-set! t 'a))
  (test-eq (void) (table-set! t 'a))
  (test-eqv 2 (table-length t))
  (test-eqv 1 (table-ref left 'a)))

;; Check iteration independently of the order in which keys are visited.
(test-equal
 '(1 2 3)
 (let ((seen '()))
   (table-for-each (lambda (k v) (set! seen (cons v seen)))
                   (table-merge left right #t))
   (list-sort < seen)))
(test-equal '() (table->list (make-table)))
(test-equal
 '((key . new))
 (let ((copy (table-copy (make-table test: equal?))))
   (table-set! copy (string->symbol "key") 'first)
   (table-set! copy 'key 'new)
   (table->list copy)))
(test-error type-exception? (table-merge #f right))
(test-error type-exception? (table-merge! left '()))
(test-error type-exception? (table-copy 0))
(test-error type-exception? (table->list #f))
