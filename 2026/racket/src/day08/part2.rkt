#lang racket

(match-define-values (seed start len)
  (match (file->string "input.txt")
    [(pregexp #px"Seed: ([a-z]+)\\s+Password start: (\\d+)\\s+Password length: (\\d+)"
              (list _ seed start len))
     (values seed (string->number start) (string->number len))]))

(define (which-step-generated index)
  (let loop ([step 0])
    (if (> (+ (/ (* step (+ step 1)) 2) (string-length seed)) index)
        step
        (loop (+ step 1)))))

(define (get-original-address of)
  (define at-step (which-step-generated of))
  (cond
    [(zero? at-step) of]
    [else
     (define block-start (+ (string-length seed) (/ (* (- at-step 1) at-step) 2)))
     (define offset-in-block (- of block-start))
     (define origin-end (- (* 2 at-step) 2))
     (define new-address (- origin-end offset-in-block))
     (get-original-address new-address)]))

(define (get-password at pass-len)
  (string-join (for/list ([i pass-len])
                 (define where (get-original-address (+ (- at 1) i)))
                 (substring seed where (+ where 1)))
               ""))

(get-password (+ 100000000000000 start) len)
