;; Waste Manifest Tracker Contract
;; Tracks hazardous waste from generation through disposal with manifest documentation

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-quantity (err u105))
(define-constant err-not-authorized-party (err u106))
(define-constant err-manifest-not-ready (err u107))
(define-constant err-already-disposed (err u108))

;; Data Variables
(define-data-var generator-nonce uint u0)
(define-data-var manifest-nonce uint u0)
(define-data-var transporter-nonce uint u0)
(define-data-var facility-nonce uint u0)

;; Data Maps

;; Waste Generators
(define-map generators
    { generator-id: principal }
    {
        epa-id: (string-ascii 50),
        facility-name: (string-ascii 200),
        authorized: bool,
        registered-at: uint
    }
)

;; Transporters
(define-map transporters
    { transporter-id: principal }
    {
        company-name: (string-ascii 200),
        license-number: (string-ascii 50),
        authorized: bool,
        registered-at: uint
    }
)

;; Disposal Facilities
(define-map facilities
    { facility-id: principal }
    {
        facility-name: (string-ascii 200),
        epa-id: (string-ascii 50),
        authorized: bool,
        registered-at: uint
    }
)

;; Waste Manifests
(define-map manifests
    { manifest-id: uint }
    {
        generator: principal,
        waste-code: (string-ascii 10),
        quantity: uint,
        description: (string-ascii 500),
        generated-at: uint,
        status: (string-ascii 20),
        transporter: (optional principal),
        facility: (optional principal),
        transported-at: uint,
        received-at: uint,
        disposed-at: uint
    }
)

;; Transportation Records
(define-map transport-records
    { manifest-id: uint }
    {
        transporter: principal,
        pickup-at: uint,
        delivery-at: uint,
        route-notes: (string-ascii 300)
    }
)

;; Disposal Records
(define-map disposal-records
    { manifest-id: uint }
    {
        facility: principal,
        disposal-method: (string-ascii 100),
        disposal-date: uint,
        verified-by: principal,
        compliance-notes: (string-ascii 300)
    }
)

;; Admin Functions

(define-public (authorize-generator (generator principal) (epa-id (string-ascii 50)) (facility-name (string-ascii 200)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set generators
            { generator-id: generator }
            {
                epa-id: epa-id,
                facility-name: facility-name,
                authorized: true,
                registered-at: block-height
            }
        ))
    )
)

(define-public (authorize-transporter (transporter principal) (company-name (string-ascii 200)) (license-number (string-ascii 50)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set transporters
            { transporter-id: transporter }
            {
                company-name: company-name,
                license-number: license-number,
                authorized: true,
                registered-at: block-height
            }
        ))
    )
)

(define-public (authorize-facility (facility principal) (facility-name (string-ascii 200)) (epa-id (string-ascii 50)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set facilities
            { facility-id: facility }
            {
                facility-name: facility-name,
                epa-id: epa-id,
                authorized: true,
                registered-at: block-height
            }
        ))
    )
)

;; Read-Only Functions

(define-read-only (get-generator (generator-id principal))
    (map-get? generators { generator-id: generator-id })
)

(define-read-only (get-transporter (transporter-id principal))
    (map-get? transporters { transporter-id: transporter-id })
)

(define-read-only (get-facility (facility-id principal))
    (map-get? facilities { facility-id: facility-id })
)

(define-read-only (get-manifest (manifest-id uint))
    (map-get? manifests { manifest-id: manifest-id })
)

(define-read-only (get-transport-record (manifest-id uint))
    (map-get? transport-records { manifest-id: manifest-id })
)

(define-read-only (get-disposal-record (manifest-id uint))
    (map-get? disposal-records { manifest-id: manifest-id })
)

(define-read-only (is-authorized-generator (generator principal))
    (match (map-get? generators { generator-id: generator })
        gen-data (get authorized gen-data)
        false
    )
)

(define-read-only (is-authorized-transporter (transporter principal))
    (match (map-get? transporters { transporter-id: transporter })
        trans-data (get authorized trans-data)
        false
    )
)

(define-read-only (is-authorized-facility (facility principal))
    (match (map-get? facilities { facility-id: facility })
        fac-data (get authorized fac-data)
        false
    )
)

;; Public Functions

;; Create Waste Manifest
(define-public (create-manifest (waste-code (string-ascii 10)) (quantity uint) (description (string-ascii 500)))
    (let
        (
            (manifest-id (+ (var-get manifest-nonce) u1))
            (generator-data (unwrap! (map-get? generators { generator-id: tx-sender }) err-not-found))
        )
        (asserts! (get authorized generator-data) err-unauthorized)
        (asserts! (> quantity u0) err-invalid-quantity)
        (map-set manifests
            { manifest-id: manifest-id }
            {
                generator: tx-sender,
                waste-code: waste-code,
                quantity: quantity,
                description: description,
                generated-at: block-height,
                status: "generated",
                transporter: none,
                facility: none,
                transported-at: u0,
                received-at: u0,
                disposed-at: u0
            }
        )
        (var-set manifest-nonce manifest-id)
        (ok manifest-id)
    )
)

;; Record Waste Pickup by Transporter
(define-public (record-transport (manifest-id uint) (route-notes (string-ascii 300)))
    (let
        (
            (manifest (unwrap! (map-get? manifests { manifest-id: manifest-id }) err-not-found))
            (transporter-data (unwrap! (map-get? transporters { transporter-id: tx-sender }) err-not-found))
        )
        (asserts! (get authorized transporter-data) err-unauthorized)
        (asserts! (is-eq (get status manifest) "generated") err-invalid-status)
        (map-set manifests
            { manifest-id: manifest-id }
            (merge manifest {
                status: "in-transit",
                transporter: (some tx-sender),
                transported-at: block-height
            })
        )
        (map-set transport-records
            { manifest-id: manifest-id }
            {
                transporter: tx-sender,
                pickup-at: block-height,
                delivery-at: u0,
                route-notes: route-notes
            }
        )
        (ok true)
    )
)

;; Record Waste Receipt at Facility
(define-public (record-receipt (manifest-id uint))
    (let
        (
            (manifest (unwrap! (map-get? manifests { manifest-id: manifest-id }) err-not-found))
            (facility-data (unwrap! (map-get? facilities { facility-id: tx-sender }) err-not-found))
            (transport-rec (unwrap! (map-get? transport-records { manifest-id: manifest-id }) err-manifest-not-ready))
        )
        (asserts! (get authorized facility-data) err-unauthorized)
        (asserts! (is-eq (get status manifest) "in-transit") err-invalid-status)
        (map-set manifests
            { manifest-id: manifest-id }
            (merge manifest {
                status: "received",
                facility: (some tx-sender),
                received-at: block-height
            })
        )
        (map-set transport-records
            { manifest-id: manifest-id }
            (merge transport-rec { delivery-at: block-height })
        )
        (ok true)
    )
)

;; Verify Disposal
(define-public (verify-disposal (manifest-id uint) (disposal-method (string-ascii 100)) (compliance-notes (string-ascii 300)))
    (let
        (
            (manifest (unwrap! (map-get? manifests { manifest-id: manifest-id }) err-not-found))
            (facility-data (unwrap! (map-get? facilities { facility-id: tx-sender }) err-not-found))
        )
        (asserts! (get authorized facility-data) err-unauthorized)
        (asserts! (is-eq (get status manifest) "received") err-invalid-status)
        (asserts! (is-eq (some tx-sender) (get facility manifest)) err-unauthorized)
        (map-set manifests
            { manifest-id: manifest-id }
            (merge manifest {
                status: "disposed",
                disposed-at: block-height
            })
        )
        (map-set disposal-records
            { manifest-id: manifest-id }
            {
                facility: tx-sender,
                disposal-method: disposal-method,
                disposal-date: block-height,
                verified-by: tx-sender,
                compliance-notes: compliance-notes
            }
        )
        (ok true)
    )
)

;; Revoke Authorization
(define-public (revoke-generator (generator principal))
    (let
        (
            (gen-data (unwrap! (map-get? generators { generator-id: generator }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set generators
            { generator-id: generator }
            (merge gen-data { authorized: false })
        ))
    )
)

(define-public (revoke-transporter (transporter principal))
    (let
        (
            (trans-data (unwrap! (map-get? transporters { transporter-id: transporter }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set transporters
            { transporter-id: transporter }
            (merge trans-data { authorized: false })
        ))
    )
)

(define-public (revoke-facility (facility principal))
    (let
        (
            (fac-data (unwrap! (map-get? facilities { facility-id: facility }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set facilities
            { facility-id: facility }
            (merge fac-data { authorized: false })
        ))
    )
)


;; title: waste-manifest-tracker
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

