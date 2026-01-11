;; Cyberix - Tokenized Cybersecurity Credits System
;; A comprehensive smart contract for managing cybersecurity training credits and audit certifications

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_INVALID_INPUT (err u102))
(define-constant ERR_ALREADY_EXISTS (err u103))
(define-constant ERR_EXPIRED (err u104))
(define-constant ERR_INSUFFICIENT_CREDITS (err u105))
(define-constant ERR_INVALID_AUTHORITY (err u106))
(define-constant ERR_CANNOT_TRANSFER (err u107))
(define-constant ERR_INVALID_EXPIRATION (err u108))

;; Training credit types
(define-constant TRAINING_NETWORK_SECURITY "Network Security")
(define-constant TRAINING_WEB_APP_SECURITY "Web Application Security")
(define-constant TRAINING_INCIDENT_RESPONSE "Incident Response")
(define-constant TRAINING_PENETRATION_TESTING "Penetration Testing")
(define-constant TRAINING_COMPLIANCE "Compliance & Governance")

;; Audit certification levels
(define-constant AUDIT_LEVEL_BASIC "Basic")
(define-constant AUDIT_LEVEL_INTERMEDIATE "Intermediate")
(define-constant AUDIT_LEVEL_ADVANCED "Advanced")
(define-constant AUDIT_LEVEL_EXPERT "Expert")

;; Data Variables
(define-data-var next-credit-id uint u1)
(define-data-var next-audit-id uint u1)
(define-data-var contract-active bool true)

;; Data Maps

;; Training Credits Storage
(define-map training-credits
    uint ;; credit-id
    {
        owner: principal,
        training-type: (string-ascii 64),
        credits-earned: uint,
        issue-date: uint,
        expiration-date: uint,
        issuer: principal,
        is-active: bool,
        transferable: bool
    }
)

;; Audit Certifications Storage
(define-map audit-certifications
    uint ;; audit-id
    {
        auditor: principal,
        target-system: (string-ascii 128),
        certification-level: (string-ascii 32),
        completion-date: uint,
        issuing-authority: principal,
        is-valid: bool,
        audit-score: uint
    }
)

;; User Credit Balances by Training Type
(define-map user-credit-balances
    { user: principal, training-type: (string-ascii 64) }
    { total-credits: uint, active-credits: uint }
)

;; Authorized Issuers
(define-map authorized-issuers
    principal
    {
        is-authorized: bool,
        issuer-name: (string-ascii 64),
        certification-types: (list 10 (string-ascii 64)),
        added-date: uint
    }
)

;; Audit Authorities
(define-map audit-authorities
    principal
    {
        is-authorized: bool,
        authority-name: (string-ascii 64),
        max-certification-level: (string-ascii 32),
        added-date: uint
    }
)

;; User profiles to track overall stats
(define-map user-profiles
    principal
    {
        total-credits-earned: uint,
        total-audits-completed: uint,
        registration-date: uint,
        is-active: bool,
        reputation-score: uint
    }
)

;; Credit ownership tracking
(define-map credit-ownership
    uint ;; credit-id
    principal ;; owner
)

;; Audit ownership tracking
(define-map audit-ownership
    uint ;; audit-id
    principal ;; auditor
)

;; Private Functions

;; Check if user is contract owner
(define-private (is-contract-owner (user principal))
    (is-eq user CONTRACT_OWNER)
)

;; Check if contract is active
(define-private (is-contract-active)
    (var-get contract-active)
)

;; Check if issuer is authorized
(define-private (is-authorized-issuer (issuer principal))
    (match (map-get? authorized-issuers issuer)
        issuer-info (get is-authorized issuer-info)
        false
    )
)

;; Check if audit authority is authorized
(define-private (is-authorized-audit-authority (authority principal))
    (match (map-get? audit-authorities authority)
        authority-info (get is-authorized authority-info)
        false
    )
)

;; Check if training credit is valid and not expired
(define-private (is-credit-valid (credit-id uint))
    (match (map-get? training-credits credit-id)
        credit
        (and
            (get is-active credit)
            (> (get expiration-date credit) stacks-block-height)
        )
        false
    )
)

;; Update user credit balance
(define-private (update-user-credit-balance (user principal) (training-type (string-ascii 64)) (credits uint))
    (let
        (
            (current-balance (default-to { total-credits: u0, active-credits: u0 }
                (map-get? user-credit-balances { user: user, training-type: training-type })))
            (new-total (+ (get total-credits current-balance) credits))
            (new-active (+ (get active-credits current-balance) credits))
        )
        (map-set user-credit-balances
            { user: user, training-type: training-type }
            { total-credits: new-total, active-credits: new-active }
        )
    )
)

;; Update user profile
(define-private (update-user-profile (user principal) (credits-delta uint) (audits-delta uint))
    (let
        (
            (current-profile (default-to
                {
                    total-credits-earned: u0,
                    total-audits-completed: u0,
                    registration-date: stacks-block-height,
                    is-active: true,
                    reputation-score: u0
                }
                (map-get? user-profiles user)
            ))
            (new-credits (+ (get total-credits-earned current-profile) credits-delta))
            (new-audits (+ (get total-audits-completed current-profile) audits-delta))
            (new-reputation (+ (get reputation-score current-profile) (+ credits-delta (* audits-delta u10))))
        )
        (map-set user-profiles user
            (merge current-profile
                {
                    total-credits-earned: new-credits,
                    total-audits-completed: new-audits,
                    reputation-score: new-reputation
                }
            )
        )
    )
)

;; Generate next credit ID
(define-private (get-next-credit-id)
    (let ((current-id (var-get next-credit-id)))
        (var-set next-credit-id (+ current-id u1))
        current-id
    )
)

;; Generate next audit ID
(define-private (get-next-audit-id)
    (let ((current-id (var-get next-audit-id)))
        (var-set next-audit-id (+ current-id u1))
        current-id
    )
)

;; Public Functions

;; Initialize contract with owner as first authorized issuer
(define-public (initialize-contract)
    (begin
        (asserts! (is-contract-owner tx-sender) ERR_UNAUTHORIZED)
        (map-set authorized-issuers CONTRACT_OWNER
            {
                is-authorized: true,
                issuer-name: "Contract Owner",
                certification-types: (list TRAINING_NETWORK_SECURITY TRAINING_WEB_APP_SECURITY),
                added-date: stacks-block-height
            }
        )
        (map-set audit-authorities CONTRACT_OWNER
            {
                is-authorized: true,
                authority-name: "Primary Authority",
                max-certification-level: AUDIT_LEVEL_EXPERT,
                added-date: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Add authorized issuer
(define-public (add-authorized-issuer (issuer principal) (name (string-ascii 64)) (cert-types (list 10 (string-ascii 64))))
    (begin
        (asserts! (is-contract-owner tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-contract-active) ERR_UNAUTHORIZED)
        (map-set authorized-issuers issuer
            {
                is-authorized: true,
                issuer-name: name,
                certification-types: cert-types,
                added-date: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Add audit authority
(define-public (add-audit-authority (authority principal) (name (string-ascii 64)) (max-level (string-ascii 32)))
    (begin
        (asserts! (is-contract-owner tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-contract-active) ERR_UNAUTHORIZED)
        (map-set audit-authorities authority
            {
                is-authorized: true,
                authority-name: name,
                max-certification-level: max-level,
                added-date: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Issue training credit
(define-public (issue-training-credit
    (recipient principal)
    (training-type (string-ascii 64))
    (credits uint)
    (expiration-days uint)
)
    (let
        (
            (credit-id (get-next-credit-id))
            (expiration-date (+ stacks-block-height expiration-days))
        )
        (asserts! (is-authorized-issuer tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-contract-active) ERR_UNAUTHORIZED)
        (asserts! (> credits u0) ERR_INVALID_INPUT)
        (asserts! (> expiration-days u0) ERR_INVALID_EXPIRATION)
        
        ;; Create the training credit
        (map-set training-credits credit-id
            {
                owner: recipient,
                training-type: training-type,
                credits-earned: credits,
                issue-date: stacks-block-height,
                expiration-date: expiration-date,
                issuer: tx-sender,
                is-active: true,
                transferable: true
            }
        )
        
        ;; Set ownership
        (map-set credit-ownership credit-id recipient)
        
        ;; Update user balance and profile
        (update-user-credit-balance recipient training-type credits)
        (update-user-profile recipient credits u0)
        
        (ok credit-id)
    )
)

;; Complete security audit
(define-public (complete-audit
    (auditor principal)
    (target-system (string-ascii 128))
    (certification-level (string-ascii 32))
    (audit-score uint)
)
    (let
        (
            (audit-id (get-next-audit-id))
        )
        (asserts! (is-authorized-audit-authority tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-contract-active) ERR_UNAUTHORIZED)
        (asserts! (<= audit-score u100) ERR_INVALID_INPUT)
        
        ;; Create audit certification
        (map-set audit-certifications audit-id
            {
                auditor: auditor,
                target-system: target-system,
                certification-level: certification-level,
                completion-date: stacks-block-height,
                issuing-authority: tx-sender,
                is-valid: true,
                audit-score: audit-score
            }
        )
        
        ;; Set ownership
        (map-set audit-ownership audit-id auditor)
        
        ;; Update user profile
        (update-user-profile auditor u0 u1)
        
        (ok audit-id)
    )
)

;; Transfer training credits
(define-public (transfer-credits (credit-id uint) (new-owner principal))
    (let
        (
            (credit (unwrap! (map-get? training-credits credit-id) ERR_NOT_FOUND))
            (current-owner (unwrap! (map-get? credit-ownership credit-id) ERR_NOT_FOUND))
        )
        (asserts! (is-eq tx-sender current-owner) ERR_UNAUTHORIZED)
        (asserts! (get transferable credit) ERR_CANNOT_TRANSFER)
        (asserts! (is-credit-valid credit-id) ERR_EXPIRED)
        (asserts! (is-contract-active) ERR_UNAUTHORIZED)
        
        ;; Update ownership
        (map-set credit-ownership credit-id new-owner)
        
        ;; Update credit record
        (map-set training-credits credit-id
            (merge credit { owner: new-owner })
        )
        
        ;; Update balances
        (let
            (
                (training-type (get training-type credit))
                (credits (get credits-earned credit))
            )
            ;; Remove from old owner
            (let
                (
                    (old-balance (default-to { total-credits: u0, active-credits: u0 }
                        (map-get? user-credit-balances { user: current-owner, training-type: training-type })))
                )
                (map-set user-credit-balances
                    { user: current-owner, training-type: training-type }
                    { total-credits: (get total-credits old-balance), active-credits: (- (get active-credits old-balance) credits) }
                )
            )
            ;; Add to new owner
            (update-user-credit-balance new-owner training-type credits)
        )
        
        (ok true)
    )
)

;; Verify credit validity
(define-read-only (verify-credit (credit-id uint))
    (match (map-get? training-credits credit-id)
        credit
        (ok {
            is-valid: (is-credit-valid credit-id),
            owner: (get owner credit),
            training-type: (get training-type credit),
            credits: (get credits-earned credit),
            expiration: (get expiration-date credit),
            issuer: (get issuer credit)
        })
        ERR_NOT_FOUND
    )
)

;; Get user credit balance for specific training type
(define-read-only (get-user-credits (user principal) (training-type (string-ascii 64)))
    (ok (default-to { total-credits: u0, active-credits: u0 }
        (map-get? user-credit-balances { user: user, training-type: training-type })
    ))
)

;; Get user profile
(define-read-only (get-user-profile (user principal))
    (ok (map-get? user-profiles user))
)

;; Get audit certification details
(define-read-only (get-audit-certification (audit-id uint))
    (ok (map-get? audit-certifications audit-id))
)

;; Check if user has minimum credits for training type
(define-read-only (has-minimum-credits (user principal) (training-type (string-ascii 64)) (min-credits uint))
    (match (map-get? user-credit-balances { user: user, training-type: training-type })
        balance (ok (>= (get active-credits balance) min-credits))
        (ok false)
    )
)

;; Get training credit details
(define-read-only (get-training-credit (credit-id uint))
    (ok (map-get? training-credits credit-id))
)

;; Emergency pause contract (owner only)
(define-public (pause-contract)
    (begin
        (asserts! (is-contract-owner tx-sender) ERR_UNAUTHORIZED)
        (var-set contract-active false)
        (ok true)
    )
)

;; Unpause contract (owner only)
(define-public (unpause-contract)
    (begin
        (asserts! (is-contract-owner tx-sender) ERR_UNAUTHORIZED)
        (var-set contract-active true)
        (ok true)
    )
)

;; Get contract status
(define-read-only (get-contract-status)
    (ok {
        is-active: (var-get contract-active),
        next-credit-id: (var-get next-credit-id),
        next-audit-id: (var-get next-audit-id),
        owner: CONTRACT_OWNER
    })
)
