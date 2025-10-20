;; Mystic Oracle Prophecy System - Divine Revelation Distribution

;; Constants
(define-constant HIGH-PRIESTESS tx-sender)
(define-constant ERR-FORBIDDEN-RITUAL (err u300))
(define-constant ERR-SANCTUARY-CLOSED (err u301))
(define-constant ERR-PROPHECY-ACTIVE (err u302))
(define-constant ERR-INSUFFICIENT-OFFERINGS (err u303))
(define-constant ERR-NO-SEEKERS (err u304))
(define-constant ERR-RITUAL-EXPIRED (err u305))
(define-constant ERR-INVALID-INCANTATION (err u306))
(define-constant ERR-NOT-CHOSEN-ONE (err u307))
(define-constant ERR-BLESSING-CLAIMED (err u308))

;; Data Variables
(define-data-var sanctuary-active bool false)
(define-data-var offering-price uint u1000000)
(define-data-var revelation-block uint u0)
(define-data-var chosen-oracle (optional principal) none)
(define-data-var blessing-claimed bool false)
(define-data-var minimum-seekers uint u5)
(define-data-var max-visions-per-seeker uint u10)
(define-data-var temple-tithe-rate uint u5)

;; Maps
(define-map seeker-visions principal uint)
(define-map spirit-realm {position: uint} {seeker: principal})
(define-map seeker-positions principal uint)

;; Variables
(define-data-var total-seekers uint u0)
(define-data-var total-visions-granted uint u0)

;; Private Functions
(define-private (is-high-priestess)
  (is-eq tx-sender HIGH-PRIESTESS)
)

(define-private (is-sanctuary-open)
  (var-get sanctuary-active)
)

(define-private (inscribe-seeker (seeker-soul principal))
  (let (
    (current-seekers (var-get total-seekers))
    (next-position (+ current-seekers u1))
  )
    (map-insert spirit-realm {position: next-position} {seeker: seeker-soul})
    (map-insert seeker-positions seeker-soul next-position)
    (var-set total-seekers next-position)
  )
)

(define-private (divine-calculation (ethereal-seed uint))
  (let (
    (mystical-formula (+ (var-get total-seekers) ethereal-seed block-height))
    (chosen-position (mod mystical-formula (var-get total-seekers)))
  )
    (if (is-eq chosen-position u0)
      u1
      (+ chosen-position u1)
    )
  )
)

(define-private (calculate-temple-tithe (divine-sum uint))
  (/ (* divine-sum (var-get temple-tithe-rate)) u100)
)

;; Public Functions
(define-public (open-sanctuary (ritual-duration uint) (offering-cost uint) (min-seekers uint) (max-visions uint))
  (begin
    (asserts! (is-high-priestess) ERR-FORBIDDEN-RITUAL)
    (asserts! (not (is-sanctuary-open)) ERR-PROPHECY-ACTIVE)
    (asserts! (> ritual-duration u0) ERR-INVALID-INCANTATION)
    (asserts! (> offering-cost u0) ERR-INVALID-INCANTATION)
    (asserts! (>= min-seekers u2) ERR-INVALID-INCANTATION)
    (asserts! (> max-visions u0) ERR-INVALID-INCANTATION)
    (var-set sanctuary-active true)
    (var-set offering-price offering-cost)
    (var-set revelation-block (+ block-height ritual-duration))
    (var-set minimum-seekers min-seekers)
    (var-set max-visions-per-seeker max-visions)
    (var-set blessing-claimed false)
    (var-set total-seekers u0)
    (var-set total-visions-granted u0)
    (ok true)
  )
)

(define-public (request-visions (vision-count uint))
  (let (
    (truth-seeker tx-sender)
    (price (var-get offering-price))
    (total-offering (* price vision-count))
    (current-visions (default-to u0 (map-get? seeker-visions truth-seeker)))
    (new-vision-total (+ current-visions vision-count))
  )
    (asserts! (is-sanctuary-open) ERR-SANCTUARY-CLOSED)
    (asserts! (<= block-height (var-get revelation-block)) ERR-RITUAL-EXPIRED)
    (asserts! (>= (stx-get-balance truth-seeker) total-offering) ERR-INSUFFICIENT-OFFERINGS)
    (asserts! (<= new-vision-total (var-get max-visions-per-seeker)) ERR-INVALID-INCANTATION)
    (try! (stx-transfer? total-offering truth-seeker (as-contract tx-sender)))
    (map-set seeker-visions truth-seeker new-vision-total)
    (match (map-get? seeker-positions truth-seeker)
      position true
      (inscribe-seeker truth-seeker)
    )
    (var-set total-visions-granted (+ (var-get total-visions-granted) vision-count))
    (ok new-vision-total)
  )
)

(define-public (reveal-prophecy)
  (begin
    (asserts! (is-high-priestess) ERR-FORBIDDEN-RITUAL)
    (asserts! (is-sanctuary-open) ERR-SANCTUARY-CLOSED)
    (asserts! (>= block-height (var-get revelation-block)) ERR-SANCTUARY-CLOSED)
    (let (
      (seeker-count (var-get total-seekers))
      (divine-seed block-height)
    )
      (asserts! (>= seeker-count (var-get minimum-seekers)) ERR-NO-SEEKERS)
      (let (
        (blessed-position (divine-calculation divine-seed))
        (oracle-data (unwrap! (map-get? spirit-realm {position: blessed-position}) ERR-NO-SEEKERS))
      )
        (var-set chosen-oracle (some (get seeker oracle-data)))
        (var-set sanctuary-active false)
        (ok (get seeker oracle-data))
      )
    )
  )
)

(define-public (claim-divine-blessing)
  (let (
    (claimer tx-sender)
    (oracle (unwrap! (var-get chosen-oracle) ERR-NO-SEEKERS))
  )
    (asserts! (is-eq claimer oracle) ERR-NOT-CHOSEN-ONE)
    (asserts! (not (var-get blessing-claimed)) ERR-BLESSING-CLAIMED)
    (let (
      (total-blessings (var-get total-visions-granted))
      (temple-tithe (calculate-temple-tithe total-blessings))
      (oracle-reward (- total-blessings temple-tithe))
    )
      (try! (as-contract (stx-transfer? oracle-reward tx-sender oracle)))
      (var-set blessing-claimed true)
      (ok oracle-reward)
    )
  )
)

(define-read-only (get-offering-price)
  (ok (var-get offering-price))
)

(define-read-only (get-sanctuary-state)
  (ok {
    active: (var-get sanctuary-active),
    revelation-block: (var-get revelation-block),
    current-block: block-height,
    total-visions: (var-get total-visions-granted),
    seeker-count: (var-get total-seekers),
    minimum-seekers: (var-get minimum-seekers),
    max-visions-per-seeker: (var-get max-visions-per-seeker)
  })
)

(define-read-only (get-seeker-visions (seeker-soul principal))
  (ok (default-to u0 (map-get? seeker-visions seeker-soul)))
)

(define-read-only (get-chosen-oracle)
  (ok (var-get chosen-oracle))
)

(define-read-only (get-blessing-state)
  (ok {
    claimed: (var-get blessing-claimed),
    total-blessings: (var-get total-visions-granted)
  })
)

(define-public (collect-temple-tithe)
  (begin
    (asserts! (is-high-priestess) ERR-FORBIDDEN-RITUAL)
    (asserts! (not (is-sanctuary-open)) ERR-SANCTUARY-CLOSED)
    (asserts! (var-get blessing-claimed) ERR-BLESSING-CLAIMED)
    (let (
      (total-offerings (var-get total-visions-granted))
      (tithe-amount (calculate-temple-tithe total-offerings))
    )
      (try! (as-contract (stx-transfer? tithe-amount tx-sender HIGH-PRIESTESS)))
      (ok tithe-amount)
    )
  )
)

(define-public (close-sanctuary)
  (begin
    (asserts! (is-high-priestess) ERR-FORBIDDEN-RITUAL)
    (asserts! (is-sanctuary-open) ERR-SANCTUARY-CLOSED)
    (asserts! (< (var-get total-seekers) (var-get minimum-seekers)) ERR-INVALID-INCANTATION)
    (var-set sanctuary-active false)
    (ok true)
  )
)

(define-public (process-seeker-refund)
  (let (
    (seeker tx-sender)
    (vision-count (default-to u0 (map-get? seeker-visions seeker)))
    (refund-amount (* vision-count (var-get offering-price)))
  )
    (asserts! (not (is-sanctuary-open)) ERR-PROPHECY-ACTIVE)
    (asserts! (> vision-count u0) ERR-INVALID-INCANTATION)
    (try! (as-contract (stx-transfer? refund-amount tx-sender seeker)))
    (map-delete seeker-visions seeker)
    (map-delete seeker-positions seeker)
    (var-set total-visions-granted (- (var-get total-visions-granted) vision-count))
    (ok refund-amount)
  )
)