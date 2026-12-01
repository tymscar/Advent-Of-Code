#lang racket

(define input (map string->number (file->lines "input.txt")))

(define counts
  (for/fold ([acc (hash)])
            ([line input])
    (hash-update acc line add1 0)))

(define top3
  (take (sort (hash->list counts) < #:key cdr) 3))

(apply * (map car top3))
