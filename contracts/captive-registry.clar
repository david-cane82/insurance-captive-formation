;; Captive Insurance Registry Contract
;; Manages captive insurance company formations with feasibility tracking and domicile selection

(define-map captives
  { captive-id: uint }
  {
    company-name: (string-ascii 128),
    parent-company: principal,
    domicile: (string-ascii 64),
    captive-type: (string-ascii 32),
    formation-status: (string-ascii 32),
    feasibility-score: uint,
    capital-requirement: uint,
    regulatory-status: (string-ascii 32),
    formation-date: uint
  }
)

(define-map regulatory-filings
  { captive-id: uint, filing-id: uint }
  {
    filing-type: (string-ascii 64),
    submission-date: uint,
    approval-status: (string-ascii 32),
    filed-by: principal,
    notes: (string-ascii 256)
  }
)

(define-data-var captive-counter uint u0)
(define-data-var filing-counter uint u0)

(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-status (err u102))
(define-constant err-invalid-score (err u103))

(define-public (register-captive 
  (company-name (string-ascii 128))
  (domicile (string-ascii 64))
  (captive-type (string-ascii 32))
  (capital-requirement uint))
  (let
    (
      (new-id (+ (var-get captive-counter) u1))
    )
    (map-set captives
      { captive-id: new-id }
      {
        company-name: company-name,
        parent-company: tx-sender,
        domicile: domicile,
        captive-type: captive-type,
        formation-status: "initiated",
        feasibility-score: u0,
        capital-requirement: capital-requirement,
        regulatory-status: "pending",
        formation-date: stacks-block-height
      }
    )
    (var-set captive-counter new-id)
    (ok new-id)
  )
)

(define-public (update-feasibility-score (captive-id uint) (score uint))
  (let
    (
      (captive (unwrap! (map-get? captives { captive-id: captive-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get parent-company captive)) err-unauthorized)
    (asserts! (<= score u100) err-invalid-score)
    (map-set captives
      { captive-id: captive-id }
      (merge captive { feasibility-score: score })
    )
    (ok true)
  )
)

(define-public (submit-regulatory-filing 
  (captive-id uint)
  (filing-type (string-ascii 64))
  (notes (string-ascii 256)))
  (let
    (
      (captive (unwrap! (map-get? captives { captive-id: captive-id }) err-not-found))
      (new-filing-id (+ (var-get filing-counter) u1))
    )
    (asserts! (is-eq tx-sender (get parent-company captive)) err-unauthorized)
    (map-set regulatory-filings
      { captive-id: captive-id, filing-id: new-filing-id }
      {
        filing-type: filing-type,
        submission-date: stacks-block-height,
        approval-status: "submitted",
        filed-by: tx-sender,
        notes: notes
      }
    )
    (var-set filing-counter new-filing-id)
    (ok new-filing-id)
  )
)

(define-public (update-formation-status (captive-id uint) (new-status (string-ascii 32)))
  (let
    (
      (captive (unwrap! (map-get? captives { captive-id: captive-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get parent-company captive)) err-unauthorized)
    (map-set captives
      { captive-id: captive-id }
      (merge captive { formation-status: new-status })
    )
    (ok true)
  )
)

(define-public (update-regulatory-status (captive-id uint) (filing-id uint) (status (string-ascii 32)))
  (let
    (
      (captive (unwrap! (map-get? captives { captive-id: captive-id }) err-not-found))
      (filing (unwrap! (map-get? regulatory-filings { captive-id: captive-id, filing-id: filing-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get parent-company captive)) err-unauthorized)
    (map-set regulatory-filings
      { captive-id: captive-id, filing-id: filing-id }
      (merge filing { approval-status: status })
    )
    (ok true)
  )
)

(define-read-only (get-captive (captive-id uint))
  (map-get? captives { captive-id: captive-id })
)

(define-read-only (get-regulatory-filing (captive-id uint) (filing-id uint))
  (map-get? regulatory-filings { captive-id: captive-id, filing-id: filing-id })
)

(define-read-only (get-captive-count)
  (ok (var-get captive-counter))
)


;; title: captive-registry
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

