#lang racket

(define input
  (for*/hash ([(line i) (in-indexed (file->lines "input.txt"))]
              [(ch j) (in-indexed line)])
    (values (cons i j) ch)))

(define shapes
  (hash #\|
        (set 'up 'down)
        #\-
        (set 'left 'right)
        #\F
        (set 'down 'right)
        #\7
        (set 'down 'left)
        #\L
        (set 'up 'right)
        #\J
        (set 'up 'left)))

(define (get-shape-price shape)
  (match shape
    [#\| 2]
    [#\- 3]
    [#\F 5]
    [#\7 7]
    [#\L 11]
    [#\J 13]
    [else 0]))

(define (step pos dir)
  (match-define (cons i j) pos)
  (match dir
    ['up (cons (- i 1) j)]
    ['down (cons (+ i 1) j)]
    ['left (cons i (- j 1))]
    ['right (cons i (+ j 1))]))

(define (opposite dir)
  (match dir
    ['up 'down]
    ['down 'up]
    ['left 'right]
    ['right 'left]))

(define (connects? ch dir)
  (set-member? (hash-ref shapes ch (set)) dir))

(define (connection-ok? current dir neighbour)
  (define current-points-dir (connects? current dir))
  (define neighbour-points-dir (connects? neighbour (opposite dir)))
  (cond
    [(char=? neighbour #\.) #t]
    [else (eq? current-points-dir neighbour-points-dir)]))

(define (get-valid board pos)
  (for/fold ([possible (list->set (hash-keys shapes))]) ([dir '(up down left right)])
    (define neighbour (hash-ref board (step pos dir) #\#))
    (for/set ([s possible]
              #:when (connection-ok? s dir neighbour))
      s)))

(define repaired-board
  (let loop ([board input])
    (define new-board
      (for/hash ([pos (hash-keys board)])
        (define curr-shape (hash-ref board pos))
        (values pos
                (if (char=? curr-shape #\.)
                    (let ([new-shapes (get-valid board pos)])
                      (if (= (set-count new-shapes) 1)
                          (set-first new-shapes)
                          #\.))
                    curr-shape))))
    (if (equal? board new-board)
        board
        (loop new-board))))

(define (get-board-price board)
  (for/sum ([pos (hash-keys board)])
           (define factor (+ 1 (car pos) (* 1000 (cdr pos))))
           (* factor (get-shape-price (hash-ref board pos)))))

(get-board-price repaired-board)
