;; title: freelance_illustrator_registry
;; version: 1.0.0
;; summary: Smart contract for Freelance Illustrator Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-ALREADY-EXISTS u409)
(define-constant ERR-INVALID-INPUT u400)

(define-map illustrators
  { address: principal }
  {
    name: (string-ascii 100),
    portfolio-url: (string-ascii 200),
    hourly-rate: uint,
    rating: uint,
    total-projects: uint,
    is-active: bool,
    joined-at: uint
  }
)

(define-map portfolio-items
  { illustrator: principal, item-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 300),
    image-hash: (string-ascii 100),
    created-at: uint
  }
)

(define-map project-reviews
  { illustrator: principal, reviewer: principal }
  {
    rating: uint,
    comment: (string-ascii 300),
    reviewed-at: uint
  }
)

(define-data-var portfolio-counter uint u0)

(define-public (register-illustrator (name (string-ascii 100)) (portfolio-url (string-ascii 200)) (hourly-rate uint))
  (let ((caller tx-sender))
    (if (is-some (map-get? illustrators { address: caller }))
      (err ERR-ALREADY-EXISTS)
      (begin
        (map-set illustrators
          { address: caller }
          {
            name: name,
            portfolio-url: portfolio-url,
            hourly-rate: hourly-rate,
            rating: u0,
            total-projects: u0,
            is-active: true,
            joined-at: burn-block-height
          }
        )
        (ok true)
      )
    )
  )
)

(define-public (update-hourly-rate (new-rate uint))
  (let ((caller tx-sender))
    (if (is-none (map-get? illustrators { address: caller }))
      (err ERR-NOT-FOUND)
      (let ((illustrator (unwrap! (map-get? illustrators { address: caller }) (err ERR-NOT-FOUND))))
        (map-set illustrators
          { address: caller }
          (merge illustrator { hourly-rate: new-rate })
        )
        (ok true)
      )
    )
  )
)

(define-public (add-portfolio-item (title (string-ascii 100)) (description (string-ascii 300)) (image-hash (string-ascii 100)))
  (let ((caller tx-sender) (item-id (var-get portfolio-counter)))
    (if (is-none (map-get? illustrators { address: caller }))
      (err ERR-NOT-FOUND)
      (begin
        (map-set portfolio-items
          { illustrator: caller, item-id: item-id }
          {
            title: title,
            description: description,
            image-hash: image-hash,
            created-at: burn-block-height
          }
        )
        (var-set portfolio-counter (+ item-id u1))
        (ok item-id)
      )
    )
  )
)

(define-public (submit-review (illustrator principal) (rating uint) (comment (string-ascii 300)))
  (let ((caller tx-sender))
    (if (or (> rating u5) (< rating u1))
      (err ERR-INVALID-INPUT)
      (if (is-none (map-get? illustrators { address: illustrator }))
        (err ERR-NOT-FOUND)
        (begin
          (map-set project-reviews
            { illustrator: illustrator, reviewer: caller }
            {
              rating: rating,
              comment: comment,
              reviewed-at: burn-block-height
            }
          )
          (ok true)
        )
      )
    )
  )
)

(define-public (deactivate-profile)
  (let ((caller tx-sender))
    (if (is-none (map-get? illustrators { address: caller }))
      (err ERR-NOT-FOUND)
      (let ((illustrator (unwrap! (map-get? illustrators { address: caller }) (err ERR-NOT-FOUND))))
        (map-set illustrators
          { address: caller }
          (merge illustrator { is-active: false })
        )
        (ok true)
      )
    )
  )
)

(define-read-only (get-illustrator (address principal))
  (map-get? illustrators { address: address })
)

(define-read-only (get-portfolio-item (illustrator principal) (item-id uint))
  (map-get? portfolio-items { illustrator: illustrator, item-id: item-id })
)

(define-read-only (get-review (illustrator principal) (reviewer principal))
  (map-get? project-reviews { illustrator: illustrator, reviewer: reviewer })
)
