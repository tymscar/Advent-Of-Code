#lang racket

(define input
  (for*/fold ([acc (hash)])
             ([relationship (for/list ([line (file->lines "input.txt")])
                              (string-split line "-"))]
              [neighbour (string-split (second relationship) ",")])
    (define light (first relationship))
    (hash-set* acc
               light
               (set-add (hash-ref acc light (set)) neighbour)
               neighbour
               (set-add (hash-ref acc neighbour (set)) light))))

(define corners (filter (λ (light) (= (set-count (hash-ref input light)) 2)) (hash-keys input)))

(define (manhattan from to)
  (define (bfs visited to-visit destination)
    (cond
      [(set-member? to-visit destination) 0]
      [else
       (define-values (new-visited new-to-visit)
         (for/fold ([new-visited visited]
                    [new-to-visit (set)])
                   ([candidate to-visit])
           (values (set-add new-visited candidate)
                   (set-union new-to-visit (hash-ref input candidate)))))
       (+ 1 (bfs new-visited (set-subtract new-to-visit new-visited) destination))]))
  (bfs (set) (set from) to))

(define first-corner (first corners))
(define second-corner
  (car (second (sort (for/list ([corner corners])
                       (cons corner (manhattan first-corner corner)))
                     <
                     #:key cdr))))

(define distances-first-corner
  (for/hash ([light (hash-keys input)])
    (values light (manhattan first-corner light))))
(define distances-second-corner
  (for/hash ([light (hash-keys input)])
    (values light (manhattan second-corner light))))
(define map-width (hash-ref distances-first-corner second-corner))

(define my-coords
  (for/hash ([light (hash-keys input)])
    (define d1 (hash-ref distances-first-corner light))
    (define d2 (hash-ref distances-second-corner light))
    (define x (/ (+ (- d1 d2) map-width) 2))
    (define y (- d1 x))
    (values light (cons x y))))

(define light-1-real-pos (cons 47 30))
(define light-1-my-pos (hash-ref my-coords "1"))
(define light-2-real-pos (cons 29 59))
(define light-2-my-pos (hash-ref my-coords "2"))
(define light-3-real-pos (cons 56 35))
(define light-3-my-pos (hash-ref my-coords "3"))

(define light-2-real-offset
  (cons (- (car light-2-real-pos) (car light-1-real-pos))
        (- (cdr light-2-real-pos) (cdr light-1-real-pos))))
(define light-2-my-offset
  (cons (- (car light-2-my-pos) (car light-1-my-pos)) (- (cdr light-2-my-pos) (cdr light-1-my-pos))))
(define light-3-real-offset
  (cons (- (car light-3-real-pos) (car light-1-real-pos))
        (- (cdr light-3-real-pos) (cdr light-1-real-pos))))
(define light-3-my-offset
  (cons (- (car light-3-my-pos) (car light-1-my-pos)) (- (cdr light-3-my-pos) (cdr light-1-my-pos))))

(define candidate-rotations
  (list (match-lambda [(cons dx dy) (cons dx     dy)])
        (match-lambda [(cons dx dy) (cons (- dy) dx)])
        (match-lambda [(cons dx dy) (cons (- dx) (- dy))])
        (match-lambda [(cons dx dy) (cons dy     (- dx))])
        (match-lambda [(cons dx dy) (cons (- dx) dy)])
        (match-lambda [(cons dx dy) (cons dy     dx)])
        (match-lambda [(cons dx dy) (cons dx     (- dy))])
        (match-lambda [(cons dx dy) (cons (- dy) (- dx))])))

(define correct-mapping
  (findf (λ (rotation)
           (and (equal? (rotation light-2-my-offset) light-2-real-offset)
                (equal? (rotation light-3-my-offset) light-3-real-offset)))
         candidate-rotations))

(define magic-light-my-pos (hash-ref my-coords "2026"))
(define magic-light-my-offset
  (cons (- (car magic-light-my-pos) (car light-1-my-pos))
        (- (cdr magic-light-my-pos) (cdr light-1-my-pos))))
(define magic-light-real-offset (correct-mapping magic-light-my-offset))
(define magic-light-real-position
  (cons (+ (car light-1-real-pos) (car magic-light-real-offset))
        (+ (cdr light-1-real-pos) (cdr magic-light-real-offset))))

(format "~a,~a" (car magic-light-real-position) (cdr magic-light-real-position))
