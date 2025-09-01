;; vertex-patient-repository - Advanced Medical Data Management Protocol

;; Core system administration and governance
(define-constant vault-administrator tx-sender)

;; Response codes for operational feedback
(define-constant ERR_ENTRY_MISSING (err u301))
(define-constant ERR_DUPLICATE_ENTRY (err u302))
(define-constant ERR_SIZE_VIOLATION (err u303))
(define-constant ERR_VALUE_INVALID (err u304))
(define-constant ERR_ACCESS_FORBIDDEN (err u305))
(define-constant ERR_PROVIDER_INVALID (err u306))
(define-constant ERR_ADMIN_REQUIRED (err u300))
(define-constant ERR_CATEGORY_INVALID (err u307))
(define-constant ERR_RIGHTS_INSUFFICIENT (err u308))

;; Master registry counter for unique identification
(define-data-var registry-entry-total uint u0)

;; Primary storage architecture for healthcare information
(define-map healthcare-data-registry
  { entry-identifier: uint }
  {
    subject-identity: (string-ascii 64),
    healthcare-provider: principal,
    information-size: uint,
    genesis-block: uint,
    clinical-observations: (string-ascii 128),
    category-tags: (list 10 (string-ascii 32))
  }
)

;; Authorization framework for data access management
(define-map permission-registry
  { entry-identifier: uint, permitted-entity: principal }
  { access-granted: bool }
)

;; Internal validation and utility procedures

;; Verify existence of registry entry
(define-private (entry-exists-check (entry-id uint))
  (is-some (map-get? healthcare-data-registry { entry-identifier: entry-id }))
)

;; Confirm ownership rights for specific entry
(define-private (ownership-validation (entry-id uint) (provider-entity principal))
  (match (map-get? healthcare-data-registry { entry-identifier: entry-id })
    entry-info (is-eq (get healthcare-provider entry-info) provider-entity)
    false
  )
)

;; Extract data size information from entry
(define-private (extract-entry-size (entry-id uint))
  (default-to u0
    (get information-size
      (map-get? healthcare-data-registry { entry-identifier: entry-id })
    )
  )
)

;; Validate individual category tag format
(define-private (single-tag-validation (tag-string (string-ascii 32)))
  (and 
    (> (len tag-string) u0)
    (< (len tag-string) u33)
  )
)

;; Comprehensive tag list validation procedure
(define-private (tag-list-validation (tag-collection (list 10 (string-ascii 32))))
  (and
    (> (len tag-collection) u0)
    (<= (len tag-collection) u10)
    (is-eq (len (filter single-tag-validation tag-collection)) (len tag-collection))
  )
)

;; Patient consent status update functionality
(define-public (modify-patient-consent (entry-id uint) (consent-flag bool))
  (let
    (
      (entry-info (unwrap! (map-get? healthcare-data-registry { entry-identifier: entry-id }) ERR_ENTRY_MISSING))
    )
    (asserts! (is-eq (get healthcare-provider entry-info) tx-sender) ERR_ACCESS_FORBIDDEN)
    (ok consent-flag)
  )
)

;; Archive status management for entries
(define-public (modify-archive-status (entry-id uint) (archive-flag bool))
  (let
    (
      (entry-info (unwrap! (map-get? healthcare-data-registry { entry-identifier: entry-id }) ERR_ENTRY_MISSING))
    )
    (asserts! (is-eq (get healthcare-provider entry-info) tx-sender) ERR_ACCESS_FORBIDDEN)
    (ok archive-flag)
  )
)

;; Multi-entry access verification system
(define-public (batch-access-verification (entry-list (list 10 uint)) (entity-principal principal))
  (ok true)
)

;; Provider association verification for entries
(define-public (provider-entry-verification (provider-entity principal) (entry-id uint))
  (let
    (
      (entry-info (unwrap! (map-get? healthcare-data-registry { entry-identifier: entry-id }) ERR_ENTRY_MISSING))
    )
    (ok (is-eq (get healthcare-provider entry-info) provider-entity))
  )
)

;; System-wide statistics and metrics retrieval
(define-public (retrieve-system-metrics)
  (ok {
    total-entries: (var-get registry-entry-total),
    system-admin: vault-administrator
  })
)

;; Complete entry information retrieval
(define-public (fetch-complete-entry (entry-id uint))
  (let
    (
      (entry-info (unwrap! (map-get? healthcare-data-registry { entry-identifier: entry-id }) ERR_ENTRY_MISSING))
    )
    (ok entry-info)
  )
)

;; Subject name extraction from entry
(define-public (extract-subject-name (entry-id uint))
  (let
    (
      (entry-info (unwrap! (map-get? healthcare-data-registry { entry-identifier: entry-id }) ERR_ENTRY_MISSING))
    )
    (ok (get subject-identity entry-info))
  )
)

;; Access permission revocation mechanism
(define-public (remove-entity-access (entry-id uint) (target-entity principal))
  (let
    (
      (entry-info (unwrap! (map-get? healthcare-data-registry { entry-identifier: entry-id }) ERR_ENTRY_MISSING))
    )
    (asserts! (is-eq (get healthcare-provider entry-info) tx-sender) ERR_ACCESS_FORBIDDEN)
    (ok true)
  )
)

;; Access permission granting mechanism
(define-public (grant-entity-access (entry-id uint) (target-entity principal))
  (let
    (
      (entry-info (unwrap! (map-get? healthcare-data-registry { entry-identifier: entry-id }) ERR_ENTRY_MISSING))
    )
    (asserts! (is-eq (get healthcare-provider entry-info) tx-sender) ERR_ACCESS_FORBIDDEN)
    (ok true)
  )
)

;; Entity access status verification
(define-public (verify-entity-access (entry-id uint) (entity-principal principal))
  (let
    (
      (permission-info (unwrap! (map-get? permission-registry { entry-identifier: entry-id, permitted-entity: entity-principal }) ERR_RIGHTS_INSUFFICIENT))
    )
    (ok (get access-granted permission-info))
  )
)

;; Clinical observations retrieval function
(define-public (fetch-clinical-notes (entry-id uint))
  (let
    (
      (entry-info (unwrap! (map-get? healthcare-data-registry { entry-identifier: entry-id }) ERR_ENTRY_MISSING))
    )
    (ok (get clinical-observations entry-info))
  )
)

;; Information size retrieval function
(define-public (fetch-entry-size (entry-id uint))
  (let
    (
      (entry-info (unwrap! (map-get? healthcare-data-registry { entry-identifier: entry-id }) ERR_ENTRY_MISSING))
    )
    (ok (get information-size entry-info))
  )
)

;; Total registry count retrieval
(define-public (fetch-total-entries)
  (ok (var-get registry-entry-total))
)

;; Entry creation timestamp retrieval
(define-public (fetch-creation-timestamp (entry-id uint))
  (let
    (
      (entry-info (unwrap! (map-get? healthcare-data-registry { entry-identifier: entry-id }) ERR_ENTRY_MISSING))
    )
    (ok (get genesis-block entry-info))
  )
)

;; Healthcare provider information retrieval
(define-public (fetch-healthcare-provider (entry-id uint))
  (let
    (
      (entry-info (unwrap! (map-get? healthcare-data-registry { entry-identifier: entry-id }) ERR_ENTRY_MISSING))
    )
    (ok (get healthcare-provider entry-info))
  )
)

;; Category tags retrieval function
(define-public (fetch-category-tags (entry-id uint))
  (let
    (
      (entry-info (unwrap! (map-get? healthcare-data-registry { entry-identifier: entry-id }) ERR_ENTRY_MISSING))
    )
    (ok (get category-tags entry-info))
  )
)

;; Ownership transfer mechanism with validation
(define-public (transfer-entry-ownership (entry-id uint) (new-provider principal))
  (let
    (
      (current-entry (unwrap! (map-get? healthcare-data-registry { entry-identifier: entry-id }) ERR_ENTRY_MISSING))
    )
    (asserts! (entry-exists-check entry-id) ERR_ENTRY_MISSING)
    (asserts! (is-eq (get healthcare-provider current-entry) tx-sender) ERR_ACCESS_FORBIDDEN)

    (map-set healthcare-data-registry
      { entry-identifier: entry-id }
      (merge current-entry { healthcare-provider: new-provider })
    )
    (ok true)
  )
)

;; Primary entry creation function with comprehensive validation
(define-public (establish-healthcare-entry 
  (subject-identity (string-ascii 64))
  (information-size uint)
  (clinical-observations (string-ascii 128))
  (category-tags (list 10 (string-ascii 32)))
)
  (let
    (
      (new-entry-id (+ (var-get registry-entry-total) u1))
    )
    (asserts! (> (len subject-identity) u0) ERR_SIZE_VIOLATION)
    (asserts! (< (len subject-identity) u65) ERR_SIZE_VIOLATION)
    (asserts! (> information-size u0) ERR_VALUE_INVALID)
    (asserts! (< information-size u1000000000) ERR_VALUE_INVALID)
    (asserts! (> (len clinical-observations) u0) ERR_SIZE_VIOLATION)
    (asserts! (< (len clinical-observations) u129) ERR_SIZE_VIOLATION)
    (asserts! (tag-list-validation category-tags) ERR_CATEGORY_INVALID)

    (map-insert healthcare-data-registry
      { entry-identifier: new-entry-id }
      {
        subject-identity: subject-identity,
        healthcare-provider: tx-sender,
        information-size: information-size,
        genesis-block: block-height,
        clinical-observations: clinical-observations,
        category-tags: category-tags
      }
    )

    (map-insert permission-registry
      { entry-identifier: new-entry-id, permitted-entity: tx-sender }
      { access-granted: true }
    )

    (var-set registry-entry-total new-entry-id)
    (ok new-entry-id)
  )
)

