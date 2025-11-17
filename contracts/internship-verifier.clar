;; Internship Verification System
;; A blockchain-based platform for managing and verifying internship records

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-rating (err u105))
(define-constant err-program-full (err u106))
(define-constant err-invalid-duration (err u107))
(define-constant err-not-enrolled (err u108))
(define-constant err-already-completed (err u109))
(define-constant err-invalid-input (err u110))

;; Data Variables
(define-data-var organization-count uint u0)
(define-data-var program-count uint u0)
(define-data-var enrollment-count uint u0)
(define-data-var certificate-count uint u0)
(define-data-var dispute-count uint u0)

;; Data Maps

;; Organizations registry
(define-map organizations
  { org-id: uint }
  {
    admin: principal,
    name: (string-ascii 100),
    description: (string-ascii 500),
    verified: bool,
    active: bool,
    created-at: uint,
    programs-created: uint
  }
)

;; Organization lookup by admin address
(define-map org-admins
  { admin: principal }
  { org-id: uint }
)

;; Internship programs
(define-map programs
  { program-id: uint }
  {
    org-id: uint,
    title: (string-ascii 100),
    description: (string-ascii 500),
    duration-weeks: uint,
    compensation: uint,
    max-capacity: uint,
    current-enrollment: uint,
    required-skills: (string-ascii 200),
    active: bool,
    created-at: uint,
    start-date: uint,
    end-date: uint
  }
)

;; Enrollment records
(define-map enrollments
  { enrollment-id: uint }
  {
    program-id: uint,
    intern: principal,
    org-id: uint,
    status: (string-ascii 20),
    enrolled-at: uint,
    completed-at: uint,
    performance-score: uint,
    technical-rating: uint,
    communication-rating: uint,
    teamwork-rating: uint,
    initiative-rating: uint
  }
)

;; Intern to enrollment lookup
(define-map intern-enrollments
  { intern: principal, program-id: uint }
  { enrollment-id: uint }
)

;; Completion certificates
(define-map certificates
  { certificate-id: uint }
  {
    enrollment-id: uint,
    intern: principal,
    org-id: uint,
    program-id: uint,
    issued-at: uint,
    completion-date: uint,
    duration-weeks: uint,
    performance-score: uint,
    verified: bool,
    comments: (string-ascii 300)
  }
)

;; Certificate lookup by intern
(define-map intern-certificates
  { intern: principal, certificate-index: uint }
  { certificate-id: uint }
)

(define-map intern-certificate-count
  { intern: principal }
  { count: uint }
)

;; Disputes
(define-map disputes
  { dispute-id: uint }
  {
    certificate-id: uint,
    intern: principal,
    reason: (string-ascii 300),
    filed-at: uint,
    resolved: bool,
    resolution: (string-ascii 300),
    resolved-at: uint
  }
)

;; Public Functions

;; Register an organization
(define-public (register-organization (name (string-ascii 100)) (description (string-ascii 500)))
  (let
    (
      (org-id (+ (var-get organization-count) u1))
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? org-admins { admin: caller })) err-already-exists)
    (asserts! (> (len name) u0) err-invalid-input)
    
    (map-set organizations
      { org-id: org-id }
      {
        admin: caller,
        name: name,
        description: description,
        verified: false,
        active: true,
        created-at: stacks-block-height,
        programs-created: u0
      }
    )
    
    (map-set org-admins
      { admin: caller }
      { org-id: org-id }
    )
    
    (var-set organization-count org-id)
    (ok org-id)
  )
)

;; Verify an organization (only contract owner)
(define-public (verify-organization (org-id uint))
  (let
    (
      (org (unwrap! (map-get? organizations { org-id: org-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set organizations
      { org-id: org-id }
      (merge org { verified: true })
    )
    (ok true)
  )
)

;; Create internship program
(define-public (create-program 
    (title (string-ascii 100))
    (description (string-ascii 500))
    (duration-weeks uint)
    (compensation uint)
    (max-capacity uint)
    (required-skills (string-ascii 200))
    (start-date uint)
    (end-date uint)
  )
  (let
    (
      (caller tx-sender)
      (org-data (unwrap! (map-get? org-admins { admin: caller }) err-unauthorized))
      (org-id (get org-id org-data))
      (org (unwrap! (map-get? organizations { org-id: org-id }) err-not-found))
      (program-id (+ (var-get program-count) u1))
    )
    (asserts! (get active org) err-invalid-status)
    (asserts! (> duration-weeks u0) err-invalid-duration)
    (asserts! (> max-capacity u0) err-invalid-input)
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (< start-date end-date) err-invalid-input)
    
    (map-set programs
      { program-id: program-id }
      {
        org-id: org-id,
        title: title,
        description: description,
        duration-weeks: duration-weeks,
        compensation: compensation,
        max-capacity: max-capacity,
        current-enrollment: u0,
        required-skills: required-skills,
        active: true,
        created-at: stacks-block-height,
        start-date: start-date,
        end-date: end-date
      }
    )
    
    (map-set organizations
      { org-id: org-id }
      (merge org { programs-created: (+ (get programs-created org) u1) })
    )
    
    (var-set program-count program-id)
    (ok program-id)
  )
)

;; Apply for internship
(define-public (apply-to-program (program-id uint))
  (let
    (
      (caller tx-sender)
      (program (unwrap! (map-get? programs { program-id: program-id }) err-not-found))
      (enrollment-id (+ (var-get enrollment-count) u1))
    )
    (asserts! (get active program) err-invalid-status)
    (asserts! (< (get current-enrollment program) (get max-capacity program)) err-program-full)
    (asserts! (is-none (map-get? intern-enrollments { intern: caller, program-id: program-id })) err-already-exists)
    
    (map-set enrollments
      { enrollment-id: enrollment-id }
      {
        program-id: program-id,
        intern: caller,
        org-id: (get org-id program),
        status: "active",
        enrolled-at: stacks-block-height,
        completed-at: u0,
        performance-score: u0,
        technical-rating: u0,
        communication-rating: u0,
        teamwork-rating: u0,
        initiative-rating: u0
      }
    )
    
    (map-set intern-enrollments
      { intern: caller, program-id: program-id }
      { enrollment-id: enrollment-id }
    )
    
    (map-set programs
      { program-id: program-id }
      (merge program { current-enrollment: (+ (get current-enrollment program) u1) })
    )
    
    (var-set enrollment-count enrollment-id)
    (ok enrollment-id)
  )
)

;; Submit performance evaluation
(define-public (submit-evaluation
    (enrollment-id uint)
    (technical-rating uint)
    (communication-rating uint)
    (teamwork-rating uint)
    (initiative-rating uint)
  )
  (let
    (
      (caller tx-sender)
      (enrollment (unwrap! (map-get? enrollments { enrollment-id: enrollment-id }) err-not-found))
      (org-data (unwrap! (map-get? org-admins { admin: caller }) err-unauthorized))
      (org-id (get org-id org-data))
      (performance-score (/ (+ technical-rating communication-rating teamwork-rating initiative-rating) u4))
    )
    (asserts! (is-eq org-id (get org-id enrollment)) err-unauthorized)
    (asserts! (is-eq (get status enrollment) "active") err-invalid-status)
    (asserts! (and (<= technical-rating u100) (>= technical-rating u0)) err-invalid-rating)
    (asserts! (and (<= communication-rating u100) (>= communication-rating u0)) err-invalid-rating)
    (asserts! (and (<= teamwork-rating u100) (>= teamwork-rating u0)) err-invalid-rating)
    (asserts! (and (<= initiative-rating u100) (>= initiative-rating u0)) err-invalid-rating)
    
    (map-set enrollments
      { enrollment-id: enrollment-id }
      (merge enrollment {
        technical-rating: technical-rating,
        communication-rating: communication-rating,
        teamwork-rating: teamwork-rating,
        initiative-rating: initiative-rating,
        performance-score: performance-score
      })
    )
    (ok performance-score)
  )
)

;; Issue completion certificate
(define-public (issue-certificate
    (enrollment-id uint)
    (comments (string-ascii 300))
  )
  (let
    (
      (caller tx-sender)
      (enrollment (unwrap! (map-get? enrollments { enrollment-id: enrollment-id }) err-not-found))
      (org-data (unwrap! (map-get? org-admins { admin: caller }) err-unauthorized))
      (org-id (get org-id org-data))
      (certificate-id (+ (var-get certificate-count) u1))
      (intern (get intern enrollment))
      (program (unwrap! (map-get? programs { program-id: (get program-id enrollment) }) err-not-found))
      (current-cert-count (default-to u0 (get count (map-get? intern-certificate-count { intern: intern }))))
    )
    (asserts! (is-eq org-id (get org-id enrollment)) err-unauthorized)
    (asserts! (is-eq (get status enrollment) "active") err-invalid-status)
    (asserts! (> (get performance-score enrollment) u0) err-invalid-rating)
    
    (map-set enrollments
      { enrollment-id: enrollment-id }
      (merge enrollment {
        status: "completed",
        completed-at: stacks-block-height
      })
    )
    
    (map-set certificates
      { certificate-id: certificate-id }
      {
        enrollment-id: enrollment-id,
        intern: intern,
        org-id: org-id,
        program-id: (get program-id enrollment),
        issued-at: stacks-block-height,
        completion-date: stacks-block-height,
        duration-weeks: (get duration-weeks program),
        performance-score: (get performance-score enrollment),
        verified: true,
        comments: comments
      }
    )
    
    (map-set intern-certificates
      { intern: intern, certificate-index: current-cert-count }
      { certificate-id: certificate-id }
    )
    
    (map-set intern-certificate-count
      { intern: intern }
      { count: (+ current-cert-count u1) }
    )
    
    (var-set certificate-count certificate-id)
    (ok certificate-id)
  )
)

;; File a dispute
(define-public (file-dispute
    (certificate-id uint)
    (reason (string-ascii 300))
  )
  (let
    (
      (caller tx-sender)
      (certificate (unwrap! (map-get? certificates { certificate-id: certificate-id }) err-not-found))
      (dispute-id (+ (var-get dispute-count) u1))
    )
    (asserts! (is-eq caller (get intern certificate)) err-unauthorized)
    (asserts! (> (len reason) u0) err-invalid-input)
    
    (map-set disputes
      { dispute-id: dispute-id }
      {
        certificate-id: certificate-id,
        intern: caller,
        reason: reason,
        filed-at: stacks-block-height,
        resolved: false,
        resolution: "",
        resolved-at: u0
      }
    )
    
    (var-set dispute-count dispute-id)
    (ok dispute-id)
  )
)

;; Resolve dispute (contract owner only)
(define-public (resolve-dispute
    (dispute-id uint)
    (resolution (string-ascii 300))
  )
  (let
    (
      (dispute (unwrap! (map-get? disputes { dispute-id: dispute-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (get resolved dispute)) err-already-completed)
    
    (map-set disputes
      { dispute-id: dispute-id }
      (merge dispute {
        resolved: true,
        resolution: resolution,
        resolved-at: stacks-block-height
      })
    )
    (ok true)
  )
)

;; Deactivate program
(define-public (deactivate-program (program-id uint))
  (let
    (
      (caller tx-sender)
      (program (unwrap! (map-get? programs { program-id: program-id }) err-not-found))
      (org-data (unwrap! (map-get? org-admins { admin: caller }) err-unauthorized))
      (org-id (get org-id org-data))
    )
    (asserts! (is-eq org-id (get org-id program)) err-unauthorized)
    
    (map-set programs
      { program-id: program-id }
      (merge program { active: false })
    )
    (ok true)
  )
)

;; Read-only functions

;; Get organization details
(define-read-only (get-organization (org-id uint))
  (ok (map-get? organizations { org-id: org-id }))
)

;; Get organization by admin
(define-read-only (get-organization-by-admin (admin principal))
  (match (map-get? org-admins { admin: admin })
    org-data (ok (map-get? organizations { org-id: (get org-id org-data) }))
    (ok none)
  )
)

;; Get program details
(define-read-only (get-program (program-id uint))
  (ok (map-get? programs { program-id: program-id }))
)

;; Get enrollment details
(define-read-only (get-enrollment (enrollment-id uint))
  (ok (map-get? enrollments { enrollment-id: enrollment-id }))
)

;; Get enrollment by intern and program
(define-read-only (get-intern-enrollment (intern principal) (program-id uint))
  (match (map-get? intern-enrollments { intern: intern, program-id: program-id })
    enrollment-data (ok (map-get? enrollments { enrollment-id: (get enrollment-id enrollment-data) }))
    (ok none)
  )
)

;; Get certificate details
(define-read-only (get-certificate (certificate-id uint))
  (ok (map-get? certificates { certificate-id: certificate-id }))
)

;; Get intern's certificate by index
(define-read-only (get-intern-certificate (intern principal) (certificate-index uint))
  (match (map-get? intern-certificates { intern: intern, certificate-index: certificate-index })
    cert-data (ok (map-get? certificates { certificate-id: (get certificate-id cert-data) }))
    (ok none)
  )
)

;; Get intern's total certificates
(define-read-only (get-intern-certificate-count (intern principal))
  (ok (default-to u0 (get count (map-get? intern-certificate-count { intern: intern }))))
)

;; Get dispute details
(define-read-only (get-dispute (dispute-id uint))
  (ok (map-get? disputes { dispute-id: dispute-id }))
)

;; Verify certificate authenticity
(define-read-only (verify-certificate (certificate-id uint) (intern principal))
  (match (map-get? certificates { certificate-id: certificate-id })
    certificate
      (ok {
        valid: (and (is-eq (get intern certificate) intern) (get verified certificate)),
        performance-score: (get performance-score certificate),
        issued-at: (get issued-at certificate)
      })
    (ok { valid: false, performance-score: u0, issued-at: u0 })
  )
)

;; Get statistics
(define-read-only (get-system-stats)
  (ok {
    total-organizations: (var-get organization-count),
    total-programs: (var-get program-count),
    total-enrollments: (var-get enrollment-count),
    total-certificates: (var-get certificate-count),
    total-disputes: (var-get dispute-count)
  })
)

;; title: internship-verifier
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

