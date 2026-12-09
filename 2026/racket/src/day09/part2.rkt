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

(define (get-valid-without-loops board pos)
  (for/list ([shape (in-hash-keys shapes)]
             #:when (for/and ([dir '(up down left right)])
                      (connection-ok? shape dir (hash-ref board (step pos dir) #\#)))
             #:unless (bad-loop? (hash-set board pos shape) pos))
    shape))

(define (get-neighbours pos)
  (for/list ([dir '(up down left right)])
    (step pos dir)))

(define total-traces (for/sum ([ch (in-hash-values input)]) (if (char=? ch #\#) 0 1)))

(define (bad-loop? board start)
  (define first-dir (set-first (hash-ref shapes (hash-ref board start))))
  (let loop ([pos (step start first-dir)]
             [came-from (opposite first-dir)]
             [count 1])
    (cond
      [(equal? pos start) (< count total-traces)]
      [else
       (define dirs (hash-ref shapes (hash-ref board pos #\#) #f))
       (cond
         [(not dirs) #f]
         [else
          (define next-dir (set-first (set-remove dirs came-from)))
          (loop (step pos next-dir) (opposite next-dir) (add1 count))])])))

(define (repair-board board-to-repair [start-todo (hash-keys board-to-repair)])
  (let loop ([board board-to-repair]
             [todo start-todo])
    (cond
      [(empty? todo) board]
      [else
       (define pos (first todo))
       (define rest-todo (rest todo))
       (if (char=? (hash-ref board pos #\#) #\.)
           (let ([new-shapes (get-valid-without-loops board pos)])
             (cond
               [(empty? new-shapes) #f]
               [(empty? (rest new-shapes))
                (loop (hash-set board pos (first new-shapes))
                      (append (get-neighbours pos) rest-todo))]
               [else (loop board rest-todo)]))
           (loop board rest-todo))])))

(define (get-board-price board)
  (for/sum ([pos (hash-keys board)])
           (define factor (+ 1 (car pos) (* 1000 (cdr pos))))
           (* factor (get-shape-price (hash-ref board pos)))))

(define (single-loop? board)
  (define start
    (for/first ([(pos ch) (in-hash board)]
                #:when (hash-has-key? shapes ch))
      pos))
  (not (bad-loop? board start)))

(define (solve board candidates)
  (define remaining (dropf candidates (λ (p) (not (char=? (hash-ref board p) #\.)))))
  (cond
    [(empty? remaining) board]
    [else
     (define pos (first remaining))
     (for/or ([shape (get-valid-without-loops board pos)])
       (define next (repair-board (hash-set board pos shape) (get-neighbours pos)))
       (and next (solve next (rest remaining))))]))

(define start-board (repair-board input))
(define guess-candidates
  (sort (for/list ([(pos ch) (in-hash start-board)]
                   #:when (char=? ch #\.))
          pos)
        (λ (a b) (or (< (car a) (car b)) (and (= (car a) (car b)) (< (cdr a) (cdr b)))))))

(get-board-price (solve start-board guess-candidates))
