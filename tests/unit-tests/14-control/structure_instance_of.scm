(include "#.scm")

(define-type base extender: define-type-of-base x)
(define-type-of-base middle extender: define-type-of-middle y)
(define-type-of-middle leaf z)
(define-type other extender: define-type-of-other x)

(define objs
  (list (make-base 1) (make-middle 1 2) (make-leaf 1 2 3) (make-other 1)))

(test-equal '(#t #t #t #f) (map base? objs))
(test-equal '(#f #t #t #f) (map middle? objs))
(test-equal '(#f #f #t #f) (map leaf? objs))
(test-equal '(#f #f #f #t) (map other? objs))

;; a type is an instance of the type of types

(test-eq #t (##structure-instance-of?
             (##structure-type (make-leaf 1 2 3))
             (##type-id ##type-type)))

;; objects that aren't structures

(for-each
 (lambda (obj)
   (test-eq #f (base? obj))
   (test-eq #f (##structure-instance-of? obj 'base)))
 (list 0 1.5 #f #t '() 'base "base" #\a (list 1) (vector 1) (box 1) car (void)))

;; as a condition, and as the argument of a procedure that isn't inlined

(define (f obj) (if (base? obj) (base-x obj) 'no))

(test-equal '(1 1 1 no) (map f objs))
(test-equal '(#t #t #t #f)
            (map (lambda (obj)
                   (##apply ##structure-instance-of?
                            (list obj (##type-id (##structure-type (car objs))))))
                 objs))
