;; English Auction Contract
;; A decentralized auction platform for digital assets

;; Error constants
(define-constant error-auction-not-found (err u800))
(define-constant error-auction-ended (err u801))
(define-constant error-bid-too-low (err u802))
(define-constant error-not-authorized (err u803))
(define-constant error-auction-active (err u804))
(define-constant error-no-bids (err u805))
(define-constant error-already-claimed (err u806))
(define-constant error-invalid-duration (err u807))

;; Constants
(define-constant auction-status-active u0)
(define-constant auction-status-ended u1)
(define-constant auction-status-claimed u2)
(define-constant minimum-bid-increment u100000)

;; Data variables
(define-data-var next-auction-id uint u0)

;; Data maps
(define-map auction-registry
  { auction-id: uint }
  {
    auction-seller: principal,
    item-name: (string-utf8 100),
    item-description: (string-utf8 300),
    initial-price: uint,
    current-highest-bid: uint,
    highest-bidder-address: (optional principal),
    end-block-height: uint,
    auction-status: uint,
    creation-block-height: uint,
    total-bid-count: uint
  }
)

(define-map bid-registry
  { auction-id: uint, bidder-principal: principal }
  {
    bid-amount: uint,
    block-timestamp: uint,
    is-outbid: bool
  }
)

(define-map bid-history-registry
  { auction-id: uint, bid-sequence-number: uint }
  {
    bidder-principal: principal,
    bid-amount: uint,
    block-timestamp: uint
  }
)

(define-map escrow-balance-registry
  { auction-id: uint, bidder-principal: principal }
  { escrow-amount: uint }
)

;; Create a new auction
(define-public (create-auction 
  (item-name (string-utf8 100))
  (item-description (string-utf8 300))
  (initial-price uint)
  (duration uint)
)
  (let
    (
      (auction-id (+ (var-get next-auction-id) u1))
      (end-block-height (+ block-height duration))
    )
    (asserts! (> initial-price u0) error-bid-too-low)
    (asserts! (> duration u0) error-invalid-duration)
    (asserts! (<= duration u52560) error-invalid-duration)
    
    (map-set auction-registry
      { auction-id: auction-id }
      {
        auction-seller: tx-sender,
        item-name: item-name,
        item-description: item-description,
        initial-price: initial-price,
        current-highest-bid: initial-price,
        highest-bidder-address: none,
        end-block-height: end-block-height,
        auction-status: auction-status-active,
        creation-block-height: block-height,
        total-bid-count: u0
      }
    )
    
    (var-set next-auction-id auction-id)
    (ok auction-id)
  )
)

;; Place a bid
(define-public (place-bid (auction-id uint) (bid-amount uint))
  (let
    (
      (auction-data (unwrap! (map-get? auction-registry { auction-id: auction-id }) error-auction-not-found))
      (current-highest-bid (get current-highest-bid auction-data))
      (minimum-bid (+ current-highest-bid minimum-bid-increment))
      (previous-highest-bidder (get highest-bidder-address auction-data))
      (existing-bid (map-get? bid-registry { auction-id: auction-id, bidder-principal: tx-sender }))
      (bid-sequence-number (+ (get total-bid-count auction-data) u1))
    )
    (asserts! (is-eq (get auction-status auction-data) auction-status-active) error-auction-ended)
    (asserts! (<= block-height (get end-block-height auction-data)) error-auction-ended)
    (asserts! (>= bid-amount minimum-bid) error-bid-too-low)
    (asserts! (not (is-eq tx-sender (get auction-seller auction-data))) error-not-authorized)
    (asserts! (>= (stx-get-balance tx-sender) bid-amount) error-bid-too-low)
    
    (try! (stx-transfer? bid-amount tx-sender (as-contract tx-sender)))
    
    (match previous-highest-bidder
      previous-bidder-address
        (try! (as-contract (stx-transfer? current-highest-bid tx-sender previous-bidder-address)))
      true
    )
    
    (match previous-highest-bidder
      previous-bidder-address
        (match (map-get? bid-registry { auction-id: auction-id, bidder-principal: previous-bidder-address })
          previous-bid-data
            (map-set bid-registry
              { auction-id: auction-id, bidder-principal: previous-bidder-address }
              (merge previous-bid-data { is-outbid: true })
            )
          true
        )
      true
    )
    
    (map-set bid-registry
      { auction-id: auction-id, bidder-principal: tx-sender }
      {
        bid-amount: bid-amount,
        block-timestamp: block-height,
        is-outbid: false
      }
    )
    
    (map-set bid-history-registry
      { auction-id: auction-id, bid-sequence-number: bid-sequence-number }
      {
        bidder-principal: tx-sender,
        bid-amount: bid-amount,
        block-timestamp: block-height
      }
    )
    
    (map-set auction-registry
      { auction-id: auction-id }
      (merge auction-data {
        current-highest-bid: bid-amount,
        highest-bidder-address: (some tx-sender),
        total-bid-count: bid-sequence-number
      })
    )
    
    (ok true)
  )
)