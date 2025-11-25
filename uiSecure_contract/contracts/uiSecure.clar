;; title: uiSecure
;; version: 1.0.0
;; summary: Registers app UI/UX design components as IP assets
;; description: Provides on-chain proof of prior art against synthetic interface plagiarism.
;;              Allows designers and developers to register their UI components with cryptographic
;;              proof of creation time and ownership.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-hash (err u104))

;; data vars
(define-data-var component-nonce uint u0)

;; data maps
;; Map to store UI component registrations
(define-map ui-components
    { component-id: uint }
    {
        owner: principal,
        component-hash: (buff 32),
        component-name: (string-ascii 100),
        description: (string-utf8 500),
        component-type: (string-ascii 50),
        registered-at: uint,
        metadata-uri: (optional (string-ascii 256))
    }
)

;; Map to track component hashes to prevent duplicates
(define-map hash-registry
    { component-hash: (buff 32) }
    { component-id: uint }
)

;; Map to track components by owner for easier lookup
(define-map owner-components
    { owner: principal, index: uint }
    { component-id: uint }
)

;; Map to track component count per owner
(define-map owner-component-count
    { owner: principal }
    { count: uint }
)

;; Map to store prior art challenges/disputes
(define-map prior-art-claims
    { claim-id: uint }
    {
        challenger: principal,
        challenged-component-id: uint,
        evidence-hash: (buff 32),
        claim-timestamp: uint,
        resolved: bool
    }
)

(define-data-var claim-nonce uint u0)

;; public functions

;; Register a new UI/UX component
(define-public (register-component
    (component-hash (buff 32))
    (component-name (string-ascii 100))
    (description (string-utf8 500))
    (component-type (string-ascii 50))
    (metadata-uri (optional (string-ascii 256))))

    (let
        (
            (component-id (+ (var-get component-nonce) u1))
            (owner tx-sender)
            (current-block stacks-block-height)
            (owner-count (default-to u0 (get count (map-get? owner-component-count { owner: owner }))))
        )

        ;; Check if hash is valid (not empty)
        (asserts! (> (len component-hash) u0) err-invalid-hash)

        ;; Check if component hash already exists
        (asserts! (is-none (map-get? hash-registry { component-hash: component-hash })) err-already-registered)

        ;; Store component data
        (map-set ui-components
            { component-id: component-id }
            {
                owner: owner,
                component-hash: component-hash,
                component-name: component-name,
                description: description,
                component-type: component-type,
                registered-at: current-block,
                metadata-uri: metadata-uri
            }
        )

        ;; Register hash to prevent duplicates
        (map-set hash-registry
            { component-hash: component-hash }
            { component-id: component-id }
        )

        ;; Track component for owner
        (map-set owner-components
            { owner: owner, index: owner-count }
            { component-id: component-id }
        )

        ;; Update owner component count
        (map-set owner-component-count
            { owner: owner }
            { count: (+ owner-count u1) }
        )

        ;; Increment global nonce
        (var-set component-nonce component-id)

        (ok component-id)
    )
)

;; Transfer ownership of a component
(define-public (transfer-component (component-id uint) (new-owner principal))
    (let
        (
            (component (unwrap! (map-get? ui-components { component-id: component-id }) err-not-found))
            (current-owner (get owner component))
        )

        ;; Only current owner can transfer
        (asserts! (is-eq tx-sender current-owner) err-unauthorized)

        ;; Update component owner
        (map-set ui-components
            { component-id: component-id }
            (merge component { owner: new-owner })
        )

        (ok true)
    )
)

;; File a prior art claim against a component
(define-public (file-prior-art-claim
    (challenged-component-id uint)
    (evidence-hash (buff 32)))

    (let
        (
            (claim-id (+ (var-get claim-nonce) u1))
            (component (unwrap! (map-get? ui-components { component-id: challenged-component-id }) err-not-found))
        )

        ;; Store the claim
        (map-set prior-art-claims
            { claim-id: claim-id }
            {
                challenger: tx-sender,
                challenged-component-id: challenged-component-id,
                evidence-hash: evidence-hash,
                claim-timestamp: stacks-block-height,
                resolved: false
            }
        )

        ;; Increment claim nonce
        (var-set claim-nonce claim-id)

        (ok claim-id)
    )
)

;; Update metadata URI for a component
(define-public (update-metadata-uri (component-id uint) (new-uri (string-ascii 256)))
    (let
        (
            (component (unwrap! (map-get? ui-components { component-id: component-id }) err-not-found))
            (owner (get owner component))
        )

        ;; Only owner can update metadata
        (asserts! (is-eq tx-sender owner) err-unauthorized)

        ;; Update metadata URI
        (map-set ui-components
            { component-id: component-id }
            (merge component { metadata-uri: (some new-uri) })
        )

        (ok true)
    )
)

;; read only functions

;; Get component details by ID
(define-read-only (get-component (component-id uint))
    (map-get? ui-components { component-id: component-id })
)

;; Get component ID by hash
(define-read-only (get-component-by-hash (component-hash (buff 32)))
    (match (map-get? hash-registry { component-hash: component-hash })
        entry (map-get? ui-components { component-id: (get component-id entry) })
        none
    )
)

;; Get component ownership info
(define-read-only (get-component-owner (component-id uint))
    (match (map-get? ui-components { component-id: component-id })
        component (some (get owner component))
        none
    )
)

;; Get total components registered by an owner
(define-read-only (get-owner-component-count (owner principal))
    (default-to u0 (get count (map-get? owner-component-count { owner: owner })))
)

;; Get component ID by owner and index
(define-read-only (get-owner-component-at-index (owner principal) (index uint))
    (map-get? owner-components { owner: owner, index: index })
)

;; Get prior art claim details
(define-read-only (get-prior-art-claim (claim-id uint))
    (map-get? prior-art-claims { claim-id: claim-id })
)

;; Check if a component hash is already registered
(define-read-only (is-hash-registered (component-hash (buff 32)))
    (is-some (map-get? hash-registry { component-hash: component-hash }))
)

;; Get total number of registered components
(define-read-only (get-total-components)
    (ok (var-get component-nonce))
)

;; Get total number of prior art claims
(define-read-only (get-total-claims)
    (ok (var-get claim-nonce))
)

;; Verify component registration timestamp (useful for prior art proof)
(define-read-only (verify-registration-time (component-id uint))
    (match (map-get? ui-components { component-id: component-id })
        component (some (get registered-at component))
        none
    )
)
