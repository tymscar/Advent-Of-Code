#lang racket

(define instructions
  (for/hash ([line (file->lines "input.txt")])
    (match line
      [(pregexp #px"^([A-Z]+) is at (-?\\d+),(-?\\d+)$" (list _ name x y))
       (values name (list 'at (string->number x) (string->number y)))]
      [(pregexp #px"^([A-Z]+) is ([+-]\\d+),([+-]\\d+) from ([A-Z]+)$" (list _ name dx dy other))
       (values name (list 'offset (string->number dx) (string->number dy) other))]
      [(pregexp #px"^([A-Z]+) is between ([A-Z]+) and ([A-Z]+)$" (list _ name a b))
       (values name (list 'between a b))])))

(define (find-pos location)
  (match (hash-ref instructions location)
    [(list 'at a b) (list a b)]
    [(list 'offset a b from)
     (define from-pos (find-pos from))
     (list (+ a (first from-pos)) (+ b (second from-pos)))]
    [(list 'between loca locb)
     (define loca-pos (find-pos loca))
     (define locb-pos (find-pos locb))
     (define x (/ (+ (first loca-pos) (first locb-pos)) 2))
     (define y (/ (+ (second loca-pos) (second locb-pos)) 2))
     (list x y)]))

(define shovel-pos (find-pos "SHOVEL"))

(format "~a,~a" (first shovel-pos) (second shovel-pos))
