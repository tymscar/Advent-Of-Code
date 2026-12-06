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

(define (get-middle grid)
  (define lights (hash-keys grid))
  (cond
    [(= (length lights) 0) lights]
    [(= (length lights) 1) (first lights)]
    [else
     (define to-remove (filter (λ (light) (< (set-count (hash-ref grid light)) 4)) lights))
     (define to-update
       (filter (λ (light)
                 (for/or ([candidate to-remove])
                   (set-member? (hash-ref grid light) candidate)))
               lights))
     (define updated-grid
       (for/fold ([acc grid]) ([candidate to-update])
         (hash-set acc
                   candidate
                   (set-subtract (hash-ref acc candidate (set)) (list->set to-remove)))))
     (define purged-grid
       (for/fold ([acc updated-grid]) ([candidate to-remove])
         (hash-remove acc candidate)))
     (get-middle purged-grid)]))

(string->number (get-middle input))
