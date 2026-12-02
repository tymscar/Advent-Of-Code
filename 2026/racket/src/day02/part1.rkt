#lang racket

(define input (string-trim (file->string "input.txt")))

(define directions
  (for/list ([dir (in-string input)])
    (case dir
      [(#\r) 6]
      [(#\o) 7]
      [(#\y) 8]
      [(#\g) 9]
      [(#\b) 10]
      [(#\v) 11])))

(define (distance from to)
  (case (= (- to from) 6)
    [(#t) 6]
    [else (modulo (- to from) 6)]))

(for/fold ([position 0]
           [total_distance 0]
           #:result total_distance)
          ([instruction directions])
  (define curr_distance (distance position instruction))
  (values (modulo (+ position curr_distance) 6) (+ total_distance curr_distance)))
