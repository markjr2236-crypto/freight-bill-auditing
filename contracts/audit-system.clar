;; Freight Bill Audit System
;; Verifies invoices, validates rates, identifies errors, and processes refunds

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-processed (err u103))

(define-map freight-invoices
    { invoice-id: uint }
    {
        shipper: principal,
        carrier: (string-ascii 100),
        billed-amount: uint,
        submission-date: uint,
        audit-status: (string-ascii 20)
    }
)

(define-map rate-validations
    { invoice-id: uint }
    {
        expected-rate: uint,
        actual-rate: uint,
        rate-match: bool,
        validator: principal,
        validation-date: uint
    }
)

(define-map audit-findings
    { invoice-id: uint }
    {
        error-type: (string-ascii 100),
        error-amount: uint,
        auditor: principal,
        finding-date: uint,
        verified: bool
    }
)

(define-map refund-claims
    { claim-id: uint }
    {
        invoice-id: uint,
        claimant: principal,
        refund-amount: uint,
        claim-date: uint,
        status: (string-ascii 20),
        processed-amount: uint
    }
)

(define-data-var invoice-nonce uint u0)
(define-data-var claim-nonce uint u0)

(define-read-only (get-invoice (invoice-id uint))
    (map-get? freight-invoices { invoice-id: invoice-id })
)

(define-read-only (get-rate-validation (invoice-id uint))
    (map-get? rate-validations { invoice-id: invoice-id })
)

(define-read-only (get-audit-finding (invoice-id uint))
    (map-get? audit-findings { invoice-id: invoice-id })
)

(define-read-only (get-refund-claim (claim-id uint))
    (map-get? refund-claims { claim-id: claim-id })
)

(define-public (submit-invoice (carrier (string-ascii 100)) (billed-amount uint))
    (let
        (
            (new-invoice-id (+ (var-get invoice-nonce) u1))
        )
        (map-set freight-invoices
            { invoice-id: new-invoice-id }
            {
                shipper: tx-sender,
                carrier: carrier,
                billed-amount: billed-amount,
                submission-date: stacks-block-height,
                audit-status: "pending"
            }
        )
        (var-set invoice-nonce new-invoice-id)
        (ok new-invoice-id)
    )
)

(define-public (validate-rate (invoice-id uint) (expected-rate uint) (actual-rate uint))
    (let
        (
            (invoice-data (unwrap! (get-invoice invoice-id) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set rate-validations
            { invoice-id: invoice-id }
            {
                expected-rate: expected-rate,
                actual-rate: actual-rate,
                rate-match: (is-eq expected-rate actual-rate),
                validator: tx-sender,
                validation-date: stacks-block-height
            }
        )
        (ok (is-eq expected-rate actual-rate))
    )
)

(define-public (record-audit-finding 
    (invoice-id uint) 
    (error-type (string-ascii 100)) 
    (error-amount uint))
    (let
        (
            (invoice-data (unwrap! (get-invoice invoice-id) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set audit-findings
            { invoice-id: invoice-id }
            {
                error-type: error-type,
                error-amount: error-amount,
                auditor: tx-sender,
                finding-date: stacks-block-height,
                verified: false
            }
        )
        (map-set freight-invoices
            { invoice-id: invoice-id }
            (merge invoice-data { audit-status: "error-found" })
        )
        (ok true)
    )
)

(define-public (verify-finding (invoice-id uint))
    (let
        (
            (finding-data (unwrap! (get-audit-finding invoice-id) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set audit-findings
            { invoice-id: invoice-id }
            (merge finding-data { verified: true })
        )
        (ok true)
    )
)

(define-public (file-refund-claim (invoice-id uint) (refund-amount uint))
    (let
        (
            (new-claim-id (+ (var-get claim-nonce) u1))
            (invoice-data (unwrap! (get-invoice invoice-id) err-not-found))
            (finding-data (unwrap! (get-audit-finding invoice-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get shipper invoice-data)) err-unauthorized)
        (asserts! (get verified finding-data) err-unauthorized)
        (map-set refund-claims
            { claim-id: new-claim-id }
            {
                invoice-id: invoice-id,
                claimant: tx-sender,
                refund-amount: refund-amount,
                claim-date: stacks-block-height,
                status: "pending",
                processed-amount: u0
            }
        )
        (var-set claim-nonce new-claim-id)
        (ok new-claim-id)
    )
)

(define-public (process-refund (claim-id uint) (approved-amount uint))
    (let
        (
            (claim-data (unwrap! (get-refund-claim claim-id) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-eq (get status claim-data) "pending") err-already-processed)
        (map-set refund-claims
            { claim-id: claim-id }
            (merge claim-data { 
                status: "processed",
                processed-amount: approved-amount
            })
        )
        (ok true)
    )
)

(define-public (update-audit-status (invoice-id uint) (status (string-ascii 20)))
    (let
        (
            (invoice-data (unwrap! (get-invoice invoice-id) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set freight-invoices
            { invoice-id: invoice-id }
            (merge invoice-data { audit-status: status })
        )
        (ok true)
    )
)


;; title: audit-system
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

