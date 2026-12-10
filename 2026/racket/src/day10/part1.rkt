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

(define (get-valid-neighbour region-map pos)
  (match-define (cons i j) pos)
  (define candidates (list (cons (add1 i) j) (cons i (add1 j)) (cons (sub1 i) j) (cons i (sub1 j))))
  (filter (λ (candidate) (not (char=? (hash-ref region-map candidate #\#) #\#))) candidates))

(define (dijkstra region-map start goal)
  (define pq (make-heap (λ (a b) (<= (cdr a) (cdr b)))))
  (heap-add! pq (cons start 0))

  (define (search distances)
    (cond
      [(zero? (heap-count pq)) #f]

      [else
       (define current (heap-min pq))
       (heap-remove-min! pq)
       (define node (car current))
       (define cost (cdr current))

       (cond
         [(< (hash-ref distances node +inf.0) cost) (search distances)]

         [(equal? node goal) cost]

         [else
          (define neighbours (get-valid-neighbour region-map node))
          (define new-distances
            (for/fold ([dists distances]) ([n neighbours])
              (define new-cost (add1 cost))
              (cond
                [(< new-cost (hash-ref dists n +inf.0))
                 (heap-add! pq (cons n new-cost))
                 (hash-set dists n new-cost)]
                [else dists])))
          (search new-distances)])]))
  (search (hash)))

(for/product ([region regions])
             (define routes (car region))
             (define region-map (cdr region))
             (for/sum ([route routes]) (dijkstra region-map (first route) (second route))))
