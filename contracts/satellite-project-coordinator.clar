;; Satellite Project Coordinator Contract
;; Manages international satellite projects with multi-nation collaboration, milestone tracking, and automated funding

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u500))
(define-constant ERR_PROJECT_NOT_FOUND (err u501))
(define-constant ERR_PARTNER_NOT_FOUND (err u502))
(define-constant ERR_MILESTONE_NOT_FOUND (err u503))
(define-constant ERR_INSUFFICIENT_FUNDS (err u504))
(define-constant ERR_INVALID_PARAMETERS (err u505))
(define-constant ERR_PROJECT_COMPLETED (err u506))
(define-constant ERR_MILESTONE_ALREADY_VERIFIED (err u507))
(define-constant ERR_PARTNER_ALREADY_EXISTS (err u508))

;; Project status constants
(define-constant STATUS_PROPOSED "PROPOSED")
(define-constant STATUS_APPROVED "APPROVED")
(define-constant STATUS_ACTIVE "ACTIVE")
(define-constant STATUS_COMPLETED "COMPLETED")
(define-constant STATUS_CANCELLED "CANCELLED")

;; Partner role constants
(define-constant ROLE_LEAD_AGENCY "LEAD_AGENCY")
(define-constant ROLE_FINANCIAL_PARTNER "FINANCIAL_PARTNER")
(define-constant ROLE_TECHNOLOGY_PROVIDER "TECHNOLOGY_PROVIDER")
(define-constant ROLE_RESEARCH_PARTNER "RESEARCH_PARTNER")
(define-constant ROLE_LAUNCH_PROVIDER "LAUNCH_PROVIDER")

;; Data Variables
(define-data-var next-project-id uint u1)
(define-data-var next-milestone-id uint u1)
(define-data-var next-resource-allocation-id uint u1)
(define-data-var total-active-projects uint u0)
(define-data-var total-funding-allocated uint u0)

;; Data Maps
(define-map satellite-projects
  { project-id: uint }
  {
    project-manager: principal,
    project-name: (string-ascii 200),
    description: (string-ascii 500),
    mission-objectives: (string-ascii 400),
    total-budget: uint,
    current-funding: uint,
    launch-date: uint,
    orbital-slot: (string-ascii 50),
    frequency-allocation: (string-ascii 100),
    project-status: (string-ascii 20),
    creation-block: uint,
    completion-block: uint,
    participating-nations: (list 10 (string-ascii 50)),
    technology-categories: (list 5 (string-ascii 50))
  }
)

(define-map project-partners
  { project-id: uint, partner-address: principal }
  {
    organization-name: (string-ascii 150),
    country: (string-ascii 50),
    partner-role: (string-ascii 30),
    contribution-amount: uint,
    contribution-type: (string-ascii 50),
    expertise-areas: (list 5 (string-ascii 50)),
    partnership-start: uint,
    is-active: bool,
    voting-weight: uint
  }
)

(define-map project-milestones
  { milestone-id: uint }
  {
    project-id: uint,
    milestone-name: (string-ascii 150),
    description: (string-ascii 400),
    target-completion: uint,
    actual-completion: uint,
    funding-release-amount: uint,
    milestone-status: (string-ascii 20),
    verification-requirements: (string-ascii 300),
    verified-by: (optional principal),
    verification-notes: (string-ascii 400)
  }
)

(define-map resource-allocations
  { allocation-id: uint }
  {
    project-id: uint,
    resource-type: (string-ascii 50),
    resource-description: (string-ascii 300),
    allocated-amount: uint,
    allocated-by: principal,
    allocation-date: uint,
    utilization-status: (string-ascii 20),
    recipient-partner: (optional principal)
  }
)

(define-map mission-planning
  { project-id: uint }
  {
    launch-window-start: uint,
    launch-window-end: uint,
    orbital-parameters: (string-ascii 200),
    mission-duration: uint,
    ground-stations: (list 5 (string-ascii 100)),
    data-sharing-agreements: (string-ascii 300),
    contingency-plans: (string-ascii 400),
    risk-assessment: (string-ascii 300)
  }
)

(define-map satellite-tracking
  { project-id: uint }
  {
    satellite-id: (string-ascii 50),
    current-orbital-position: (string-ascii 100),
    operational-status: (string-ascii 30),
    last-contact: uint,
    telemetry-data: (string-ascii 200),
    health-status: (string-ascii 20),
    mission-phase: (string-ascii 30)
  }
)

(define-map voting-records
  { project-id: uint, proposal-id: uint, voter: principal }
  {
    vote-type: (string-ascii 20),
    voting-weight: uint,
    vote-timestamp: uint,
    rationale: (string-ascii 200)
  }
)

(define-map funding-escrow
  { project-id: uint, milestone-id: uint }
  {
    escrow-amount: uint,
    release-conditions: (string-ascii 300),
    authorized-recipients: (list 3 principal),
    release-authorization: bool,
    released-amount: uint,
    release-timestamp: uint
  }
)

;; Helper Functions
(define-private (is-project-manager (project-id uint) (caller principal))
  (match (map-get? satellite-projects { project-id: project-id })
    project-data (is-eq (get project-manager project-data) caller)
    false
  )
)

(define-private (is-project-partner (project-id uint) (partner principal))
  (is-some (map-get? project-partners { project-id: project-id, partner-address: partner }))
)

(define-private (get-partner-voting-weight (project-id uint) (partner principal))
  (match (map-get? project-partners { project-id: project-id, partner-address: partner })
    partner-data (get voting-weight partner-data)
    u0
  )
)

(define-private (calculate-total-contribution (project-id uint))
  ;; Simplified calculation - in practice would iterate through all partners
  u0
)

;; Public Functions

;; Create new satellite project
(define-public (create-satellite-project
  (project-name (string-ascii 200))
  (description (string-ascii 500))
  (mission-objectives (string-ascii 400))
  (total-budget uint)
  (launch-date uint)
  (orbital-slot (string-ascii 50))
  (frequency-allocation (string-ascii 100))
  (participating-nations (list 10 (string-ascii 50)))
  (technology-categories (list 5 (string-ascii 50)))
)
  (let 
    (
      (project-id (var-get next-project-id))
      (project-manager tx-sender)
    )
    (asserts! (> total-budget u0) ERR_INVALID_PARAMETERS)
    (asserts! (> launch-date burn-block-height) ERR_INVALID_PARAMETERS)
    
    (map-set satellite-projects
      { project-id: project-id }
      {
        project-manager: project-manager,
        project-name: project-name,
        description: description,
        mission-objectives: mission-objectives,
        total-budget: total-budget,
        current-funding: u0,
        launch-date: launch-date,
        orbital-slot: orbital-slot,
        frequency-allocation: frequency-allocation,
        project-status: STATUS_PROPOSED,
        creation-block: burn-block-height,
        completion-block: u0,
        participating-nations: participating-nations,
        technology-categories: technology-categories
      }
    )
    
    ;; Add project manager as lead partner
    (map-set project-partners
      { project-id: project-id, partner-address: project-manager }
      {
        organization-name: "Lead Agency",
        country: "TBD",
        partner-role: ROLE_LEAD_AGENCY,
        contribution-amount: u0,
        contribution-type: "MANAGEMENT",
        expertise-areas: (list "PROJECT_MANAGEMENT"),
        partnership-start: burn-block-height,
        is-active: true,
        voting-weight: u30 ;; Lead agency gets 30% voting weight
      }
    )
    
    (var-set next-project-id (+ project-id u1))
    (ok project-id)
  )
)

;; Add partner to project
(define-public (add-project-partner
  (project-id uint)
  (partner-address principal)
  (organization-name (string-ascii 150))
  (country (string-ascii 50))
  (partner-role (string-ascii 30))
  (contribution-amount uint)
  (contribution-type (string-ascii 50))
  (expertise-areas (list 5 (string-ascii 50)))
  (voting-weight uint)
)
  (begin
    (asserts! (or (is-project-manager project-id tx-sender) (is-eq tx-sender CONTRACT_OWNER)) ERR_NOT_AUTHORIZED)
    (asserts! (is-some (map-get? satellite-projects { project-id: project-id })) ERR_PROJECT_NOT_FOUND)
    (asserts! (is-none (map-get? project-partners { project-id: project-id, partner-address: partner-address })) ERR_PARTNER_ALREADY_EXISTS)
    (asserts! (<= voting-weight u100) ERR_INVALID_PARAMETERS)
    
    (map-set project-partners
      { project-id: project-id, partner-address: partner-address }
      {
        organization-name: organization-name,
        country: country,
        partner-role: partner-role,
        contribution-amount: contribution-amount,
        contribution-type: contribution-type,
        expertise-areas: expertise-areas,
        partnership-start: burn-block-height,
        is-active: true,
        voting-weight: voting-weight
      }
    )
    
    (ok true)
  )
)

;; Create project milestone
(define-public (create-milestone
  (project-id uint)
  (milestone-name (string-ascii 150))
  (description (string-ascii 400))
  (target-completion uint)
  (funding-release-amount uint)
  (verification-requirements (string-ascii 300))
)
  (let 
    (
      (milestone-id (var-get next-milestone-id))
    )
    (asserts! (is-project-manager project-id tx-sender) ERR_NOT_AUTHORIZED)
    (asserts! (is-some (map-get? satellite-projects { project-id: project-id })) ERR_PROJECT_NOT_FOUND)
    (asserts! (> target-completion burn-block-height) ERR_INVALID_PARAMETERS)
    
    (map-set project-milestones
      { milestone-id: milestone-id }
      {
        project-id: project-id,
        milestone-name: milestone-name,
        description: description,
        target-completion: target-completion,
        actual-completion: u0,
        funding-release-amount: funding-release-amount,
        milestone-status: "PENDING",
        verification-requirements: verification-requirements,
        verified-by: none,
        verification-notes: ""
      }
    )
    
    ;; Set up funding escrow for milestone
    (map-set funding-escrow
      { project-id: project-id, milestone-id: milestone-id }
      {
        escrow-amount: funding-release-amount,
        release-conditions: verification-requirements,
        authorized-recipients: (list tx-sender),
        release-authorization: false,
        released-amount: u0,
        release-timestamp: u0
      }
    )
    
    (var-set next-milestone-id (+ milestone-id u1))
    (ok milestone-id)
  )
)

;; Verify milestone completion
(define-public (verify-milestone
  (milestone-id uint)
  (verification-notes (string-ascii 400))
)
  (match (map-get? project-milestones { milestone-id: milestone-id })
    milestone-data
    (begin
      (asserts! (or (is-project-partner (get project-id milestone-data) tx-sender) (is-eq tx-sender CONTRACT_OWNER)) ERR_NOT_AUTHORIZED)
      (asserts! (is-eq (get milestone-status milestone-data) "PENDING") ERR_MILESTONE_ALREADY_VERIFIED)
      
      (map-set project-milestones
        { milestone-id: milestone-id }
        (merge milestone-data 
          {
            actual-completion: burn-block-height,
            milestone-status: "VERIFIED",
            verified-by: (some tx-sender),
            verification-notes: verification-notes
          }
        )
      )
      
      ;; Authorize funding release
      (match (map-get? funding-escrow { project-id: (get project-id milestone-data), milestone-id: milestone-id })
        escrow-data
        (map-set funding-escrow
          { project-id: (get project-id milestone-data), milestone-id: milestone-id }
          (merge escrow-data { release-authorization: true, release-timestamp: burn-block-height })
        )
        false
      )
      
      (ok true)
    )
    ERR_MILESTONE_NOT_FOUND
  )
)

;; Release milestone funding
(define-public (release-milestone-funding
  (project-id uint)
  (milestone-id uint)
  (recipient principal)
)
  (match (map-get? funding-escrow { project-id: project-id, milestone-id: milestone-id })
    escrow-data
    (begin
      (asserts! (get release-authorization escrow-data) ERR_NOT_AUTHORIZED)
      (asserts! (is-eq (get released-amount escrow-data) u0) ERR_NOT_AUTHORIZED)
      
      ;; Transfer funds to recipient
      (try! (as-contract (stx-transfer? (get escrow-amount escrow-data) tx-sender recipient)))
      
      ;; Update escrow record
      (map-set funding-escrow
        { project-id: project-id, milestone-id: milestone-id }
        (merge escrow-data 
          {
            released-amount: (get escrow-amount escrow-data),
            release-timestamp: burn-block-height
          }
        )
      )
      
      ;; Update total funding allocated
      (var-set total-funding-allocated (+ (var-get total-funding-allocated) (get escrow-amount escrow-data)))
      
      (ok (get escrow-amount escrow-data))
    )
    ERR_PROJECT_NOT_FOUND
  )
)

;; Contribute funding to project
(define-public (contribute-funding (project-id uint) (amount uint))
  (begin
    (asserts! (> amount u0) ERR_INVALID_PARAMETERS)
    (asserts! (is-some (map-get? satellite-projects { project-id: project-id })) ERR_PROJECT_NOT_FOUND)
    
    ;; Transfer STX to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    ;; Update project funding
    (match (map-get? satellite-projects { project-id: project-id })
      project-data
      (map-set satellite-projects
        { project-id: project-id }
        (merge project-data { current-funding: (+ (get current-funding project-data) amount) })
      )
      false
    )
    
    (ok amount)
  )
)

;; Update satellite status
(define-public (update-satellite-status
  (project-id uint)
  (satellite-id (string-ascii 50))
  (operational-status (string-ascii 30))
  (orbital-position (string-ascii 100))
  (telemetry-data (string-ascii 200))
  (health-status (string-ascii 20))
  (mission-phase (string-ascii 30))
)
  (begin
    (asserts! (is-project-partner project-id tx-sender) ERR_NOT_AUTHORIZED)
    
    (map-set satellite-tracking
      { project-id: project-id }
      {
        satellite-id: satellite-id,
        current-orbital-position: orbital-position,
        operational-status: operational-status,
        last-contact: burn-block-height,
        telemetry-data: telemetry-data,
        health-status: health-status,
        mission-phase: mission-phase
      }
    )
    (ok true)
  )
)

;; Create mission plan
(define-public (create-mission-plan
  (project-id uint)
  (launch-window-start uint)
  (launch-window-end uint)
  (orbital-parameters (string-ascii 200))
  (mission-duration uint)
  (ground-stations (list 5 (string-ascii 100)))
  (data-sharing-agreements (string-ascii 300))
  (contingency-plans (string-ascii 400))
  (risk-assessment (string-ascii 300))
)
  (begin
    (asserts! (is-project-manager project-id tx-sender) ERR_NOT_AUTHORIZED)
    (asserts! (< launch-window-start launch-window-end) ERR_INVALID_PARAMETERS)
    
    (map-set mission-planning
      { project-id: project-id }
      {
        launch-window-start: launch-window-start,
        launch-window-end: launch-window-end,
        orbital-parameters: orbital-parameters,
        mission-duration: mission-duration,
        ground-stations: ground-stations,
        data-sharing-agreements: data-sharing-agreements,
        contingency-plans: contingency-plans,
        risk-assessment: risk-assessment
      }
    )
    (ok true)
  )
)

;; Approve project (multi-signature)
(define-public (approve-project (project-id uint))
  (begin
    (asserts! (is-project-partner project-id tx-sender) ERR_NOT_AUTHORIZED)
    
    (match (map-get? satellite-projects { project-id: project-id })
      project-data
      (begin
        (asserts! (is-eq (get project-status project-data) STATUS_PROPOSED) ERR_INVALID_PARAMETERS)
        
        (map-set satellite-projects
          { project-id: project-id }
          (merge project-data { project-status: STATUS_APPROVED })
        )
        
        (var-set total-active-projects (+ (var-get total-active-projects) u1))
        (ok true)
      )
      ERR_PROJECT_NOT_FOUND
    )
  )
)

;; Read-only Functions

;; Get project details
(define-read-only (get-project (project-id uint))
  (map-get? satellite-projects { project-id: project-id })
)

;; Get project partner
(define-read-only (get-project-partner (project-id uint) (partner-address principal))
  (map-get? project-partners { project-id: project-id, partner-address: partner-address })
)

;; Get milestone details
(define-read-only (get-milestone (milestone-id uint))
  (map-get? project-milestones { milestone-id: milestone-id })
)

;; Get mission plan
(define-read-only (get-mission-plan (project-id uint))
  (map-get? mission-planning { project-id: project-id })
)

;; Get satellite status
(define-read-only (get-satellite-status (project-id uint))
  (map-get? satellite-tracking { project-id: project-id })
)

;; Get funding escrow details
(define-read-only (get-funding-escrow (project-id uint) (milestone-id uint))
  (map-get? funding-escrow { project-id: project-id, milestone-id: milestone-id })
)

;; Get resource allocation
(define-read-only (get-resource-allocation (allocation-id uint))
  (map-get? resource-allocations { allocation-id: allocation-id })
)

;; Get global statistics
(define-read-only (get-global-stats)
  {
    total-active-projects: (var-get total-active-projects),
    total-funding-allocated: (var-get total-funding-allocated),
    next-project-id: (var-get next-project-id),
    next-milestone-id: (var-get next-milestone-id)
  }
)

;; Get next IDs
(define-read-only (get-next-project-id)
  (var-get next-project-id)
)

(define-read-only (get-next-milestone-id)
  (var-get next-milestone-id)
)

;; title: satellite-project-coordinator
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

