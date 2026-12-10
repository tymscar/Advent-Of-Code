#lang racket
(require data/heap)

(define regions
  (map (λ (input)
         (define region-map
           (for*/hash ([(line i) (in-indexed (string-split input))]
                       [(ch j) (in-indexed line)])
             (values (cons i j) ch)))
         (define shelters
           (sort (filter (λ (pos) (char=? (hash-ref region-map pos) #\S)) (hash-keys region-map))
                 #:key cdr
                 <))
         (define robots
           (sort (filter (λ (pos) (char=? (hash-ref region-map pos) #\@)) (hash-keys region-map))
                 #:key cdr
                 <))
         (cons (for/list ([r robots]
                          [s shelters])
                 (list r s))
               region-map))
       (string-split (file->string "input.txt") "\n\n")))

(define (move region-map pos dir)
  (match-define (cons i j) pos)
  (define candidate
    (match dir
      ['up (cons (sub1 i) j)]
      ['down (cons (add1 i) j)]
      ['left (cons i (sub1 j))]
      ['right (cons i (add1 j))]))
  (if (char=? (hash-ref region-map candidate #\#) #\#) pos candidate))

(define (get-valid-neighbour region-map robots)
  (for/list ([dir '(up down left right)])
    (map (λ (robot) (move region-map robot dir)) robots)))

(define (distances-from region-map start)
  (let loop ([frontier (set start)]
             [distances (hash start 0)]
             [distance 1])
    (define reached
      (for*/set ([pos frontier]
                 [dir '(up down left right)])
        (move region-map pos dir)))
    (define next
      (for/set ([pos reached]
                #:unless (hash-has-key? distances pos))
        pos))
    (if (set-empty? next)
        distances
        (loop next
              (for/fold ([new-distances distances]) ([pos next])
                (hash-set new-distances pos distance))
              (add1 distance)))))

(define (a* region-map start goal)
  (define shelter-distances (map (λ (shelter) (distances-from region-map shelter)) goal))
  (define (heuristic robots)
    (for/fold ([furthest 0])
              ([robot robots]
               [distances shelter-distances])
      (max furthest (hash-ref distances robot))))

  (define pq (make-heap (λ (a b) (<= (third a) (third b)))))
  (heap-add! pq (list start 0 (heuristic start)))

  (define (search distances)
    (cond
      [(zero? (heap-count pq)) #f]

      [else
       (define current (heap-min pq))
       (heap-remove-min! pq)
       (define node (first current))
       (define cost (second current))

       (cond
         [(< (hash-ref distances node +inf.0) cost) (search distances)]

         [(equal? node goal) cost]

         [else
          (define neighbours (get-valid-neighbour region-map node))
          (define new-distances
            (for/fold ([new-distances distances]) ([n neighbours])
              (define new-cost (add1 cost))
              (cond
                [(< new-cost (hash-ref new-distances n +inf.0))
                 (heap-add! pq (list n new-cost (+ new-cost (heuristic n))))
                 (hash-set new-distances n new-cost)]
                [else new-distances])))
          (search new-distances)])]))
  (search (hash)))

(for/product ([region regions])
             (define routes (car region))
             (define region-map (cdr region))
             (a* region-map (map first routes) (map second routes)))
