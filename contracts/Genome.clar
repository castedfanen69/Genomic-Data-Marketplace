;; title: Genome
;; version: 1.0.0
;; summary: Genomic Data Marketplace - Secure platform for genomic data trading
;; description: Smart contract enabling individuals to monetize their genomic data while maintaining privacy and control

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-insufficient-payment (err u104))
(define-constant err-access-expired (err u105))
(define-constant err-invalid-price (err u106))
(define-constant err-self-purchase (err u107))

(define-data-var contract-fee-percent uint u5)
(define-data-var next-data-id uint u1)
(define-data-var next-access-id uint u1)
(define-data-var total-registered-users uint u0)

(define-map users 
    principal 
    {
        registered-at: uint,
        total-earnings: uint,
        data-count: uint,
        reputation: uint
    }
)

(define-map genomic-data
    uint
    {
        owner: principal,
        title: (string-ascii 100),
        description: (string-ascii 500),
        data-hash: (string-ascii 64),
        price: uint,
        access-count: uint,
        listed-at: uint,
        active: bool,
        category: (string-ascii 50)
    }
)

(define-map data-access
    uint
    {
        buyer: principal,
        data-id: uint,
        purchased-at: uint,
        expires-at: uint,
        access-granted: bool,
        research-purpose: (string-ascii 200)
    }
)

(define-map user-permissions
    {owner: principal, accessor: principal}
    {
        granted: bool,
        granted-at: uint
    }
)

(define-map buyer-data-access
    {buyer: principal, data-id: uint}
    uint
)

(define-map reviews
    {data-id: uint, reviewer: principal}
    {
        rating: uint,
        comment: (string-utf8 250),
        timestamp: uint,
        data-owner: principal
    }
)

(define-map review-stats
    {data-id: uint}
    {
        total-rating: uint,
        review-count: uint,
        average-rating: uint
    }
)

(define-map user-reputation
    {user: principal}
    {reputation-score: uint, total-reviews-received: uint}
)

(define-public (register-user)
    (let ((caller tx-sender))
        (match (map-get? users caller)
            user (err err-already-exists)
            (begin
                (map-set users caller {
                    registered-at: stacks-block-height,
                    total-earnings: u0,
                    data-count: u0,
                    reputation: u50
                })
                (var-set total-registered-users (+ (var-get total-registered-users) u1))
                (ok true)
            )
        )
    )
)

(define-public (list-genomic-data (title (string-ascii 100)) (description (string-ascii 500)) (data-hash (string-ascii 64)) (price uint) (category (string-ascii 50)))
    (let (
        (caller tx-sender)
        (data-id (var-get next-data-id))
    )
        (asserts! (> price u0) (err err-invalid-price))
        (match (map-get? users caller)
            user (begin
                (map-set genomic-data data-id {
                    owner: caller,
                    title: title,
                    description: description,
                    data-hash: data-hash,
                    price: price,
                    access-count: u0,
                    listed-at: stacks-block-height,
                    active: true,
                    category: category
                })
                (map-set users caller (merge user {data-count: (+ (get data-count user) u1)}))
                (var-set next-data-id (+ data-id u1))
                (ok data-id)
            )
            (err err-not-found)
        )
    )
)

(define-public (purchase-data-access (data-id uint) (duration-blocks uint) (research-purpose (string-ascii 200)))
    (let (
        (caller tx-sender)
        (access-id (var-get next-access-id))
        (expires-at (+ stacks-block-height duration-blocks))
    )
        (match (map-get? genomic-data data-id)
            data-info 
            (let (
                (data-owner (get owner data-info))
                (data-price (get price data-info))
                (contract-fee (/ (* data-price (var-get contract-fee-percent)) u100))
                (owner-payment (- data-price contract-fee))
            )
                (asserts! (get active data-info) (err err-not-found))
                (asserts! (not (is-eq caller data-owner)) (err err-self-purchase))
                (unwrap! (stx-transfer? data-price caller (as-contract tx-sender)) (err err-insufficient-payment))
                (unwrap! (as-contract (stx-transfer? owner-payment tx-sender data-owner)) (err err-insufficient-payment))
                
                (map-set data-access access-id {
                    buyer: caller,
                    data-id: data-id,
                    purchased-at: stacks-block-height,
                    expires-at: expires-at,
                    access-granted: true,
                    research-purpose: research-purpose
                })
                
                (map-set buyer-data-access {buyer: caller, data-id: data-id} access-id)
                
                (map-set genomic-data data-id (merge data-info {
                    access-count: (+ (get access-count data-info) u1)
                }))
                
                (match (map-get? users data-owner)
                    owner-info (map-set users data-owner (merge owner-info {
                        total-earnings: (+ (get total-earnings owner-info) owner-payment),
                        reputation: (+ (get reputation owner-info) u1)
                    }))
                    false
                )
                (var-set next-access-id (+ access-id u1))
                (ok access-id)
            )
            (err err-not-found)
        )
    )
)

(define-public (grant-direct-permission (accessor principal))
    (ok (map-set user-permissions {owner: tx-sender, accessor: accessor} {
        granted: true,
        granted-at: stacks-block-height
    }))
)

(define-public (revoke-direct-permission (accessor principal))
    (ok (map-set user-permissions {owner: tx-sender, accessor: accessor} {
        granted: false,
        granted-at: stacks-block-height
    }))
)

(define-public (deactivate-data-listing (data-id uint))
    (match (map-get? genomic-data data-id)
        data-info
        (begin
            (asserts! (is-eq tx-sender (get owner data-info)) (err err-unauthorized))
            (ok (map-set genomic-data data-id (merge data-info {active: false})))
        )
        (err err-not-found)
    )
)

(define-public (reactivate-data-listing (data-id uint))
    (match (map-get? genomic-data data-id)
        data-info
        (begin
            (asserts! (is-eq tx-sender (get owner data-info)) (err err-unauthorized))
            (ok (map-set genomic-data data-id (merge data-info {active: true})))
        )
        (err err-not-found)
    )
)

(define-public (update-data-price (data-id uint) (new-price uint))
    (match (map-get? genomic-data data-id)
        data-info
        (begin
            (asserts! (is-eq tx-sender (get owner data-info)) (err err-unauthorized))
            (asserts! (> new-price u0) (err err-invalid-price))
            (ok (map-set genomic-data data-id (merge data-info {price: new-price})))
        )
        (err err-not-found)
    )
)

(define-public (extend-access (access-id uint) (additional-blocks uint))
    (match (map-get? data-access access-id)
        access-info
        (begin
            (asserts! (is-eq tx-sender (get buyer access-info)) (err err-unauthorized))
            (asserts! (get access-granted access-info) (err err-access-expired))
            (let ((new-expires-at (+ (get expires-at access-info) additional-blocks)))
                (ok (map-set data-access access-id (merge access-info {expires-at: new-expires-at})))
            )
        )
        (err err-not-found)
    )
)

(define-public (set-contract-fee (new-fee-percent uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) (err err-owner-only))
        (asserts! (<= new-fee-percent u20) (err err-invalid-price))
        (ok (var-set contract-fee-percent new-fee-percent))
    )
)

(define-public (withdraw-fees (amount uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) (err err-owner-only))
        (unwrap! (as-contract (stx-transfer? amount tx-sender contract-owner)) (err err-insufficient-payment))
        (ok true)
    )
)

(define-public (submit-review (data-id uint) (rating uint) (comment (string-utf8 250)))
    (let
        (
            (caller tx-sender)
            (data-info (unwrap! (map-get? genomic-data data-id) (err u404)))
            (access-rec (map-get? buyer-data-access {buyer: caller, data-id: data-id}))
            (existing-review (map-get? reviews {data-id: data-id, reviewer: caller}))
            (data-owner (get owner data-info))
            (current-stats (default-to {total-rating: u0, review-count: u0, average-rating: u0} (map-get? review-stats {data-id: data-id})))
            (owner-rep (default-to {reputation-score: u0, total-reviews-received: u0} (map-get? user-reputation {user: data-owner})))
        )
        (asserts! (and (>= rating u1) (<= rating u5)) (err u400))
        (asserts! (is-some access-rec) (err u401))
        (asserts! (is-none existing-review) (err u402))
        (asserts! (not (is-eq caller data-owner)) (err u403))
        (map-set reviews {data-id: data-id, reviewer: caller} {rating: rating, comment: comment, timestamp: stacks-block-height, data-owner: data-owner})
        (let
            (
                (new-total (+ (get total-rating current-stats) rating))
                (new-count (+ (get review-count current-stats) u1))
                (new-avg (/ new-total new-count))
            )
            (map-set review-stats {data-id: data-id} {total-rating: new-total, review-count: new-count, average-rating: new-avg})
            (map-set user-reputation {user: data-owner} {reputation-score: (+ (get reputation-score owner-rep) rating), total-reviews-received: (+ (get total-reviews-received owner-rep) u1)})
        )
        (ok true)
    )
)

(define-public (update-review (data-id uint) (new-rating uint) (new-comment (string-utf8 250)))
    (let
        (
            (caller tx-sender)
            (existing-review (unwrap! (map-get? reviews {data-id: data-id, reviewer: caller}) (err u405)))
            (old-rating (get rating existing-review))
            (data-owner (get data-owner existing-review))
            (current-stats (unwrap! (map-get? review-stats {data-id: data-id}) (err u404)))
            (owner-rep (unwrap! (map-get? user-reputation {user: data-owner}) (err u406)))
        )
        (asserts! (and (>= new-rating u1) (<= new-rating u5)) (err u400))
        (map-set reviews {data-id: data-id, reviewer: caller} {rating: new-rating, comment: new-comment, timestamp: stacks-block-height, data-owner: data-owner})
        (let
            (
                (adj-total (+ (- (get total-rating current-stats) old-rating) new-rating))
                (new-avg (/ adj-total (get review-count current-stats)))
            )
            (map-set review-stats {data-id: data-id} {total-rating: adj-total, review-count: (get review-count current-stats), average-rating: new-avg})
            (map-set user-reputation {user: data-owner} {reputation-score: (+ (- (get reputation-score owner-rep) old-rating) new-rating), total-reviews-received: (get total-reviews-received owner-rep)})
        )
        (ok true)
    )
)

(define-public (delete-review (data-id uint) (reviewer principal))
    (let
        (
            (caller tx-sender)
            (existing-review (unwrap! (map-get? reviews {data-id: data-id, reviewer: reviewer}) (err u405)))
            (data-owner (get data-owner existing-review))
            (review-rating (get rating existing-review))
            (current-stats (unwrap! (map-get? review-stats {data-id: data-id}) (err u404)))
            (owner-rep (unwrap! (map-get? user-reputation {user: data-owner}) (err u406)))
        )
        (asserts! (or (is-eq caller reviewer) (is-eq caller data-owner)) (err u407))
        (map-delete reviews {data-id: data-id, reviewer: reviewer})
        (let
            (
                (new-total (- (get total-rating current-stats) review-rating))
                (new-count (- (get review-count current-stats) u1))
                (new-avg (if (is-eq new-count u0) u0 (/ new-total new-count)))
            )
            (map-set review-stats {data-id: data-id} {total-rating: new-total, review-count: new-count, average-rating: new-avg})
            (map-set user-reputation {user: data-owner} {reputation-score: (- (get reputation-score owner-rep) review-rating), total-reviews-received: (- (get total-reviews-received owner-rep) u1)})
        )
        (ok true)
    )
)

(define-read-only (get-user-info (user principal))
    (map-get? users user)
)

(define-read-only (get-data-info (data-id uint))
    (map-get? genomic-data data-id)
)

(define-read-only (get-access-info (access-id uint))
    (map-get? data-access access-id)
)

(define-read-only (has-valid-access (user principal) (data-id uint))
    (match (map-get? genomic-data data-id)
        data-info
        (let ((data-owner (get owner data-info)))
            (or 
                (is-eq user data-owner)
                (match (map-get? user-permissions {owner: data-owner, accessor: user})
                    perm-info (get granted perm-info)
                    false
                )
                (match (map-get? buyer-data-access {buyer: user, data-id: data-id})
                    access-id 
                    (match (map-get? data-access access-id)
                        access-info (and 
                            (get access-granted access-info)
                            (> (get expires-at access-info) stacks-block-height)
                        )
                        false
                    )
                    false
                )
            )
        )
        false
    )
)

(define-read-only (get-contract-stats)
    {
        total-data-listings: (- (var-get next-data-id) u1),
        total-access-grants: (- (var-get next-access-id) u1),
        total-users: (var-get total-registered-users),
        contract-fee-percent: (var-get contract-fee-percent),
        current-block: stacks-block-height,
        contract-balance: (stx-get-balance (as-contract tx-sender))
    }
)

(define-read-only (calculate-total-cost (data-id uint) (duration-blocks uint))
    (match (map-get? genomic-data data-id)
        data-info
        (let (
            (base-price (get price data-info))
            (contract-fee (/ (* base-price (var-get contract-fee-percent)) u100))
        )
            (some {
                total-cost: base-price,
                owner-payment: (- base-price contract-fee),
                contract-fee: contract-fee,
                duration: duration-blocks
            })
        )
        none
    )
)

(define-read-only (is-data-owner (user principal) (data-id uint))
    (match (map-get? genomic-data data-id)
        data-info (is-eq user (get owner data-info))
        false
    )
)

(define-read-only (get-contract-balance)
    (stx-get-balance (as-contract tx-sender))
)

(define-read-only (is-user-registered (user principal))
    (is-some (map-get? users user))
)

(define-read-only (get-access-expiry (buyer principal) (data-id uint))
    (match (map-get? buyer-data-access {buyer: buyer, data-id: data-id})
        access-id
        (match (map-get? data-access access-id)
            access-info (some (get expires-at access-info))
            none
        )
        none
    )
)

(define-read-only (get-review (data-id uint) (reviewer principal))
    (map-get? reviews {data-id: data-id, reviewer: reviewer})
)

(define-read-only (get-review-stats (data-id uint))
    (map-get? review-stats {data-id: data-id})
)

(define-read-only (get-average-rating (data-id uint))
    (match (map-get? review-stats {data-id: data-id})
        stats (ok (get average-rating stats))
        (err u404)
    )
)

(define-read-only (get-review-count (data-id uint))
    (match (map-get? review-stats {data-id: data-id})
        stats (ok (get review-count stats))
        (ok u0)
    )
)

(define-read-only (get-user-reputation (user principal))
    (match (map-get? user-reputation {user: user})
        rep (ok {average-reputation: (if (is-eq (get total-reviews-received rep) u0) u0 (/ (get reputation-score rep) (get total-reviews-received rep))), total-reviews: (get total-reviews-received rep)})
        (ok {average-reputation: u0, total-reviews: u0})
    )
)
