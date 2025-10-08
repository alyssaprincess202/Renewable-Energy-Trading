;; Renewable Energy Trading - P2P Solar/Wind Energy Marketplace

(define-constant err-unauthorized (err u100))
(define-constant err-insufficient-energy (err u101))
(define-constant err-invalid-amount (err u102))

(define-data-var listing-count uint u0)

(define-map energy-listings
  { listing-id: uint }
  { seller: principal, energy-kwh: uint, price-per-kwh: uint, energy-type: (string-ascii 10), is-active: bool }
)

(define-map user-balances
  { user: principal }
  { energy-kwh: uint }
)

(define-read-only (get-listing (id uint))
  (map-get? energy-listings { listing-id: id })
)

(define-read-only (get-balance (user principal))
  (default-to u0 (get energy-kwh (map-get? user-balances { user: user })))
)

(define-public (add-energy (amount uint) (energy-type (string-ascii 10)))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    (map-set user-balances { user: tx-sender } 
      { energy-kwh: (+ (get-balance tx-sender) amount) })
    (ok amount)
  )
)

(define-public (create-listing (energy-kwh uint) (price-per-kwh uint) (energy-type (string-ascii 10)))
  (let ((id (+ (var-get listing-count) u1)) (balance (get-balance tx-sender)))
    (asserts! (>= balance energy-kwh) err-insufficient-energy)
    (asserts! (> energy-kwh u0) err-invalid-amount)
    (map-set energy-listings { listing-id: id }
      { seller: tx-sender, energy-kwh: energy-kwh, price-per-kwh: price-per-kwh, 
        energy-type: energy-type, is-active: true })
    (map-set user-balances { user: tx-sender } { energy-kwh: (- balance energy-kwh) })
    (var-set listing-count id)
    (ok id)
  )
)

(define-public (buy-energy (listing-id uint))
  (let ((listing (unwrap! (get-listing listing-id) err-unauthorized))
        (total-price (* (get energy-kwh listing) (get price-per-kwh listing))))
    (asserts! (get is-active listing) err-unauthorized)
    (try! (stx-transfer? total-price tx-sender (get seller listing)))
    (map-set energy-listings { listing-id: listing-id }
      (merge listing { is-active: false }))
    (map-set user-balances { user: tx-sender }
      { energy-kwh: (+ (get-balance tx-sender) (get energy-kwh listing)) })
    (ok total-price)
  )
)