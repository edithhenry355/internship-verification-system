;; Internship Verification System
;; A decentralized platform for companies to issue and manage verifiable internship records

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-not-authorized (err u100))
(define-constant err-company-not-registered (err u101))
(define-constant err-company-already-registered (err u102))
(define-constant err-record-not-found (err u103))
(define-constant err-invalid-parameters (err u104))
(define-constant err-record-already-exists (err u105))
(define-constant err-not-record-owner (err u106))
(define-constant err-invalid-rating (err u107))
(define-constant err-invalid-dates (err u108))
(define-constant err-record-disputed (err u109))
(define-constant err-intern-not-found (err u110))

;; Data Variables
(define-data-var record-counter uint u0)
(define-data-var company-counter uint u0)
(define-data-var platform-fee uint u0)
(define-data-var admin-principal principal contract-owner)

;; Data Maps

;; Company registration and profile information
(define-map companies
    principal
    {
        company-name: (string-ascii 100),
        industry: (string-ascii 50),
        registration-block: uint,
        is-verified: bool,
        total-records-issued: uint,
        contact-info: (string-ascii 200)
    }
)

;; Main internship record storage
(define-map internship-records
    uint
    {
        record-id: uint,
        intern-principal: principal,
        company-principal: principal,
        position-title: (string-ascii 100),
        department: (string-ascii 50),
        start-date: uint,
        end-date: uint,
        duration-weeks: uint,
        performance-rating: uint,
        skills-acquired: (string-ascii 500),
        work-description: (string-ascii 1000),
        supervisor-notes: (string-ascii 500),
        is-disputed: bool,
        dispute-reason: (string-ascii 500),
        created-at: uint,
        last-updated: uint,
        verification-status: (string-ascii 20)
    }
)

;; Track records by intern for quick lookup
(define-map intern-records
    { intern: principal, index: uint }
    uint
)

;; Count of records per intern
(define-map intern-record-counts
    principal
    uint
)

;; Track records by company for quick lookup
(define-map company-issued-records
    { company: principal, index: uint }
    uint
)

;; Count of records issued by each company
(define-map company-record-counts
    principal
    uint
)

;; Track verification requests
(define-map verification-requests
    uint
    {
        requester: principal,
        record-id: uint,
        request-time: uint,
        verification-result: bool
    }
)

;; Dispute log for tracking issues
(define-map dispute-log
    uint
    {
        record-id: uint,
        disputer: principal,
        dispute-time: uint,
        reason: (string-ascii 500),
        resolved: bool
    }
)

;; Helper function to get next record ID
(define-private (get-next-record-id)
    (let
        ((current-id (var-get record-counter)))
        (var-set record-counter (+ current-id u1))
        current-id
    )
)

;; Helper function to get next company ID
(define-private (get-next-company-id)
    (let
        ((current-id (var-get company-counter)))
        (var-set company-counter (+ current-id u1))
        current-id
    )
)

;; Register a company on the platform
(define-public (register-company (company-name (string-ascii 100)) (industry (string-ascii 50)) (contact-info (string-ascii 200)))
    (let
        (
            (company-principal tx-sender)
        )
        ;; Check if company is already registered
        (asserts! (is-none (map-get? companies company-principal)) err-company-already-registered)
        ;; Validate input parameters
        (asserts! (> (len company-name) u0) err-invalid-parameters)
        (asserts! (> (len industry) u0) err-invalid-parameters)
        
        ;; Register the company
        (map-set companies
            company-principal
            {
                company-name: company-name,
                industry: industry,
                registration-block: stacks-block-height,
                is-verified: true,
                total-records-issued: u0,
                contact-info: contact-info
            }
        )
        (get-next-company-id)
        (ok true)
    )
)

;; Create a new internship record
(define-public (create-internship-record
    (intern-principal principal)
    (position-title (string-ascii 100))
    (department (string-ascii 50))
    (start-date uint)
    (end-date uint)
    (duration-weeks uint)
    (performance-rating uint)
    (skills-acquired (string-ascii 500))
    (work-description (string-ascii 1000))
    (supervisor-notes (string-ascii 500))
    )
    (let
        (
            (company-principal tx-sender)
            (record-id (get-next-record-id))
            (company-info (map-get? companies company-principal))
        )
        ;; Verify company is registered
        (asserts! (is-some company-info) err-company-not-registered)
        
        ;; Validate parameters
        (asserts! (> (len position-title) u0) err-invalid-parameters)
        (asserts! (> (len department) u0) err-invalid-parameters)
        (asserts! (<= performance-rating u10) err-invalid-rating)
        (asserts! (>= performance-rating u1) err-invalid-rating)
        (asserts! (< start-date end-date) err-invalid-dates)
        (asserts! (> duration-weeks u0) err-invalid-parameters)
        
        ;; Create the internship record
        (map-set internship-records
            record-id
            {
                record-id: record-id,
                intern-principal: intern-principal,
                company-principal: company-principal,
                position-title: position-title,
                department: department,
                start-date: start-date,
                end-date: end-date,
                duration-weeks: duration-weeks,
                performance-rating: performance-rating,
                skills-acquired: skills-acquired,
                work-description: work-description,
                supervisor-notes: supervisor-notes,
                is-disputed: false,
                dispute-reason: "",
                created-at: stacks-block-height,
                last-updated: stacks-block-height,
                verification-status: "verified"
            }
        )
        
        ;; Update intern record tracking
        (let
            (
                (intern-count (default-to u0 (map-get? intern-record-counts intern-principal)))
            )
            (map-set intern-records
                { intern: intern-principal, index: intern-count }
                record-id
            )
            (map-set intern-record-counts intern-principal (+ intern-count u1))
        )
        
        ;; Update company record tracking
        (let
            (
                (company-count (default-to u0 (map-get? company-record-counts company-principal)))
                (company-data (unwrap-panic company-info))
            )
            (map-set company-issued-records
                { company: company-principal, index: company-count }
                record-id
            )
            (map-set company-record-counts company-principal (+ company-count u1))
            
            ;; Update company total records issued
            (map-set companies
                company-principal
                (merge company-data { total-records-issued: (+ company-count u1) })
            )
        )
        
        (ok record-id)
    )
)

;; Update an existing internship record (only by issuing company)
(define-public (update-record-details
    (record-id uint)
    (work-description (string-ascii 1000))
    (supervisor-notes (string-ascii 500))
    (performance-rating uint)
    )
    (let
        (
            (record (map-get? internship-records record-id))
            (company-principal tx-sender)
        )
        ;; Check if record exists
        (asserts! (is-some record) err-record-not-found)
        
        (let
            (
                (record-data (unwrap-panic record))
            )
            ;; Verify caller is the company that issued the record
            (asserts! (is-eq company-principal (get company-principal record-data)) err-not-record-owner)
            ;; Verify record is not disputed
            (asserts! (not (get is-disputed record-data)) err-record-disputed)
            ;; Validate rating
            (asserts! (<= performance-rating u10) err-invalid-rating)
            (asserts! (>= performance-rating u1) err-invalid-rating)
            
            ;; Update the record
            (map-set internship-records
                record-id
                (merge record-data {
                    work-description: work-description,
                    supervisor-notes: supervisor-notes,
                    performance-rating: performance-rating,
                    last-updated: stacks-block-height
                })
            )
            (ok true)
        )
    )
)

;; Mark a record as disputed
(define-public (mark-record-disputed (record-id uint) (dispute-reason (string-ascii 500)))
    (let
        (
            (record (map-get? internship-records record-id))
            (disputer tx-sender)
        )
        ;; Check if record exists
        (asserts! (is-some record) err-record-not-found)
        
        (let
            (
                (record-data (unwrap-panic record))
            )
            ;; Verify caller is either the intern or the company
            (asserts! 
                (or 
                    (is-eq disputer (get intern-principal record-data))
                    (is-eq disputer (get company-principal record-data))
                )
                err-not-authorized
            )
            
            ;; Mark as disputed
            (map-set internship-records
                record-id
                (merge record-data {
                    is-disputed: true,
                    dispute-reason: dispute-reason,
                    last-updated: stacks-block-height,
                    verification-status: "disputed"
                })
            )
            
            ;; Log the dispute
            (map-set dispute-log
                record-id
                {
                    record-id: record-id,
                    disputer: disputer,
                    dispute-time: stacks-block-height,
                    reason: dispute-reason,
                    resolved: false
                }
            )
            (ok true)
        )
    )
)

;; Resolve a disputed record (admin only)
(define-public (resolve-dispute (record-id uint) (resolution-notes (string-ascii 500)))
    (let
        (
            (record (map-get? internship-records record-id))
            (dispute (map-get? dispute-log record-id))
        )
        ;; Only admin can resolve disputes
        (asserts! (is-eq tx-sender (var-get admin-principal)) err-not-authorized)
        ;; Check if record exists
        (asserts! (is-some record) err-record-not-found)
        
        (let
            (
                (record-data (unwrap-panic record))
                (dispute-data (unwrap-panic dispute))
            )
            ;; Update dispute log
            (map-set dispute-log
                record-id
                (merge dispute-data { resolved: true })
            )
            
            ;; Update record status
            (map-set internship-records
                record-id
                (merge record-data {
                    is-disputed: false,
                    verification-status: "verified",
                    supervisor-notes: resolution-notes,
                    last-updated: stacks-block-height
                })
            )
            (ok true)
        )
    )
)

;; Get internship record details
(define-read-only (get-internship-record (record-id uint))
    (map-get? internship-records record-id)
)

;; Get company information
(define-read-only (get-company-info (company-principal principal))
    (map-get? companies company-principal)
)

;; Get count of records for an intern
(define-read-only (get-intern-record-count (intern-principal principal))
    (ok (default-to u0 (map-get? intern-record-counts intern-principal)))
)

;; Get count of records issued by a company
(define-read-only (get-company-record-count (company-principal principal))
    (ok (default-to u0 (map-get? company-record-counts company-principal)))
)

;; Get a specific record ID for an intern by index
(define-read-only (get-intern-record-by-index (intern-principal principal) (index uint))
    (map-get? intern-records { intern: intern-principal, index: index })
)

;; Get a specific record ID issued by company by index
(define-read-only (get-company-record-by-index (company-principal principal) (index uint))
    (map-get? company-issued-records { company: company-principal, index: index })
)

;; Verify if a record is authentic and not disputed
(define-read-only (verify-record-authenticity (record-id uint))
    (match (map-get? internship-records record-id)
        record-data 
            (ok {
                is-authentic: true,
                is-disputed: (get is-disputed record-data),
                verification-status: (get verification-status record-data),
                company: (get company-principal record-data)
            })
        (ok {
            is-authentic: false,
            is-disputed: false,
            verification-status: "not-found",
            company: contract-owner
        })
    )
)

;; Check if a company is registered
(define-read-only (is-company-registered (company-principal principal))
    (ok (is-some (map-get? companies company-principal)))
)

;; Get total number of records in the system
(define-read-only (get-total-records)
    (ok (var-get record-counter))
)

;; Get total number of registered companies
(define-read-only (get-total-companies)
    (ok (var-get company-counter))
)

;; Get dispute information
(define-read-only (get-dispute-info (record-id uint))
    (map-get? dispute-log record-id)
)

;; Admin function to update platform settings
(define-public (update-admin (new-admin principal))
    (begin
        (asserts! (is-eq tx-sender (var-get admin-principal)) err-not-authorized)
        (var-set admin-principal new-admin)
        (ok true)
    )
)

;; Admin function to verify a company
(define-public (verify-company (company-principal principal))
    (let
        (
            (company-info (map-get? companies company-principal))
        )
        (asserts! (is-eq tx-sender (var-get admin-principal)) err-not-authorized)
        (asserts! (is-some company-info) err-company-not-registered)
        
        (let
            (
                (company-data (unwrap-panic company-info))
            )
            (map-set companies
                company-principal
                (merge company-data { is-verified: true })
            )
            (ok true)
        )
    )
)

;; title: internship-records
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

