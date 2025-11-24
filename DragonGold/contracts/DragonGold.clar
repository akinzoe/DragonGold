;; DragonGold - SIP-010 Compliant Fungible Token
;; A fantasy-themed treasure token for legendary blockchain adventures

;; SIP-010 Trait Definition
(define-trait sip-010-trait
  (
    (transfer (uint principal principal (optional (buff 34))) (response bool uint))
    (get-name () (response (string-ascii 32) uint))
    (get-symbol () (response (string-ascii 32) uint))
    (get-decimals () (response uint uint))
    (get-balance (principal) (response uint uint))
    (get-total-supply () (response uint uint))
    (get-token-uri () (response (optional (string-utf8 256)) uint))
  )
)

;; Constants
(define-constant dragon-lord tx-sender)
(define-constant err-lord-only (err u400))
(define-constant err-not-treasure-keeper (err u401))
(define-constant err-insufficient-treasure (err u402))
(define-constant err-invalid-hoard (err u403))

;; Dragon Configuration
(define-constant dragon-name "DragonGold")
(define-constant dragon-symbol "DGOLD")
(define-constant dragon-decimals u6)
(define-constant dragon-uri (some u"https://dragongold.realm/legendary-metadata.json"))

;; Total treasure: 7,777,777,777 DGOLD (with 6 decimals)
(define-constant total-treasure u7777777777000000)

;; Data Variables
(define-data-var dragon-hoard uint total-treasure)

;; Data Maps
(define-map treasure-vaults principal uint)
(define-map guardian-permissions {keeper: principal, guardian: principal} uint)

;; Initialize dragon's lair with total treasure to dragon lord
(map-set treasure-vaults dragon-lord total-treasure)

;; SIP-010 Functions

;; Transfer treasure between vaults
(define-public (transfer (gold-amount uint) (keeper principal) (recipient principal) (scroll (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender keeper) err-not-treasure-keeper)
    (asserts! (> gold-amount u0) err-invalid-hoard)
    (let
      (
        (keeper-treasure (inspect-vault keeper))
      )
      (asserts! (>= keeper-treasure gold-amount) err-insufficient-treasure)
      (map-set treasure-vaults keeper (- keeper-treasure gold-amount))
      (map-set treasure-vaults recipient (+ (inspect-vault recipient) gold-amount))
      (print {type: "treasure-transfer", keeper: keeper, recipient: recipient, gold-amount: gold-amount, scroll: scroll})
      (ok true)
    )
  )
)

;; Get dragon name
(define-read-only (get-name)
  (ok dragon-name)
)

;; Get dragon symbol
(define-read-only (get-symbol)
  (ok dragon-symbol)
)

;; Get dragon decimals
(define-read-only (get-decimals)
  (ok dragon-decimals)
)

;; Get treasure balance
(define-read-only (get-balance (keeper principal))
  (ok (inspect-vault keeper))
)

;; Get total dragon hoard
(define-read-only (get-total-supply)
  (ok (var-get dragon-hoard))
)

;; Get dragon URI
(define-read-only (get-token-uri)
  (ok dragon-uri)
)

;; Helper Functions

;; Internal function to inspect vault
(define-private (inspect-vault (keeper principal))
  (default-to u0 (map-get? treasure-vaults keeper))
)

;; Forge new treasure (only dragon lord)
(define-public (mint (gold-amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender dragon-lord) err-lord-only)
    (asserts! (> gold-amount u0) err-invalid-hoard)
    (map-set treasure-vaults recipient (+ (inspect-vault recipient) gold-amount))
    (var-set dragon-hoard (+ (var-get dragon-hoard) gold-amount))
    (print {type: "treasure-forged", recipient: recipient, gold-amount: gold-amount})
    (ok true)
  )
)

;; Melt treasure
(define-public (burn (gold-amount uint))
  (let
    (
      (keeper-treasure (inspect-vault tx-sender))
    )
    (asserts! (> gold-amount u0) err-invalid-hoard)
    (asserts! (>= keeper-treasure gold-amount) err-insufficient-treasure)
    (map-set treasure-vaults tx-sender (- keeper-treasure gold-amount))
    (var-set dragon-hoard (- (var-get dragon-hoard) gold-amount))
    (print {type: "treasure-melted", keeper: tx-sender, gold-amount: gold-amount})
    (ok true)
  )
)

;; Transfer via guardian permission
(define-public (transfer-from (gold-amount uint) (keeper principal) (recipient principal))
  (let
    (
      (guardian-limit (check-guardian-access keeper tx-sender))
      (keeper-treasure (inspect-vault keeper))
    )
    (asserts! (> gold-amount u0) err-invalid-hoard)
    (asserts! (>= guardian-limit gold-amount) err-insufficient-treasure)
    (asserts! (>= keeper-treasure gold-amount) err-insufficient-treasure)
    (map-set guardian-permissions {keeper: keeper, guardian: tx-sender} (- guardian-limit gold-amount))
    (map-set treasure-vaults keeper (- keeper-treasure gold-amount))
    (map-set treasure-vaults recipient (+ (inspect-vault recipient) gold-amount))
    (print {type: "guardian-transfer", keeper: keeper, guardian: tx-sender, recipient: recipient, gold-amount: gold-amount})
    (ok true)
  )
)

;; Appoint guardian
(define-public (approve (guardian principal) (gold-amount uint))
  (begin
    (asserts! (> gold-amount u0) err-invalid-hoard)
    (map-set guardian-permissions {keeper: tx-sender, guardian: guardian} gold-amount)
    (print {type: "guardian-appointed", keeper: tx-sender, guardian: guardian, gold-amount: gold-amount})
    (ok true)
  )
)

;; Check guardian access
(define-read-only (get-allowance (keeper principal) (guardian principal))
  (default-to u0 (map-get? guardian-permissions {keeper: keeper, guardian: guardian}))
)

;; Get dragon lord address
(define-read-only (get-contract-owner)
  (ok dragon-lord)
)

;; Internal helper to check guardian access
(define-private (check-guardian-access (keeper principal) (guardian principal))
  (default-to u0 (map-get? guardian-permissions {keeper: keeper, guardian: guardian}))
)