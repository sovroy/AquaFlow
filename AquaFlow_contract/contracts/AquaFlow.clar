;; title: AquaFlow
;; version: 1.0.0
;; summary: Water crisis synthetic protocol tokenizing desalination tech, aquifer management, and freshwater resources
;; description: A comprehensive smart contract for tokenizing water-related assets including desalination technology,
;;              aquifer management systems, and freshwater resource scarcity as tradeable on-chain assets.

;; traits
;;

;; token definitions
;; SIP-010 compliant fungible token for water credits
(define-fungible-token aqua-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-asset-not-found (err u104))
(define-constant err-asset-already-exists (err u105))
(define-constant err-invalid-price (err u106))
(define-constant err-already-initialized (err u107))
(define-constant err-not-initialized (err u108))

;; Asset type constants
(define-constant asset-type-desalination u1)
(define-constant asset-type-aquifer u2)
(define-constant asset-type-freshwater u3)

;; data vars
(define-data-var contract-initialized bool false)
(define-data-var asset-id-nonce uint u0)
(define-data-var total-assets uint u0)
(define-data-var token-supply uint u0)

;; data maps
;; Track water asset details
(define-map water-assets
  { asset-id: uint }
  {
    owner: principal,
    asset-type: uint,
    location: (string-ascii 100),
    capacity: uint,
    current-value: uint,
    tokens-issued: uint,
    active: bool,
    created-at: uint
  }
)

;; Track user token balances for specific assets
(define-map asset-token-balances
  { holder: principal, asset-id: uint }
  { balance: uint }
)

;; Track total tokens issued per asset
(define-map asset-total-tokens
  { asset-id: uint }
  { total: uint }
)

;; Track authorized operators (e.g., resource managers, auditors)
(define-map authorized-operators
  { operator: principal }
  { authorized: bool, role: (string-ascii 50) }
)

;; Track trading history
(define-map trade-history
  { trade-id: uint }
  {
    asset-id: uint,
    seller: principal,
    buyer: principal,
    amount: uint,
    price: uint,
    timestamp: uint
  }
)

(define-data-var trade-id-nonce uint u0)

;; public functions

;; Initialize the contract (can only be called once)
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (var-get contract-initialized)) err-already-initialized)
    (var-set contract-initialized true)
    (ok true)
  )
)

;; Register a new water asset (desalination plant, aquifer, or freshwater resource)
(define-public (register-water-asset (asset-type uint) (location (string-ascii 100)) (capacity uint) (initial-value uint))
  (let
    (
      (new-asset-id (+ (var-get asset-id-nonce) u1))
    )
    (asserts! (var-get contract-initialized) err-not-initialized)
    (asserts! (or (is-eq tx-sender contract-owner) (is-operator tx-sender)) err-not-authorized)
    (asserts! (or (is-eq asset-type asset-type-desalination)
                  (is-eq asset-type asset-type-aquifer)
                  (is-eq asset-type asset-type-freshwater)) err-invalid-amount)
    (asserts! (> capacity u0) err-invalid-amount)
    (asserts! (> initial-value u0) err-invalid-price)

    ;; Create the asset
    (map-set water-assets
      { asset-id: new-asset-id }
      {
        owner: tx-sender,
        asset-type: asset-type,
        location: location,
        capacity: capacity,
        current-value: initial-value,
        tokens-issued: u0,
        active: true,
        created-at: stacks-block-height
      }
    )

    ;; Initialize asset token tracking
    (map-set asset-total-tokens
      { asset-id: new-asset-id }
      { total: u0 }
    )

    ;; Update counters
    (var-set asset-id-nonce new-asset-id)
    (var-set total-assets (+ (var-get total-assets) u1))

    (ok new-asset-id)
  )
)

;; Tokenize a water asset (issue tokens backed by the asset)
(define-public (tokenize-asset (asset-id uint) (token-amount uint))
  (let
    (
      (asset (unwrap! (map-get? water-assets { asset-id: asset-id }) err-asset-not-found))
    )
    (asserts! (var-get contract-initialized) err-not-initialized)
    (asserts! (is-eq tx-sender (get owner asset)) err-not-authorized)
    (asserts! (get active asset) err-not-authorized)
    (asserts! (> token-amount u0) err-invalid-amount)

    ;; Mint tokens
    (try! (ft-mint? aqua-token token-amount tx-sender))

    ;; Update asset token balance
    (map-set asset-token-balances
      { holder: tx-sender, asset-id: asset-id }
      { balance: (+ (get-asset-token-balance tx-sender asset-id) token-amount) }
    )

    ;; Update total tokens for asset
    (map-set asset-total-tokens
      { asset-id: asset-id }
      { total: (+ (get-asset-total-tokens asset-id) token-amount) }
    )

    ;; Update asset tokens issued
    (map-set water-assets
      { asset-id: asset-id }
      (merge asset { tokens-issued: (+ (get tokens-issued asset) token-amount) })
    )

    ;; Update global token supply
    (var-set token-supply (+ (var-get token-supply) token-amount))

    (ok true)
  )
)

;; Transfer asset tokens between users
(define-public (transfer-asset-tokens (asset-id uint) (amount uint) (sender principal) (recipient principal))
  (begin
    (asserts! (var-get contract-initialized) err-not-initialized)
    (asserts! (is-eq tx-sender sender) err-not-authorized)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= (get-asset-token-balance sender asset-id) amount) err-insufficient-balance)

    ;; Transfer fungible tokens
    (try! (ft-transfer? aqua-token amount sender recipient))

    ;; Update sender balance
    (map-set asset-token-balances
      { holder: sender, asset-id: asset-id }
      { balance: (- (get-asset-token-balance sender asset-id) amount) }
    )

    ;; Update recipient balance
    (map-set asset-token-balances
      { holder: recipient, asset-id: asset-id }
      { balance: (+ (get-asset-token-balance recipient asset-id) amount) }
    )

    (ok true)
  )
)

;; Trade asset tokens (simplified marketplace function)
(define-public (trade-asset-tokens (asset-id uint) (amount uint) (price uint) (buyer principal))
  (let
    (
      (trade-id (+ (var-get trade-id-nonce) u1))
      (total-cost (* amount price))
    )
    (asserts! (var-get contract-initialized) err-not-initialized)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (> price u0) err-invalid-price)
    (asserts! (>= (get-asset-token-balance tx-sender asset-id) amount) err-insufficient-balance)

    ;; Transfer tokens from seller to buyer
    (try! (transfer-asset-tokens asset-id amount tx-sender buyer))

    ;; Record trade history
    (map-set trade-history
      { trade-id: trade-id }
      {
        asset-id: asset-id,
        seller: tx-sender,
        buyer: buyer,
        amount: amount,
        price: price,
        timestamp: stacks-block-height
      }
    )

    (var-set trade-id-nonce trade-id)

    (ok trade-id)
  )
)

;; Update asset value (by owner or authorized operator)
(define-public (update-asset-value (asset-id uint) (new-value uint))
  (let
    (
      (asset (unwrap! (map-get? water-assets { asset-id: asset-id }) err-asset-not-found))
    )
    (asserts! (var-get contract-initialized) err-not-initialized)
    (asserts! (or (is-eq tx-sender (get owner asset)) (is-operator tx-sender)) err-not-authorized)
    (asserts! (> new-value u0) err-invalid-price)

    (map-set water-assets
      { asset-id: asset-id }
      (merge asset { current-value: new-value })
    )

    (ok true)
  )
)

;; Deactivate an asset
(define-public (deactivate-asset (asset-id uint))
  (let
    (
      (asset (unwrap! (map-get? water-assets { asset-id: asset-id }) err-asset-not-found))
    )
    (asserts! (var-get contract-initialized) err-not-initialized)
    (asserts! (is-eq tx-sender (get owner asset)) err-not-authorized)

    (map-set water-assets
      { asset-id: asset-id }
      (merge asset { active: false })
    )

    (ok true)
  )
)

;; Authorize an operator
(define-public (authorize-operator (operator principal) (role (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (var-get contract-initialized) err-not-initialized)

    (map-set authorized-operators
      { operator: operator }
      { authorized: true, role: role }
    )

    (ok true)
  )
)

;; Revoke operator authorization
(define-public (revoke-operator (operator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (var-get contract-initialized) err-not-initialized)

    (map-set authorized-operators
      { operator: operator }
      { authorized: false, role: "" }
    )

    (ok true)
  )
)

;; read only functions

;; Get asset details
(define-read-only (get-asset-details (asset-id uint))
  (map-get? water-assets { asset-id: asset-id })
)

;; Get asset token balance for a holder
(define-read-only (get-asset-token-balance (holder principal) (asset-id uint))
  (default-to u0
    (get balance (map-get? asset-token-balances { holder: holder, asset-id: asset-id }))
  )
)

;; Get total tokens issued for an asset
(define-read-only (get-asset-total-tokens (asset-id uint))
  (default-to u0
    (get total (map-get? asset-total-tokens { asset-id: asset-id }))
  )
)

;; Check if address is an authorized operator
(define-read-only (is-operator (address principal))
  (default-to false
    (get authorized (map-get? authorized-operators { operator: address }))
  )
)

;; Get operator role
(define-read-only (get-operator-role (operator principal))
  (map-get? authorized-operators { operator: operator })
)

;; Get trade details
(define-read-only (get-trade-details (trade-id uint))
  (map-get? trade-history { trade-id: trade-id })
)

;; Get contract stats
(define-read-only (get-contract-stats)
  {
    initialized: (var-get contract-initialized),
    total-assets: (var-get total-assets),
    total-token-supply: (var-get token-supply),
    current-asset-id: (var-get asset-id-nonce),
    current-trade-id: (var-get trade-id-nonce)
  }
)

;; Get token balance (SIP-010 standard function)
(define-read-only (get-balance (account principal))
  (ok (ft-get-balance aqua-token account))
)

;; Get token name
(define-read-only (get-name)
  (ok "AquaFlow Token")
)

;; Get token symbol
(define-read-only (get-symbol)
  (ok "AQUA")
)

;; Get token decimals
(define-read-only (get-decimals)
  (ok u6)
)

;; Get total token supply
(define-read-only (get-total-supply)
  (ok (var-get token-supply))
)

;; Get token URI
(define-read-only (get-token-uri)
  (ok (some "https://aquaflow.io/token-metadata"))
)

;; private functions

;; Helper function to check if contract is initialized (used internally)
(define-private (check-initialized)
  (var-get contract-initialized)
)
