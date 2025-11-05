;; Logistics Startup Advisory Platform
;; Manages market entry strategy, operations setup, technology selection, and growth planning

(define-constant contract-owner tx-sender)
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-phase (err u103))

(define-data-var engagement-id-nonce uint u0)

(define-map consulting-engagements
  { engagement-id: uint }
  {
    startup: principal,
    company-name: (string-ascii 100),
    current-phase: (string-ascii 50),
    started-at: uint,
    target-launch-date: uint,
    status: (string-ascii 20)
  }
)

(define-map market-entry-strategies
  { engagement-id: uint }
  {
    target-market: (string-utf8 200),
    competitive-analysis: (string-utf8 500),
    entry-approach: (string-utf8 300),
    risk-assessment: uint,
    estimated-budget: uint
  }
)

(define-map operations-setup
  { engagement-id: uint }
  {
    facility-requirements: (string-utf8 300),
    staffing-plan: (string-utf8 300),
    process-design: (string-utf8 400),
    compliance-checklist: (string-utf8 300)
  }
)

(define-map technology-stack
  { engagement-id: uint, tech-id: uint }
  {
    category: (string-ascii 50),
    recommended-solution: (string-utf8 200),
    implementation-priority: uint,
    estimated-cost: uint,
    integration-complexity: (string-ascii 20)
  }
)

(define-map growth-plans
  { engagement-id: uint }
  {
    phase-one-milestones: (string-utf8 400),
    scaling-strategy: (string-utf8 400),
    funding-requirements: uint,
    projected-timeline: (string-utf8 200)
  }
)

(define-public (create-engagement (startup principal) (company (string-ascii 100)) (launch-date uint))
  (let
    (
      (new-engagement-id (+ (var-get engagement-id-nonce) u1))
    )
    (map-set consulting-engagements
      { engagement-id: new-engagement-id }
      {
        startup: startup,
        company-name: company,
        current-phase: "discovery",
        started-at: burn-block-height,
        target-launch-date: launch-date,
        status: "active"
      }
    )
    (var-set engagement-id-nonce new-engagement-id)
    (ok new-engagement-id)
  )
)

(define-public (set-market-entry-strategy (engagement-id uint) (market (string-utf8 200)) (analysis (string-utf8 500)) (approach (string-utf8 300)) (risk uint) (budget uint))
  (let
    (
      (engagement (unwrap! (map-get? consulting-engagements { engagement-id: engagement-id }) err-not-found))
    )
    (asserts! (is-eq (get startup engagement) tx-sender) err-unauthorized)
    (map-set market-entry-strategies
      { engagement-id: engagement-id }
      {
        target-market: market,
        competitive-analysis: analysis,
        entry-approach: approach,
        risk-assessment: risk,
        estimated-budget: budget
      }
    )
    (ok true)
  )
)

(define-public (configure-operations (engagement-id uint) (facilities (string-utf8 300)) (staffing (string-utf8 300)) (processes (string-utf8 400)) (compliance (string-utf8 300)))
  (let
    (
      (engagement (unwrap! (map-get? consulting-engagements { engagement-id: engagement-id }) err-not-found))
    )
    (asserts! (is-eq (get startup engagement) tx-sender) err-unauthorized)
    (map-set operations-setup
      { engagement-id: engagement-id }
      {
        facility-requirements: facilities,
        staffing-plan: staffing,
        process-design: processes,
        compliance-checklist: compliance
      }
    )
    (ok true)
  )
)

(define-public (add-technology-recommendation (engagement-id uint) (tech-id uint) (category (string-ascii 50)) (solution (string-utf8 200)) (priority uint) (cost uint) (complexity (string-ascii 20)))
  (let
    (
      (engagement (unwrap! (map-get? consulting-engagements { engagement-id: engagement-id }) err-not-found))
    )
    (asserts! (is-eq (get startup engagement) tx-sender) err-unauthorized)
    (map-set technology-stack
      { engagement-id: engagement-id, tech-id: tech-id }
      {
        category: category,
        recommended-solution: solution,
        implementation-priority: priority,
        estimated-cost: cost,
        integration-complexity: complexity
      }
    )
    (ok true)
  )
)

(define-public (define-growth-plan (engagement-id uint) (milestones (string-utf8 400)) (scaling (string-utf8 400)) (funding uint) (timeline (string-utf8 200)))
  (let
    (
      (engagement (unwrap! (map-get? consulting-engagements { engagement-id: engagement-id }) err-not-found))
    )
    (asserts! (is-eq (get startup engagement) tx-sender) err-unauthorized)
    (map-set growth-plans
      { engagement-id: engagement-id }
      {
        phase-one-milestones: milestones,
        scaling-strategy: scaling,
        funding-requirements: funding,
        projected-timeline: timeline
      }
    )
    (ok true)
  )
)

(define-public (update-engagement-phase (engagement-id uint) (new-phase (string-ascii 50)))
  (let
    (
      (engagement (unwrap! (map-get? consulting-engagements { engagement-id: engagement-id }) err-not-found))
    )
    (asserts! (is-eq (get startup engagement) tx-sender) err-unauthorized)
    (map-set consulting-engagements
      { engagement-id: engagement-id }
      (merge engagement { current-phase: new-phase })
    )
    (ok true)
  )
)

(define-read-only (get-engagement (engagement-id uint))
  (ok (map-get? consulting-engagements { engagement-id: engagement-id }))
)

(define-read-only (get-market-strategy (engagement-id uint))
  (ok (map-get? market-entry-strategies { engagement-id: engagement-id }))
)

(define-read-only (get-operations-plan (engagement-id uint))
  (ok (map-get? operations-setup { engagement-id: engagement-id }))
)

(define-read-only (get-technology-recommendation (engagement-id uint) (tech-id uint))
  (ok (map-get? technology-stack { engagement-id: engagement-id, tech-id: tech-id }))
)

(define-read-only (get-growth-plan (engagement-id uint))
  (ok (map-get? growth-plans { engagement-id: engagement-id }))
)

