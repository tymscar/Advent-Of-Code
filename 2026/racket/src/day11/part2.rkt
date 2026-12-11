#lang racket

(define (parse-instruction instruction)
  (define split (string-split instruction))
  (if (string=? (fourth split) "+")
      (list 'add (string->number (fifth split)))
      (list 'sub (string->number (third split)))))

(define (parse-conditional conditional)
  (define split (string-split conditional))
  (if (string=? (second split) ">")
      (list 'gt (string->number (third split)))
      (list 'lt (string->number (third split)))))

(define instructions
  (for/list ([line (file->lines "input.txt")])
    (match (string-split line " if ")
      [(list instruction conditional)
       (list (parse-instruction instruction) (parse-conditional conditional))]
      [(list instruction) (list (parse-instruction instruction))])))

(define (apply-instruction instruction ranges)
  (for/list ([range ranges])
    (match-define (list lo hi count) range)
    (match instruction
      [(list 'add val) (list (+ lo val) (+ hi val) count)]
      [(list 'sub val) (list (- val hi) (- val lo) count)])))

(define (non-empty ranges)
  (filter (λ (range) (<= (first range) (second range))) ranges))

(define (passing conditional ranges)
  (non-empty (for/list ([range ranges])
               (match-define (list lo hi count) range)
               (match conditional
                 [(list 'gt val) (list (max lo (add1 val)) hi count)]
                 [(list 'lt val) (list lo (min hi (sub1 val)) count)]))))

(define (failing conditional ranges)
  (non-empty (for/list ([range ranges])
               (match-define (list lo hi count) range)
               (match conditional
                 [(list 'gt val) (list lo (min hi val) count)]
                 [(list 'lt val) (list (max lo val) hi count)]))))

(define (count-at ranges pos)
  (for/sum ([range ranges] #:when (<= (first range) pos (second range))) (third range)))

(define (merge-ranges ranges)
  (define cuts
    (sort (remove-duplicates (append (map first ranges)
                                     (map (λ (range) (add1 (second range))) ranges)))
          <))

  (define stretches
    (for/list ([start cuts]
               [end (rest cuts)])
      (list start (sub1 end) (count-at ranges start))))

  (filter (λ (range) (positive? (third range))) stretches))

(define final-ranges
  (for/fold ([ranges (list (list -inf.0 +inf.0 1))]) ([inst instructions])
    (match inst
      [(list instruction conditional)
       (merge-ranges (append (apply-instruction instruction (passing conditional ranges))
                             (failing conditional ranges)))]
      [(list instruction) (apply-instruction instruction ranges)])))

(count-at final-ranges 2026)
