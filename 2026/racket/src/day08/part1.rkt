#lang racket

(match-define-values (seed start len)
  (match (file->string "input.txt")
    [(pregexp #px"Seed: ([a-z]+)\\s+Password start: (\\d+)\\s+Password length: (\\d+)"
              (list _ seed start len))
     (values seed (string->number start) (string->number len))]))

(define (string-reverse str)
  (list->string (reverse (string->list str))))

(define full-string
  (let loop ([password seed]
             [step 0])
    (if (> (string-length password) (+ start len))
        password
        (loop (string-append password (string-reverse (substring password step (+ step step 1))))
              (+ step 1)))))

(substring full-string (- start 1) (+ (- start 1) len))
