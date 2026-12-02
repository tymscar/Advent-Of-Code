#lang racket

(define input (string-trim (file->string "input.txt")))

(define counts (for/fold ([acc (hash)])
            ([dir (in-string input)])
    (hash-update acc dir add1 0)))

(define ordered-input (for/fold ([acc (list)])
            ([instruction '(#\r #\v #\b #\g #\y #\o)])
    (append acc (make-list (hash-ref counts instruction 0) instruction))))

(define directions
  (for/list ([dir ordered-input])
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
