;; title: meme-creation
;; version: 1.0.0
;; summary: IP registry smart contract for internet meme creation timestamps and viral content ownership
;; description: This contract allows creators to register their memes with timestamps,
;;              track ownership, and maintain a verifiable record of meme creation on the blockchain.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; data vars
;;
(define-data-var meme-counter uint u0)

;; data maps
;;
;; Map to store meme metadata by meme ID
(define-map memes
    { meme-id: uint }
    {
        creator: principal,
        title: (string-ascii 100),
        content-hash: (string-ascii 64),  ;; IPFS hash or content identifier
        timestamp: uint,
        viral-score: uint,
        is-active: bool
    }
)

;; Map to track meme ownership history
(define-map meme-ownership
    { meme-id: uint }
    { owner: principal }
)

;; Map to track user's memes
(define-map user-memes
    { user: principal, meme-id: uint }
    { registered: bool }
)

;; Map to prevent duplicate content registration
(define-map content-registry
    { content-hash: (string-ascii 64) }
    { meme-id: uint, exists: bool }
)

;; public functions
;;

;; Register a new meme
(define-public (register-meme (title (string-ascii 100)) (content-hash (string-ascii 64)))
    (let
        (
            (new-meme-id (+ (var-get meme-counter) u1))
            (caller tx-sender)
        )
        ;; Check if content already exists
        (asserts! (is-none (map-get? content-registry { content-hash: content-hash })) err-already-exists)
        ;; Validate inputs
        (asserts! (> (len title) u0) err-invalid-input)
        (asserts! (> (len content-hash) u0) err-invalid-input)

        ;; Store meme data
        (map-set memes
            { meme-id: new-meme-id }
            {
                creator: caller,
                title: title,
                content-hash: content-hash,
                timestamp: block-height,
                viral-score: u0,
                is-active: true
            }
        )

        ;; Set ownership
        (map-set meme-ownership
            { meme-id: new-meme-id }
            { owner: caller }
        )

        ;; Track user's meme
        (map-set user-memes
            { user: caller, meme-id: new-meme-id }
            { registered: true }
        )

        ;; Register content hash
        (map-set content-registry
            { content-hash: content-hash }
            { meme-id: new-meme-id, exists: true }
        )

        ;; Increment counter
        (var-set meme-counter new-meme-id)

        (ok new-meme-id)
    )
)

;; Transfer meme ownership
(define-public (transfer-ownership (meme-id uint) (new-owner principal))
    (let
        (
            (meme-data (unwrap! (map-get? memes { meme-id: meme-id }) err-not-found))
            (current-ownership (unwrap! (map-get? meme-ownership { meme-id: meme-id }) err-not-found))
        )
        ;; Check if caller is current owner
        (asserts! (is-eq tx-sender (get owner current-ownership)) err-unauthorized)

        ;; Update ownership
        (map-set meme-ownership
            { meme-id: meme-id }
            { owner: new-owner }
        )

        ;; Track new owner's meme
        (map-set user-memes
            { user: new-owner, meme-id: meme-id }
            { registered: true }
        )

        (ok true)
    )
)

;; Update viral score (can be called by owner or creator)
(define-public (update-viral-score (meme-id uint) (new-score uint))
    (let
        (
            (meme-data (unwrap! (map-get? memes { meme-id: meme-id }) err-not-found))
            (ownership (unwrap! (map-get? meme-ownership { meme-id: meme-id }) err-not-found))
        )
        ;; Check if caller is owner or creator
        (asserts!
            (or
                (is-eq tx-sender (get owner ownership))
                (is-eq tx-sender (get creator meme-data))
            )
            err-unauthorized
        )

        ;; Update viral score
        (map-set memes
            { meme-id: meme-id }
            (merge meme-data { viral-score: new-score })
        )

        (ok true)
    )
)

;; Deactivate a meme (only creator can do this)
(define-public (deactivate-meme (meme-id uint))
    (let
        (
            (meme-data (unwrap! (map-get? memes { meme-id: meme-id }) err-not-found))
        )
        ;; Check if caller is creator
        (asserts! (is-eq tx-sender (get creator meme-data)) err-unauthorized)

        ;; Deactivate meme
        (map-set memes
            { meme-id: meme-id }
            (merge meme-data { is-active: false })
        )

        (ok true)
    )
)

;; Reactivate a meme (only creator can do this)
(define-public (reactivate-meme (meme-id uint))
    (let
        (
            (meme-data (unwrap! (map-get? memes { meme-id: meme-id }) err-not-found))
        )
        ;; Check if caller is creator
        (asserts! (is-eq tx-sender (get creator meme-data)) err-unauthorized)

        ;; Reactivate meme
        (map-set memes
            { meme-id: meme-id }
            (merge meme-data { is-active: true })
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get meme details
(define-read-only (get-meme (meme-id uint))
    (map-get? memes { meme-id: meme-id })
)

;; Get meme owner
(define-read-only (get-meme-owner (meme-id uint))
    (map-get? meme-ownership { meme-id: meme-id })
)

;; Check if user owns a meme
(define-read-only (is-user-meme (user principal) (meme-id uint))
    (default-to false (get registered (map-get? user-memes { user: user, meme-id: meme-id })))
)

;; Get meme by content hash
(define-read-only (get-meme-by-content (content-hash (string-ascii 64)))
    (map-get? content-registry { content-hash: content-hash })
)

;; Get total meme count
(define-read-only (get-meme-count)
    (ok (var-get meme-counter))
)

;; Check if content exists
(define-read-only (content-exists (content-hash (string-ascii 64)))
    (is-some (map-get? content-registry { content-hash: content-hash }))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions
;;
