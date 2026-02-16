;; title: MoodTech
;; version: 1.0.0
;; summary: Affective Computing and Emotional AI Technology Sector Derivatives
;; description: A smart contract platform for trading derivatives based on emotional AI technology metrics,
;; sentiment analysis, and affective computing performance indicators.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-insufficient-balance (err u104))
(define-constant err-already-exists (err u105))
(define-constant err-invalid-score (err u106))
(define-constant err-position-locked (err u107))

;; data vars
(define-data-var next-asset-id uint u1)
(define-data-var next-derivative-id uint u1)
(define-data-var platform-fee-percentage uint u250) ;; 2.5% (basis points)
(define-data-var total-volume uint u0)

;; data maps

;; Emotional AI Technology Assets
(define-map emotional-ai-assets
    uint ;; asset-id
    {
        name: (string-ascii 50),
        technology-type: (string-ascii 30), ;; e.g., "sentiment-analysis", "emotion-detection", "affective-computing"
        creator: principal,
        base-sentiment-score: uint, ;; 0-100 scale
        total-data-points: uint,
        is-active: bool,
        created-at: uint
    }
)

;; Sentiment Data Points - tracks emotional metrics over time
(define-map sentiment-data
    {asset-id: uint, timestamp: uint}
    {
        sentiment-score: uint, ;; 0-100 scale
        emotion-vector: (string-ascii 100), ;; JSON-like string of emotion weights
        confidence-level: uint, ;; 0-100
        data-provider: principal
    }
)

;; Derivatives Contracts
(define-map derivatives
    uint ;; derivative-id
    {
        asset-id: uint,
        derivative-type: (string-ascii 20), ;; "call", "put", "future", "swap"
        strike-sentiment: uint, ;; Target sentiment score
        premium: uint,
        expiry: uint,
        creator: principal,
        is-settled: bool,
        settlement-score: (optional uint)
    }
)

;; User Positions in Derivatives
(define-map positions
    {user: principal, derivative-id: uint}
    {
        quantity: uint,
        entry-price: uint,
        is-long: bool,
        locked-until: uint
    }
)

;; User Balances (platform token/points)
(define-map user-balances
    principal
    uint
)

;; Asset Ownership Stakes
(define-map asset-stakes
    {user: principal, asset-id: uint}
    uint ;; stake amount
)

;; public functions

;; Register a new emotional AI technology asset
(define-public (register-ai-asset
    (name (string-ascii 50))
    (tech-type (string-ascii 30))
    (initial-sentiment uint))
    (let
        (
            (asset-id (var-get next-asset-id))
        )
        (asserts! (and (> initial-sentiment u0) (<= initial-sentiment u100)) err-invalid-score)
        (map-set emotional-ai-assets asset-id {
            name: name,
            technology-type: tech-type,
            creator: tx-sender,
            base-sentiment-score: initial-sentiment,
            total-data-points: u0,
            is-active: true,
            created-at: stacks-block-height
        })
        (var-set next-asset-id (+ asset-id u1))
        (ok asset-id)
    )
)

;; Record sentiment data point for an asset
(define-public (record-sentiment-data
    (asset-id uint)
    (sentiment-score uint)
    (emotion-vector (string-ascii 100))
    (confidence uint))
    (let
        (
            (asset (unwrap! (map-get? emotional-ai-assets asset-id) err-not-found))
        )
        (asserts! (and (> sentiment-score u0) (<= sentiment-score u100)) err-invalid-score)
        (asserts! (and (>= confidence u0) (<= confidence u100)) err-invalid-score)
        (map-set sentiment-data
            {asset-id: asset-id, timestamp: stacks-block-height}
            {
                sentiment-score: sentiment-score,
                emotion-vector: emotion-vector,
                confidence-level: confidence,
                data-provider: tx-sender
            }
        )
        (map-set emotional-ai-assets asset-id
            (merge asset {total-data-points: (+ (get total-data-points asset) u1)})
        )
        (ok true)
    )
)

;; Create a derivative contract
(define-public (create-derivative
    (asset-id uint)
    (deriv-type (string-ascii 20))
    (strike-sentiment uint)
    (premium uint)
    (expiry uint))
    (let
        (
            (derivative-id (var-get next-derivative-id))
            (asset (unwrap! (map-get? emotional-ai-assets asset-id) err-not-found))
        )
        (asserts! (get is-active asset) err-not-found)
        (asserts! (and (> strike-sentiment u0) (<= strike-sentiment u100)) err-invalid-score)
        (asserts! (> expiry stacks-block-height) err-invalid-amount)
        (map-set derivatives derivative-id {
            asset-id: asset-id,
            derivative-type: deriv-type,
            strike-sentiment: strike-sentiment,
            premium: premium,
            expiry: expiry,
            creator: tx-sender,
            is-settled: false,
            settlement-score: none
        })
        (var-set next-derivative-id (+ derivative-id u1))
        (ok derivative-id)
    )
)

;; Open a position in a derivative
(define-public (open-position
    (derivative-id uint)
    (quantity uint)
    (is-long bool))
    (let
        (
            (derivative (unwrap! (map-get? derivatives derivative-id) err-not-found))
            (cost (* quantity (get premium derivative)))
            (user-balance (default-to u0 (map-get? user-balances tx-sender)))
        )
        (asserts! (not (get is-settled derivative)) err-position-locked)
        (asserts! (< stacks-block-height (get expiry derivative)) err-position-locked)
        (asserts! (>= user-balance cost) err-insufficient-balance)
        (map-set user-balances tx-sender (- user-balance cost))
        (map-set positions
            {user: tx-sender, derivative-id: derivative-id}
            {
                quantity: quantity,
                entry-price: (get premium derivative),
                is-long: is-long,
                locked-until: (get expiry derivative)
            }
        )
        (var-set total-volume (+ (var-get total-volume) cost))
        (ok true)
    )
)

;; Settle a derivative at expiry
(define-public (settle-derivative
    (derivative-id uint)
    (final-sentiment uint))
    (let
        (
            (derivative (unwrap! (map-get? derivatives derivative-id) err-not-found))
        )
        (asserts! (or (is-eq tx-sender (get creator derivative)) (is-eq tx-sender contract-owner)) err-unauthorized)
        (asserts! (not (get is-settled derivative)) err-already-exists)
        (asserts! (>= stacks-block-height (get expiry derivative)) err-position-locked)
        (asserts! (and (> final-sentiment u0) (<= final-sentiment u100)) err-invalid-score)
        (map-set derivatives derivative-id
            (merge derivative {
                is-settled: true,
                settlement-score: (some final-sentiment)
            })
        )
        (ok true)
    )
)

;; Stake in an AI asset
(define-public (stake-in-asset
    (asset-id uint)
    (amount uint))
    (let
        (
            (asset (unwrap! (map-get? emotional-ai-assets asset-id) err-not-found))
            (user-balance (default-to u0 (map-get? user-balances tx-sender)))
            (current-stake (default-to u0 (map-get? asset-stakes {user: tx-sender, asset-id: asset-id})))
        )
        (asserts! (get is-active asset) err-not-found)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (>= user-balance amount) err-insufficient-balance)
        (map-set user-balances tx-sender (- user-balance amount))
        (map-set asset-stakes
            {user: tx-sender, asset-id: asset-id}
            (+ current-stake amount)
        )
        (ok true)
    )
)

;; Deposit platform tokens/points
(define-public (deposit (amount uint))
    (let
        (
            (current-balance (default-to u0 (map-get? user-balances tx-sender)))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (map-set user-balances tx-sender (+ current-balance amount))
        (ok true)
    )
)

;; Withdraw platform tokens/points
(define-public (withdraw (amount uint))
    (let
        (
            (current-balance (default-to u0 (map-get? user-balances tx-sender)))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (>= current-balance amount) err-insufficient-balance)
        (map-set user-balances tx-sender (- current-balance amount))
        (ok true)
    )
)

;; Admin: Update platform fee
(define-public (set-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set platform-fee-percentage new-fee)
        (ok true)
    )
)

;; Admin: Deactivate an asset
(define-public (deactivate-asset (asset-id uint))
    (let
        (
            (asset (unwrap! (map-get? emotional-ai-assets asset-id) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set emotional-ai-assets asset-id
            (merge asset {is-active: false})
        )
        (ok true)
    )
)

;; read only functions

;; Get asset details
(define-read-only (get-asset (asset-id uint))
    (ok (map-get? emotional-ai-assets asset-id))
)

;; Get sentiment data for an asset at a specific time
(define-read-only (get-sentiment-data (asset-id uint) (timestamp uint))
    (ok (map-get? sentiment-data {asset-id: asset-id, timestamp: timestamp}))
)

;; Get derivative details
(define-read-only (get-derivative (derivative-id uint))
    (ok (map-get? derivatives derivative-id))
)

;; Get user position
(define-read-only (get-position (user principal) (derivative-id uint))
    (ok (map-get? positions {user: user, derivative-id: derivative-id}))
)

;; Get user balance
(define-read-only (get-balance (user principal))
    (ok (default-to u0 (map-get? user-balances user)))
)

;; Get user stake in asset
(define-read-only (get-stake (user principal) (asset-id uint))
    (ok (default-to u0 (map-get? asset-stakes {user: user, asset-id: asset-id})))
)

;; Get platform fee
(define-read-only (get-platform-fee)
    (ok (var-get platform-fee-percentage))
)

;; Get total platform volume
(define-read-only (get-total-volume)
    (ok (var-get total-volume))
)

;; Get next asset ID
(define-read-only (get-next-asset-id)
    (ok (var-get next-asset-id))
)

;; Get next derivative ID
(define-read-only (get-next-derivative-id)
    (ok (var-get next-derivative-id))
)

;; Calculate potential payout for a derivative position
(define-read-only (calculate-payout
    (derivative-id uint)
    (final-sentiment uint))
    (let
        (
            (derivative (unwrap! (map-get? derivatives derivative-id) err-not-found))
            (strike (get strike-sentiment derivative))
            (premium (get premium derivative))
        )
        (asserts! (and (> final-sentiment u0) (<= final-sentiment u100)) err-invalid-score)
        (if (is-eq (get derivative-type derivative) "call")
            (ok (if (> final-sentiment strike)
                (- final-sentiment strike)
                u0))
            (if (is-eq (get derivative-type derivative) "put")
                (ok (if (< final-sentiment strike)
                    (- strike final-sentiment)
                    u0))
                (ok u0)
            )
        )
    )
)
