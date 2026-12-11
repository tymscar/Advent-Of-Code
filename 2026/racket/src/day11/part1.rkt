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

(define (apply-instruction instruction accumulator)
  (match instruction
    [(list 'add val) (+ val accumulator)]
    [(list 'sub val) (- val accumulator)]))

(for/fold ([acc 2026]) ([inst instructions])
  (match inst
    [(list instruction conditional)
     (match conditional
       [(list 'gt val)
        (if (> acc val)
            (apply-instruction instruction acc)
            acc)]
       [(list 'lt val)
        (if (< acc val)
            (apply-instruction instruction acc)
            acc)])]
    [(list instruction) (apply-instruction instruction acc)]))
