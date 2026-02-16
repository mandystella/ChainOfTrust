;; ChainOfTrust - On-Chain Reputation System
;; A decentralized reputation platform built on Stacks blockchain

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u100))
(define-constant err-invalid-rating (err u101))
(define-constant err-self-review (err u102))
(define-constant err-already-reviewed (err u103))
(define-constant err-review-not-found (err u104))
(define-constant err-invalid-category (err u105))

;; Minimum and maximum rating values
(define-constant min-rating u1)
(define-constant max-rating u5)

;; Review categories
(define-constant category-service u1)
(define-constant category-trade u2)
(define-constant category-collaboration u3)
(define-constant category-general u4)

;; Data Variables
(define-data-var review-counter uint u0)

;; Data Maps
;; Store individual reviews
(define-map reviews
    uint
    {
        reviewer: principal,
        reviewee: principal,
        rating: uint,
        category: uint,
        comment: (string-utf8 500),
        timestamp: uint
    }
)

;; Track reviews given by a user to another user in a specific category
;; This prevents duplicate reviews in the same category
(define-map user-review-tracker
    {reviewer: principal, reviewee: principal, category: uint}
    uint ;; review-id
)

;; Store aggregated reputation data for each user
(define-map user-reputation
    principal
    {
        total-reviews: uint,
        total-rating-sum: uint,
        service-reviews: uint,
        trade-reviews: uint,
        collaboration-reviews: uint,
        general-reviews: uint
    }
)

;; Read-only functions

;; Get review by ID
(define-read-only (get-review (review-id uint))
    (map-get? reviews review-id)
)

;; Get user reputation data
(define-read-only (get-user-reputation (user principal))
    (default-to
        {
            total-reviews: u0,
            total-rating-sum: u0,
            service-reviews: u0,
            trade-reviews: u0,
            collaboration-reviews: u0,
            general-reviews: u0
        }
        (map-get? user-reputation user)
    )
)

;; Calculate average rating for a user (returns rating * 100 for precision)
(define-read-only (get-average-rating (user principal))
    (let
        (
            (rep-data (get-user-reputation user))
            (total-reviews (get total-reviews rep-data))
            (total-rating (get total-rating-sum rep-data))
        )
        (if (is-eq total-reviews u0)
            u0
            ;; Multiply by 100 to preserve 2 decimal places
            ;; Example: 450 means 4.50 stars
            (/ (* total-rating u100) total-reviews)
        )
    )
)

;; Get reputation score (0-1000 based on reviews and ratings)
(define-read-only (get-reputation-score (user principal))
    (let
        (
            (rep-data (get-user-reputation user))
            (total-reviews (get total-reviews rep-data))
            (avg-rating (get-average-rating user))
        )
        ;; Score = (average-rating * number-of-reviews) with a cap
        ;; This rewards both quality and quantity
        (if (is-eq total-reviews u0)
            u0
            (let
                (
                    (base-score (/ (* avg-rating total-reviews) u10))
                )
                ;; Cap at 1000
                (if (> base-score u1000)
                    u1000
                    base-score
                )
            )
        )
    )
)

;; Check if a user has already reviewed another user in a category
(define-read-only (has-reviewed (reviewer principal) (reviewee principal) (category uint))
    (is-some (map-get? user-review-tracker {reviewer: reviewer, reviewee: reviewee, category: category}))
)

;; Get total number of reviews in the system
(define-read-only (get-total-reviews)
    (var-get review-counter)
)

;; Private functions

;; Validate rating is within range
(define-private (is-valid-rating (rating uint))
    (and (>= rating min-rating) (<= rating max-rating))
)

;; Validate category
(define-private (is-valid-category (category uint))
    (or 
        (is-eq category category-service)
        (or (is-eq category category-trade)
            (or (is-eq category category-collaboration)
                (is-eq category category-general)
            )
        )
    )
)

;; Update user reputation after a new review
(define-private (update-reputation (reviewee principal) (rating uint) (category uint))
    (let
        (
            (current-rep (get-user-reputation reviewee))
            (new-total-reviews (+ (get total-reviews current-rep) u1))
            (new-total-rating (+ (get total-rating-sum current-rep) rating))
            (new-service-reviews (if (is-eq category category-service) 
                (+ (get service-reviews current-rep) u1) 
                (get service-reviews current-rep)))
            (new-trade-reviews (if (is-eq category category-trade) 
                (+ (get trade-reviews current-rep) u1) 
                (get trade-reviews current-rep)))
            (new-collaboration-reviews (if (is-eq category category-collaboration) 
                (+ (get collaboration-reviews current-rep) u1) 
                (get collaboration-reviews current-rep)))
            (new-general-reviews (if (is-eq category category-general) 
                (+ (get general-reviews current-rep) u1) 
                (get general-reviews current-rep)))
        )
        (map-set user-reputation reviewee
            {
                total-reviews: new-total-reviews,
                total-rating-sum: new-total-rating,
                service-reviews: new-service-reviews,
                trade-reviews: new-trade-reviews,
                collaboration-reviews: new-collaboration-reviews,
                general-reviews: new-general-reviews
            }
        )
    )
)

;; Public functions

;; Submit a review
(define-public (submit-review 
    (reviewee principal) 
    (rating uint) 
    (category uint) 
    (comment (string-utf8 500)))
    (let
        (
            (reviewer tx-sender)
            (review-id (+ (var-get review-counter) u1))
            (block-height block-height)
        )
        ;; Validations
        (asserts! (not (is-eq reviewer reviewee)) err-self-review)
        (asserts! (is-valid-rating rating) err-invalid-rating)
        (asserts! (is-valid-category category) err-invalid-category)
        (asserts! (not (has-reviewed reviewer reviewee category)) err-already-reviewed)
        
        ;; Store the review
        (map-set reviews review-id
            {
                reviewer: reviewer,
                reviewee: reviewee,
                rating: rating,
                category: category,
                comment: comment,
                timestamp: block-height
            }
        )
        
        ;; Track that this review was made
        (map-set user-review-tracker 
            {reviewer: reviewer, reviewee: reviewee, category: category}
            review-id
        )
        
        ;; Update reputation
        (update-reputation reviewee rating category)
        
        ;; Increment counter
        (var-set review-counter review-id)
        
        (ok review-id)
    )
)

;; Helper function to get category name (for off-chain use)
(define-read-only (get-category-name (category uint))
    (if (is-eq category category-service)
        "Service"
        (if (is-eq category category-trade)
            "Trade"
            (if (is-eq category category-collaboration)
                "Collaboration"
                (if (is-eq category category-general)
                    "General"
                    "Unknown"
                )
            )
        )
    )
)