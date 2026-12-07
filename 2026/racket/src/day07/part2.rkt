#lang racket

(define instructions
  (for/list ([line (file->lines "input.txt")])
    (match line
      [(pregexp #px"^([A-Z]+) is at (-?\\d+),(-?\\d+)$" (list _ name x y))
       (list 'at name (string->number x) (string->number y))]
      [(pregexp #px"^([A-Z]+) is ([+-]\\d+),([+-]\\d+) from ([A-Z]+)$" (list _ name dx dy other))
       (list 'offset name (string->number dx) (string->number dy) other)]
      [(pregexp #px"^([A-Z]+) is between ([A-Z]+) and ([A-Z]+)$" (list _ name a b))
       (list 'between name a b)])))

(define (scale equation by)
  (define new-num (cons (* (cadr equation) by) (* (cddr equation) by)))
  (define new-equation
    (for/hash ([(variable coeficient) (car equation)])
      (values variable (* coeficient by))))
  (cons new-equation new-num))

(define (subtract equation by)
  (define new-num (cons (- (cadr equation) (cadr by)) (- (cddr equation) (cddr by))))
  (define new-equation
    (for/fold ([new-equation (hash)])
              ([variable (set-union (hash-keys (car equation)) (hash-keys (car by)))])
      (define new-coeficient (- (hash-ref (car equation) variable 0) (hash-ref (car by) variable 0)))
      (cond
        [(not (= 0 new-coeficient)) (hash-set new-equation variable new-coeficient)]
        [else new-equation])))
  (cons new-equation new-num))

(define (instruction->equation instruction)
  (match instruction
    [(list 'at name x y) (cons (hash name 1) (cons x y))]
    [(list 'offset name dx dy other) (cons (hash name 1 other -1) (cons dx dy))]
    [(list 'between name a b) (cons (hash name 2 a -1 b -1) (cons 0 0))]))

(define (eliminate eq name pivot-eq)
  (define coefficient (hash-ref (car eq) name 0))
  (subtract eq (scale pivot-eq coefficient)))

(define (get-position-of point)
  (for/fold ([owned (hash)]
             #:result (cdr (hash-ref owned point)))
            ([instruction instructions])
    (define eq (instruction->equation instruction))
    (define subject (second instruction))
    (define subtracted-eq
      (for/fold ([subtracted-eq eq]) ([name (hash-keys (car eq))])
        (if (hash-has-key? owned name)
            (eliminate subtracted-eq name (hash-ref owned name))
            subtracted-eq)))
    (cond
      [(zero? (length (hash-keys (car subtracted-eq)))) owned]
      [else
       (define pivot
         (if (hash-has-key? (car subtracted-eq) subject)
             subject
             (first (hash-keys (car subtracted-eq)))))
       (define scaled-eq (scale subtracted-eq (/ 1 (hash-ref (car subtracted-eq) pivot))))
       (define cleaned-owned
         (for/fold ([cleaned-owned owned]) ([owned-eq-name (hash-keys owned)])
           (define owned-eq (hash-ref cleaned-owned owned-eq-name))
           (if (hash-has-key? (car owned-eq) pivot)
               (hash-set cleaned-owned owned-eq-name (eliminate owned-eq pivot scaled-eq))
               cleaned-owned)))
       (hash-set cleaned-owned pivot scaled-eq)])))

(define x-position (get-position-of "X"))

(format "~a,~a" (car x-position) (cdr x-position))
