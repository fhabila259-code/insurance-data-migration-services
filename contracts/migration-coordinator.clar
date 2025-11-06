;; Insurance Data Migration Services Platform
;; Conversion platform with data extraction, mapping coordination, testing management, and validation

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-unauthorized (err u104))

;; Data Variables
(define-data-var service-active bool true)
(define-data-var total-migrations uint u0)

;; Data Maps
(define-map migration-projects
    { project-id: uint }
    {
        client-name: (string-ascii 100),
        source-system: (string-ascii 50),
        target-system: (string-ascii 50),
        record-count: uint,
        start-date: uint,
        status: (string-ascii 20),
        project-manager: principal
    }
)

(define-map data-extractions
    { extraction-id: uint }
    {
        project-id: uint,
        data-type: (string-ascii 50),
        records-extracted: uint,
        extraction-method: (string-ascii 30),
        completed-at: uint,
        extracted-by: principal
    }
)

(define-map field-mappings
    { mapping-id: uint }
    {
        project-id: uint,
        source-field: (string-ascii 100),
        target-field: (string-ascii 100),
        transformation-rule: (string-ascii 150),
        validated: bool,
        mapped-by: principal
    }
)

(define-map test-executions
    { test-id: uint }
    {
        project-id: uint,
        test-type: (string-ascii 50),
        records-tested: uint,
        passed-count: uint,
        failed-count: uint,
        executed-at: uint,
        tester: principal
    }
)

(define-map validation-results
    { validation-id: uint }
    {
        project-id: uint,
        validation-type: (string-ascii 50),
        accuracy-percentage: uint,
        issues-found: uint,
        resolved: bool,
        validated-at: uint
    }
)

;; Read-only functions
(define-read-only (get-project (project-id uint))
    (ok (map-get? migration-projects { project-id: project-id }))
)

(define-read-only (get-extraction (extraction-id uint))
    (ok (map-get? data-extractions { extraction-id: extraction-id }))
)

(define-read-only (get-mapping (mapping-id uint))
    (ok (map-get? field-mappings { mapping-id: mapping-id }))
)

(define-read-only (get-test (test-id uint))
    (ok (map-get? test-executions { test-id: test-id }))
)

(define-read-only (get-validation (validation-id uint))
    (ok (map-get? validation-results { validation-id: validation-id }))
)

(define-read-only (get-total-migrations)
    (ok (var-get total-migrations))
)

(define-read-only (is-service-active)
    (ok (var-get service-active))
)

;; Public functions
(define-public (create-project (project-id uint) (client-name (string-ascii 100)) (source-system (string-ascii 50)) (target-system (string-ascii 50)) (record-count uint))
    (let ((existing (map-get? migration-projects { project-id: project-id })))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none existing) err-already-exists)
        (var-set total-migrations (+ (var-get total-migrations) u1))
        (ok (map-set migration-projects
            { project-id: project-id }
            {
                client-name: client-name,
                source-system: source-system,
                target-system: target-system,
                record-count: record-count,
                start-date: stacks-block-height,
                status: "initiated",
                project-manager: tx-sender
            }
        ))
    )
)

(define-public (record-extraction (extraction-id uint) (project-id uint) (data-type (string-ascii 50)) (records-extracted uint) (extraction-method (string-ascii 30)))
    (begin
        (asserts! (is-some (map-get? migration-projects { project-id: project-id })) err-not-found)
        (ok (map-set data-extractions
            { extraction-id: extraction-id }
            {
                project-id: project-id,
                data-type: data-type,
                records-extracted: records-extracted,
                extraction-method: extraction-method,
                completed-at: stacks-block-height,
                extracted-by: tx-sender
            }
        ))
    )
)

(define-public (create-field-mapping (mapping-id uint) (project-id uint) (source-field (string-ascii 100)) (target-field (string-ascii 100)) (transformation-rule (string-ascii 150)))
    (begin
        (asserts! (is-some (map-get? migration-projects { project-id: project-id })) err-not-found)
        (ok (map-set field-mappings
            { mapping-id: mapping-id }
            {
                project-id: project-id,
                source-field: source-field,
                target-field: target-field,
                transformation-rule: transformation-rule,
                validated: false,
                mapped-by: tx-sender
            }
        ))
    )
)

(define-public (validate-mapping (mapping-id uint))
    (let ((mapping (unwrap! (map-get? field-mappings { mapping-id: mapping-id }) err-not-found)))
        (asserts! (or (is-eq tx-sender (get mapped-by mapping)) (is-eq tx-sender contract-owner)) err-unauthorized)
        (ok (map-set field-mappings
            { mapping-id: mapping-id }
            (merge mapping { validated: true })
        ))
    )
)

(define-public (execute-test (test-id uint) (project-id uint) (test-type (string-ascii 50)) (records-tested uint) (passed-count uint) (failed-count uint))
    (begin
        (asserts! (is-some (map-get? migration-projects { project-id: project-id })) err-not-found)
        (ok (map-set test-executions
            { test-id: test-id }
            {
                project-id: project-id,
                test-type: test-type,
                records-tested: records-tested,
                passed-count: passed-count,
                failed-count: failed-count,
                executed-at: stacks-block-height,
                tester: tx-sender
            }
        ))
    )
)

(define-public (record-validation (validation-id uint) (project-id uint) (validation-type (string-ascii 50)) (accuracy-percentage uint) (issues-found uint))
    (begin
        (asserts! (is-some (map-get? migration-projects { project-id: project-id })) err-not-found)
        (ok (map-set validation-results
            { validation-id: validation-id }
            {
                project-id: project-id,
                validation-type: validation-type,
                accuracy-percentage: accuracy-percentage,
                issues-found: issues-found,
                resolved: false,
                validated-at: stacks-block-height
            }
        ))
    )
)

(define-public (mark-validation-resolved (validation-id uint))
    (let ((validation (unwrap! (map-get? validation-results { validation-id: validation-id }) err-not-found)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set validation-results
            { validation-id: validation-id }
            (merge validation { resolved: true })
        ))
    )
)

(define-public (update-project-status (project-id uint) (new-status (string-ascii 20)))
    (let ((project (unwrap! (map-get? migration-projects { project-id: project-id }) err-not-found)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set migration-projects
            { project-id: project-id }
            (merge project { status: new-status })
        ))
    )
)

(define-public (toggle-service)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (var-set service-active (not (var-get service-active))))
    )
)

