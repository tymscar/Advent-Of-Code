#lang racket

(define input (string-split (string-trim (file->string "input.txt"))))

(define (valid-colour? coloura colourb)
  (cond
    [(equal? coloura #\?) #t]
    [(equal? colourb #\?) #t]
    [(equal? coloura colourb) #t]
    [else #f]))

(define (is-valid-barcode? barcode len total_length)
  (for/fold ([acc (string->list barcode)]
             [valid #t]
             #:result valid)
            ([i total_length])
    #:break (not valid)
    (define curr-colour (list-ref acc i))
    (cond
      [(not (valid-colour? curr-colour (list-ref acc (modulo i len)))) (values acc #f)]
      [(equal? curr-colour #\?) (values acc #t)]
      [else (values (list-set acc (modulo i len) curr-colour) #t)])))

(define (get-min-ans barcode)
  (define colour-set (list->set (string->list barcode)))
  (max 1
       (if (set-member? colour-set #\?)
           (- (set-count colour-set) 1)
           (set-count colour-set))))

(for/sum ([barcode input])
         (define min-ans (get-min-ans barcode))
         (define max-ans (length (string->list barcode)))
         (for/first ([i (in-range min-ans (+ 1 max-ans))]
                     #:when (is-valid-barcode? barcode i max-ans))
           i))
