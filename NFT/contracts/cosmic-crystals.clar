;; Cosmic Crystals - A Space-Themed NFT Collection Contract
;; This contract allows minting of mystical crystal NFTs with cosmic-inspired attributes

(define-non-fungible-token cosmic-crystals uint)

;; Storage variables
(define-map crystal-properties 
    { crystal-id: uint }
    { 
        surface: (string-ascii 20),
        core: (string-ascii 20),
        size: uint,
        energy: (string-ascii 20),
        tier: (string-ascii 10)
    }
)
(define-map crystal-features
    { crystal-id: uint }
    { 
        is-luminous: bool,
        is-pure: bool,
        has-fractures: bool
    }
)

(define-data-var crystal-counter uint u0)
(define-data-var forge-price uint u50000000) ;; 0.5 STX
(define-data-var max-crystals uint u1000)
(define-data-var metadata-uri (string-ascii 255) "https://cosmic-crystals-nft.com/metadata/")
(define-data-var collection-unveiled bool false)
(define-map priority-list principal bool)
(define-data-var priority-forge-price uint u25000000) ;; 0.25 STX for priority list
(define-data-var creator-fee-percent uint u5) ;; 5% royalty on secondary sales

;; Constants
(define-constant collection-creator tx-sender)
(define-constant err-collection-complete (err u101))
(define-constant err-insufficient-payment (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-duplicate-forge (err u104))
(define-constant err-not-priority-member (err u105))
(define-constant err-invalid-crystal (err u106))
(define-constant err-collection-hidden (err u107))

;; Read-only functions
(define-read-only (get-latest-crystal-id)
    (ok (var-get crystal-counter))
)

(define-read-only (get-crystal-owner (crystal-id uint))
    (nft-get-owner? cosmic-crystals crystal-id)
)

(define-read-only (get-crystal-properties (crystal-id uint))
    (map-get? crystal-properties { crystal-id: crystal-id })
)

(define-read-only (get-crystal-features (crystal-id uint))
    (map-get? crystal-features { crystal-id: crystal-id })
)

(define-read-only (is-priority-member (wallet principal))
    (default-to false (map-get? priority-list wallet))
)

;; Private functions
(define-private (get-randomness (entropy uint))
    (mod (+ entropy block-height) u1000)
)

(define-private (generate-properties (crystal-id uint))
    (let (
        (randomness (get-randomness crystal-id))
        (surface-options (list "Smooth" "Rough" "Polished" "Fractured" "Crystalline"))
        (core-options (list "Plasma" "Void" "Light" "Energy" "Hollow"))
        (energy-options (list "Neutral" "Solar" "Lunar" "Stellar" "Quantum"))
        (tier-options (list "Common" "Uncommon" "Rare" "Epic" "Legendary"))
    )
        {
            surface: (unwrap-panic (element-at surface-options (mod randomness u5))),
            core: (unwrap-panic (element-at core-options (mod (/ randomness u5) u5))),
            size: (+ u20 (mod randomness u11)), ;; 20-30 units
            energy: (unwrap-panic (element-at energy-options (mod (/ randomness u25) u5))),
            tier: (unwrap-panic (element-at tier-options (mod (/ randomness u125) u5)))
        }
    )
)

(define-private (generate-features (crystal-id uint))
    (let (
        (randomness (get-randomness crystal-id))
    )
        {
            is-luminous: (< (mod randomness u100) u30), ;; 30% chance
            is-pure: (< (mod (/ randomness u100) u100) u10), ;; 10% chance
            has-fractures: (< (mod (/ randomness u10000) u100) u50) ;; 50% chance
        }
    )
)

;; Public functions
(define-public (forge-crystal)
    (let 
        (
            (current-count (var-get crystal-counter))
            (next-crystal-id (+ current-count u1))
            (forger tx-sender)
        )
        
        ;; Check max supply
        (asserts! (< current-count (var-get max-crystals)) err-collection-complete)
        
        ;; Check payment
        (asserts! (>= (stx-get-balance forger) (var-get forge-price)) err-insufficient-payment)
        
        ;; Transfer forge price to collection creator
        (try! (stx-transfer? (var-get forge-price) forger collection-creator))
        
        ;; Mint NFT
        (try! (nft-mint? cosmic-crystals next-crystal-id forger))
        
        ;; Generate and store properties and features
        (map-set crystal-properties { crystal-id: next-crystal-id } (generate-properties next-crystal-id))
        (map-set crystal-features { crystal-id: next-crystal-id } (generate-features next-crystal-id))
        
        ;; Update counter
        (var-set crystal-counter next-crystal-id)
        
        (ok next-crystal-id)
    )
)

(define-public (priority-forge)
    (let 
        (
            (current-count (var-get crystal-counter))
            (next-crystal-id (+ current-count u1))
            (forger tx-sender)
        )
        
        ;; Check priority list
        (asserts! (is-priority-member forger) err-not-priority-member)
        
        ;; Check max supply
        (asserts! (< current-count (var-get max-crystals)) err-collection-complete)
        
        ;; Check payment
        (asserts! (>= (stx-get-balance forger) (var-get priority-forge-price)) err-insufficient-payment)
        
        ;; Transfer forge price to collection creator
        (try! (stx-transfer? (var-get priority-forge-price) forger collection-creator))
        
        ;; Mint NFT
        (try! (nft-mint? cosmic-crystals next-crystal-id forger))
        
        ;; Generate and store properties and features
        (map-set crystal-properties { crystal-id: next-crystal-id } (generate-properties next-crystal-id))
        (map-set crystal-features { crystal-id: next-crystal-id } (generate-features next-crystal-id))
        
        ;; Update counter
        (var-set crystal-counter next-crystal-id)
        
        ;; Remove from priority list
        (map-delete priority-list forger)
        
        (ok next-crystal-id)
    )
)

;; Transfer function with royalties
(define-public (transfer-crystal (crystal-id uint) (from principal) (to principal))
    (let (
        (current-owner (unwrap! (nft-get-owner? cosmic-crystals crystal-id) err-invalid-crystal))
    )
        (asserts! (is-eq tx-sender current-owner) err-unauthorized)
        (if (is-eq from current-owner)
            (try! (nft-transfer? cosmic-crystals crystal-id from to))
            (begin
                (try! (nft-transfer? cosmic-crystals crystal-id from to))
                (try! (stx-transfer? (/ (* (stx-get-balance tx-sender) (var-get creator-fee-percent)) u100) from collection-creator))
            )
        )
        (ok true)
    )
)

;; Admin functions
(define-public (set-forge-price (updated-price uint))
    (begin
        (asserts! (is-eq tx-sender collection-creator) err-unauthorized)
        (var-set forge-price updated-price)
        (ok true)
    )
)

(define-public (set-priority-forge-price (updated-price uint))
    (begin
        (asserts! (is-eq tx-sender collection-creator) err-unauthorized)
        (var-set priority-forge-price updated-price)
        (ok true)
    )
)

(define-public (add-priority-member (wallet principal))
    (begin
        (asserts! (is-eq tx-sender collection-creator) err-unauthorized)
        (map-set priority-list wallet true)
        (ok true)
    )
)

(define-public (remove-priority-member (wallet principal))
    (begin
        (asserts! (is-eq tx-sender collection-creator) err-unauthorized)
        (map-delete priority-list wallet)
        (ok true)
    )
)

(define-public (set-metadata-uri (updated-metadata-uri (string-ascii 255)))
    (begin
        (asserts! (is-eq tx-sender collection-creator) err-unauthorized)
        (var-set metadata-uri updated-metadata-uri)
        (ok true)
    )
)

(define-public (unveil-collection)
    (begin
        (asserts! (is-eq tx-sender collection-creator) err-unauthorized)
        (var-set collection-unveiled true)
        (ok true)
    )
)

(define-public (set-creator-fee-percent (updated-percent uint))
    (begin
        (asserts! (is-eq tx-sender collection-creator) err-unauthorized)
        (asserts! (<= updated-percent u100) (err u108))
        (var-set creator-fee-percent updated-percent)
        (ok true)
    )
)

(define-public (withdraw-earnings)
    (begin
        (asserts! (is-eq tx-sender collection-creator) err-unauthorized)
        (as-contract (stx-transfer? (stx-get-balance (as-contract tx-sender)) (as-contract tx-sender) collection-creator))
    )
)