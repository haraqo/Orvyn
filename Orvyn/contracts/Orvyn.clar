;; Orvyn Smart Contract
;; A decentralized magical gem mining and enchantment validation system

;; Constants
(define-constant ARCHMAGE tx-sender)
(define-constant ERR_ARCHMAGE_ONLY (err u100))
(define-constant ERR_CRYSTAL_NOT_FOUND (err u101))
(define-constant ERR_FORGE_EXISTS (err u102))
(define-constant ERR_INSUFFICIENT_MANA (err u103))
(define-constant ERR_INVALID_ENCHANTMENT (err u104))
(define-constant ERR_FORGE_DORMANT (err u105))
(define-constant ERR_FORBIDDEN_MAGIC (err u106))
(define-constant ERR_INVALID_MANA_AMOUNT (err u107))

(define-constant MIN_MANA_INVESTMENT u1000000) ;; 1 STX worth of mana crystals
(define-constant ENCHANTMENT_BOUNTY u100000) ;; 0.1 STX reward per successful enchantment

;; Data Variables
(define-data-var next-forge-rune uint u1)
(define-data-var next-spell-sigil uint u1)
(define-data-var active-forges uint u0)
(define-data-var cast-enchantments uint u0)

;; Data Maps
(define-map crystal-forges
  { forge-rune: uint }
  {
    enchanter: principal,
    mana-reserves: uint,
    wisdom-level: uint,
    is-awakened: bool,
    creation-epoch: uint,
    last-ritual: uint
  }
)

(define-map enchantment-scrolls
  { spell-sigil: uint }
  {
    caster: principal,
    forge-rune: uint,
    spell-essence: (buff 32),
    is-blessed: bool,
    blessing-count: uint,
    ritual-time: uint,
    treasure-claimed: bool
  }
)

(define-map enchanter-guild
  { enchanter: principal }
  { forge-rune: uint }
)

(define-map spell-blessings
  { spell-sigil: uint, blessing-mage: principal }
  { blessed: bool, blessing-moment: uint }
)

(define-map mana-vaults
  { forge-rune: uint }
  { stored-mana: uint }
)

;; Public Functions

;; Establish a new crystal forge
(define-public (establish-forge (mana-investment uint))
  (let (
    (forge-rune (var-get next-forge-rune))
    (current-block burn-block-height)
  )
    (asserts! (>= mana-investment MIN_MANA_INVESTMENT) ERR_INSUFFICIENT_MANA)
    (asserts! (is-none (map-get? enchanter-guild { enchanter: tx-sender })) ERR_FORGE_EXISTS)
    
    ;; Transfer mana investment to contract
    (try! (stx-transfer? mana-investment tx-sender (as-contract tx-sender)))
    
    ;; Create forge record
    (map-set crystal-forges
      { forge-rune: forge-rune }
      {
        enchanter: tx-sender,
        mana-reserves: mana-investment,
        wisdom-level: u0,
        is-awakened: true,
        creation-epoch: current-block,
        last-ritual: current-block
      }
    )
    
    ;; Register enchanter
    (map-set enchanter-guild
      { enchanter: tx-sender }
      { forge-rune: forge-rune }
    )
    
    ;; Set mana vault
    (map-set mana-vaults
      { forge-rune: forge-rune }
      { stored-mana: mana-investment }
    )
    
    ;; Update counters
    (var-set next-forge-rune (+ forge-rune u1))
    (var-set active-forges (+ (var-get active-forges) u1))
    
    (ok forge-rune)
  )
)

;; Cast an enchantment for blessing
(define-public (cast-enchantment (spell-essence (buff 32)))
  (let (
    (spell-sigil (var-get next-spell-sigil))
    (enchanter-record (unwrap! (map-get? enchanter-guild { enchanter: tx-sender }) ERR_CRYSTAL_NOT_FOUND))
    (forge-rune (get forge-rune enchanter-record))
    (current-block burn-block-height)
  )
    (asserts! (get is-awakened (unwrap! (map-get? crystal-forges { forge-rune: forge-rune }) ERR_CRYSTAL_NOT_FOUND)) ERR_FORGE_DORMANT)
    
    ;; Create enchantment scroll
    (map-set enchantment-scrolls
      { spell-sigil: spell-sigil }
      {
        caster: tx-sender,
        forge-rune: forge-rune,
        spell-essence: spell-essence,
        is-blessed: false,
        blessing-count: u0,
        ritual-time: current-block,
        treasure-claimed: false
      }
    )
    
    ;; Update forge last ritual
    (map-set crystal-forges
      { forge-rune: forge-rune }
      (merge (unwrap! (map-get? crystal-forges { forge-rune: forge-rune }) ERR_CRYSTAL_NOT_FOUND)
        { last-ritual: current-block }
      )
    )
    
    ;; Update counters
    (var-set next-spell-sigil (+ spell-sigil u1))
    (var-set cast-enchantments (+ (var-get cast-enchantments) u1))
    
    (ok spell-sigil)
  )
)

;; Bless a cast enchantment
(define-public (bless-enchantment (spell-sigil uint) (is-pure bool))
  (let (
    (spell-data (unwrap! (map-get? enchantment-scrolls { spell-sigil: spell-sigil }) ERR_CRYSTAL_NOT_FOUND))
    (blessing-record (unwrap! (map-get? enchanter-guild { enchanter: tx-sender }) ERR_CRYSTAL_NOT_FOUND))
    (blessing-forge (get forge-rune blessing-record))
    (current-block burn-block-height)
  )
    ;; Ensure blessing mage has awakened forge
    (asserts! (get is-awakened (unwrap! (map-get? crystal-forges { forge-rune: blessing-forge }) ERR_CRYSTAL_NOT_FOUND)) ERR_FORGE_DORMANT)
    
    ;; Ensure blessing mage is not the caster
    (asserts! (not (is-eq tx-sender (get caster spell-data))) ERR_FORBIDDEN_MAGIC)
    
    ;; Check if already blessed by this mage
    (asserts! (is-none (map-get? spell-blessings { spell-sigil: spell-sigil, blessing-mage: tx-sender })) ERR_FORGE_EXISTS)
    
    ;; Record blessing
    (map-set spell-blessings
      { spell-sigil: spell-sigil, blessing-mage: tx-sender }
      { blessed: is-pure, blessing-moment: current-block }
    )
    
    ;; Update enchantment blessing count
    (map-set enchantment-scrolls
      { spell-sigil: spell-sigil }
      (merge spell-data
        { blessing-count: (+ (get blessing-count spell-data) u1) }
      )
    )
    
    ;; Update blessing mage forge activity
    (map-set crystal-forges
      { forge-rune: blessing-forge }
      (merge (unwrap! (map-get? crystal-forges { forge-rune: blessing-forge }) ERR_CRYSTAL_NOT_FOUND)
        { last-ritual: current-block }
      )
    )
    
    ;; If enchantment gets 3 blessings, mark as blessed
    (if (>= (+ (get blessing-count spell-data) u1) u3)
      (map-set enchantment-scrolls
        { spell-sigil: spell-sigil }
        (merge (unwrap! (map-get? enchantment-scrolls { spell-sigil: spell-sigil }) ERR_CRYSTAL_NOT_FOUND)
          { is-blessed: true }
        )
      )
      true
    )
    
    (ok true)
  )
)

;; Claim treasure for blessed enchantment
(define-public (claim-treasure (spell-sigil uint))
  (let (
    (spell-data (unwrap! (map-get? enchantment-scrolls { spell-sigil: spell-sigil }) ERR_CRYSTAL_NOT_FOUND))
  )
    (asserts! (is-eq tx-sender (get caster spell-data)) ERR_FORBIDDEN_MAGIC)
    (asserts! (get is-blessed spell-data) ERR_INVALID_ENCHANTMENT)
    (asserts! (not (get treasure-claimed spell-data)) ERR_FORGE_EXISTS)
    
    ;; Transfer treasure
    (try! (as-contract (stx-transfer? ENCHANTMENT_BOUNTY tx-sender (get caster spell-data))))
    
    ;; Mark treasure as claimed
    (map-set enchantment-scrolls
      { spell-sigil: spell-sigil }
      (merge spell-data { treasure-claimed: true })
    )
    
    ;; Update caster's wisdom level
    (let (
      (forge-rune (get forge-rune spell-data))
      (forge-data (unwrap! (map-get? crystal-forges { forge-rune: forge-rune }) ERR_CRYSTAL_NOT_FOUND))
    )
      (map-set crystal-forges
        { forge-rune: forge-rune }
        (merge forge-data
          { wisdom-level: (+ (get wisdom-level forge-data) u10) }
        )
      )
    )
    
    (ok true)
  )
)

;; Infuse more mana into existing forge
(define-public (infuse-mana (additional-mana uint))
  (let (
    (enchanter-record (unwrap! (map-get? enchanter-guild { enchanter: tx-sender }) ERR_CRYSTAL_NOT_FOUND))
    (forge-rune (get forge-rune enchanter-record))
    (current-mana (get mana-reserves (unwrap! (map-get? crystal-forges { forge-rune: forge-rune }) ERR_CRYSTAL_NOT_FOUND)))
  )
    (asserts! (> additional-mana u0) ERR_INVALID_MANA_AMOUNT)
    
    ;; Transfer additional mana
    (try! (stx-transfer? additional-mana tx-sender (as-contract tx-sender)))
    
    ;; Update forge mana
    (map-set crystal-forges
      { forge-rune: forge-rune }
      (merge (unwrap! (map-get? crystal-forges { forge-rune: forge-rune }) ERR_CRYSTAL_NOT_FOUND)
        { mana-reserves: (+ current-mana additional-mana) }
      )
    )
    
    ;; Update mana vault
    (map-set mana-vaults
      { forge-rune: forge-rune }
      { stored-mana: (+ current-mana additional-mana) }
    )
    
    (ok true)
  )
)

;; Seal forge (emergency function)
(define-public (seal-forge (forge-rune uint))
  (let (
    (forge-data (unwrap! (map-get? crystal-forges { forge-rune: forge-rune }) ERR_CRYSTAL_NOT_FOUND))
  )
    (asserts! (or (is-eq tx-sender ARCHMAGE) (is-eq tx-sender (get enchanter forge-data))) ERR_FORBIDDEN_MAGIC)
    
    (map-set crystal-forges
      { forge-rune: forge-rune }
      (merge forge-data { is-awakened: false })
    )
    
    (ok true)
  )
)

;; Read-only functions

;; Get forge information by rune
(define-read-only (get-forge-info (forge-rune uint))
  (map-get? crystal-forges { forge-rune: forge-rune })
)

;; Get forge by enchanter
(define-read-only (get-enchanter-forge (enchanter principal))
  (match (map-get? enchanter-guild { enchanter: enchanter })
    enchanter-record (map-get? crystal-forges { forge-rune: (get forge-rune enchanter-record) })
    none
  )
)

;; Get enchantment information
(define-read-only (get-enchantment-info (spell-sigil uint))
  (map-get? enchantment-scrolls { spell-sigil: spell-sigil })
)

;; Get enchantment blessing
(define-read-only (get-spell-blessing (spell-sigil uint) (blessing-mage principal))
  (map-get? spell-blessings { spell-sigil: spell-sigil, blessing-mage: blessing-mage })
)

;; Get guild statistics
(define-read-only (get-guild-stats)
  {
    active-forges: (var-get active-forges),
    cast-enchantments: (var-get cast-enchantments),
    next-forge-rune: (var-get next-forge-rune),
    next-spell-sigil: (var-get next-spell-sigil)
  }
)

;; Get forge mana reserves
(define-read-only (get-mana-vault (forge-rune uint))
  (map-get? mana-vaults { forge-rune: forge-rune })
)

;; Check if enchantment is blessed
(define-read-only (is-enchantment-blessed (spell-sigil uint))
  (match (map-get? enchantment-scrolls { spell-sigil: spell-sigil })
    spell-data (get is-blessed spell-data)
    false
  )
)