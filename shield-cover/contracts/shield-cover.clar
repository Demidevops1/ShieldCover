;; ShieldCover - Decentralized Insurance Protocol
;; Provides peer-to-peer insurance coverage with automated claims processing
;; Supports multiple coverage types, risk pooling, and community governance

;; Error constants
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_POLICY_NOT_FOUND (err u101))
(define-constant ERR_INSUFFICIENT_COVERAGE (err u102))
(define-constant ERR_POLICY_EXPIRED (err u103))
(define-constant ERR_CLAIM_ALREADY_EXISTS (err u104))
(define-constant ERR_INVALID_PREMIUM (err u105))
(define-constant ERR_CLAIM_NOT_FOUND (err u106))
(define-constant ERR_INSUFFICIENT_POOL_FUNDS (err u107))

;; Contract constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant MIN_PREMIUM u100000) ;; 0.1 STX minimum premium
(define-constant MAX_COVERAGE_RATIO u10) ;; Max 10x coverage to premium ratio
(define-constant CLAIM_VOTING_PERIOD u1440) ;; 10 days for claim voting
(define-constant MIN_VOTES_REQUIRED u3) ;; Minimum votes needed for claim approval

;; Coverage types
(define-constant COVERAGE_HEALTH u1)
(define-constant COVERAGE_PROPERTY u2)
(define-constant COVERAGE_TRAVEL u3)
(define-constant COVERAGE_CYBER u4)

;; Insurance policies
(define-map insurance-policies
  { policy-id: uint }
  {
    holder: principal,
    coverage-type: uint,
    coverage-amount: uint,
    premium-paid: uint,
    start-date: uint,
    end-date: uint,
    is-active: bool,
    claims-filed: uint,
    risk-score: uint
  }
)

;; Insurance claims
(define-map insurance-claims
  { claim-id: uint }
  {
    policy-id: uint,
    claimant: principal,
    claim-amount: uint,
    claim-type: (string-ascii 32),
    evidence-hash: (buff 32),
    filed-at: uint,
    status: uint, ;; 0=pending, 1=approved, 2=rejected, 3=paid
    votes-for: uint,
    votes-against: uint,
    voting-deadline: uint
  }
)

;; Risk pool management
(define-map coverage-pools
  { coverage-type: uint }
  {
    total-premiums: uint,
    total-claims-paid: uint,
    active-policies: uint,
    pool-balance: uint,
    risk-multiplier: uint
  }
)

;; Voter participation in claim decisions
(define-map claim-votes
  { claim-id: uint, voter: principal }
  {
    vote: bool, ;; true = approve, false = reject
    voting-power: uint,
    voted-at: uint
  }
)

;; Policy holder assessments
(define-map risk-assessments
  { holder: principal, coverage-type: uint }
  {
    total-premiums-paid: uint,
    claims-filed: uint,
    claims-approved: uint,
    risk-score: uint,
    last-assessment: uint
  }
)

;; Global counters
(define-data-var next-policy-id uint u1)
(define-data-var next-claim-id uint u1)
(define-data-var total-active-policies uint u0)
(define-data-var total-claims-processed uint u0)

;; Read-only functions
(define-read-only (get-policy-info (policy-id uint))
  (map-get? insurance-policies { policy-id: policy-id })
)

(define-read-only (get-claim-info (claim-id uint))
  (map-get? insurance-claims { claim-id: claim-id })
)

(define-read-only (get-pool-info (coverage-type uint))
  (map-get? coverage-pools { coverage-type: coverage-type })
)

(define-read-only (get-risk-assessment (holder principal) (coverage-type uint))
  (map-get? risk-assessments { holder: holder, coverage-type: coverage-type })
)

(define-read-only (calculate-premium (coverage-amount uint) (coverage-type uint) (holder principal))
  (let
    (
      (pool (get-pool-info coverage-type))
      (risk-data (get-risk-assessment holder coverage-type))
      (base-premium (/ coverage-amount u100)) ;; 1% base rate
    )
    (match pool
      pool-data (match risk-data
        risk-info (let
          (
            (risk-multiplier (get risk-multiplier pool-data))
            (personal-risk (get risk-score risk-info))
            (adjusted-premium (* base-premium (+ risk-multiplier personal-risk)))
          )
          (if (>= adjusted-premium MIN_PREMIUM) adjusted-premium MIN_PREMIUM)
        )
        base-premium ;; No risk history
      )
      base-premium ;; No pool data
    )
  )
)

(define-read-only (is-policy-valid (policy-id uint))
  (match (get-policy-info policy-id)
    policy (and 
      (get is-active policy)
      (> (get end-date policy) block-height)
    )
    false
  )
)

;; Policy creation
(define-public (create-policy 
  (coverage-type uint)
  (coverage-amount uint)
  (duration-blocks uint))
  (let
    (
      (policy-id (var-get next-policy-id))
      (premium (calculate-premium coverage-amount coverage-type tx-sender))
      (end-date (+ block-height duration-blocks))
    )
    ;; Validate inputs
    (asserts! (> coverage-amount u0) ERR_INVALID_PREMIUM)
    (asserts! (<= coverage-type COVERAGE_CYBER) ERR_NOT_AUTHORIZED)
    (asserts! (>= duration-blocks u144) ERR_INVALID_PREMIUM) ;; Min 1 day
    (asserts! (<= (/ coverage-amount premium) MAX_COVERAGE_RATIO) ERR_INSUFFICIENT_COVERAGE)
    
    ;; Transfer premium to contract
    (try! (stx-transfer? premium tx-sender (as-contract tx-sender)))
    
    ;; Create policy
    (map-set insurance-policies
      { policy-id: policy-id }
      {
        holder: tx-sender,
        coverage-type: coverage-type,
        coverage-amount: coverage-amount,
        premium-paid: premium,
        start-date: block-height,
        end-date: end-date,
        is-active: true,
        claims-filed: u0,
        risk-score: u100 ;; Default risk score
      }
    )
    
    ;; Update pool data
    (let
      (
        (current-pool (default-to
          { total-premiums: u0, total-claims-paid: u0, active-policies: u0, 
            pool-balance: u0, risk-multiplier: u100 }
          (get-pool-info coverage-type)))
      )
      (map-set coverage-pools
        { coverage-type: coverage-type }
        {
          total-premiums: (+ (get total-premiums current-pool) premium),
          total-claims-paid: (get total-claims-paid current-pool),
          active-policies: (+ (get active-policies current-pool) u1),
          pool-balance: (+ (get pool-balance current-pool) premium),
          risk-multiplier: (get risk-multiplier current-pool)
        }
      )
    )
    
    ;; Update risk assessment
    (let
      (
        (current-risk (default-to
          { total-premiums-paid: u0, claims-filed: u0, claims-approved: u0, 
            risk-score: u100, last-assessment: block-height }
          (get-risk-assessment tx-sender coverage-type)))
      )
      (map-set risk-assessments
        { holder: tx-sender, coverage-type: coverage-type }
        (merge current-risk {
          total-premiums-paid: (+ (get total-premiums-paid current-risk) premium),
          last-assessment: block-height
        })
      )
    )
    
    ;; Update global counters
    (var-set next-policy-id (+ policy-id u1))
    (var-set total-active-policies (+ (var-get total-active-policies) u1))
    
    (ok policy-id)
  )
)

;; File insurance claim
(define-public (file-claim
  (policy-id uint)
  (claim-amount uint)
  (claim-type (string-ascii 32))
  (evidence-hash (buff 32)))
  (let
    (
      (claim-id (var-get next-claim-id))
      (policy (unwrap! (get-policy-info policy-id) ERR_POLICY_NOT_FOUND))
    )
    ;; Validate claim
    (asserts! (is-eq tx-sender (get holder policy)) ERR_NOT_AUTHORIZED)
    (asserts! (is-policy-valid policy-id) ERR_POLICY_EXPIRED)
    (asserts! (<= claim-amount (get coverage-amount policy)) ERR_INSUFFICIENT_COVERAGE)
    (asserts! (> claim-amount u0) ERR_INVALID_PREMIUM)
    
    ;; Create claim
    (map-set insurance-claims
      { claim-id: claim-id }
      {
        policy-id: policy-id,
        claimant: tx-sender,
        claim-amount: claim-amount,
        claim-type: claim-type,
        evidence-hash: evidence-hash,
        filed-at: block-height,
        status: u0, ;; Pending
        votes-for: u0,
        votes-against: u0,
        voting-deadline: (+ block-height CLAIM_VOTING_PERIOD)
      }
    )
    
    ;; Update policy
    (map-set insurance-policies
      { policy-id: policy-id }
      (merge policy { claims-filed: (+ (get claims-filed policy) u1) })
    )
    
    (var-set next-claim-id (+ claim-id u1))
    (ok claim-id)
  )
)

;; Vote on insurance claim
(define-public (vote-on-claim (claim-id uint) (approve bool))
  (let
    (
      (claim (unwrap! (get-claim-info claim-id) ERR_CLAIM_NOT_FOUND))
      (existing-vote (map-get? claim-votes { claim-id: claim-id, voter: tx-sender }))
    )
    ;; Validate voting conditions
    (asserts! (is-eq (get status claim) u0) ERR_CLAIM_NOT_FOUND) ;; Must be pending
    (asserts! (< block-height (get voting-deadline claim)) ERR_POLICY_EXPIRED)
    (asserts! (is-none existing-vote) ERR_CLAIM_ALREADY_EXISTS)
    
    ;; Record vote
    (map-set claim-votes
      { claim-id: claim-id, voter: tx-sender }
      {
        vote: approve,
        voting-power: u1, ;; Simple voting for now
        voted-at: block-height
      }
    )
    
    ;; Update claim vote counts
    (map-set insurance-claims
      { claim-id: claim-id }
      (merge claim {
        votes-for: (if approve (+ (get votes-for claim) u1) (get votes-for claim)),
        votes-against: (if approve (get votes-against claim) (+ (get votes-against claim) u1))
      })
    )
    
    (ok true)
  )
)

;; Process approved claims
(define-public (process-claim (claim-id uint))
  (let
    (
      (claim (unwrap! (get-claim-info claim-id) ERR_CLAIM_NOT_FOUND))
      (policy (unwrap! (get-policy-info (get policy-id claim)) ERR_POLICY_NOT_FOUND))
      (pool (unwrap! (get-pool-info (get coverage-type policy)) ERR_INSUFFICIENT_POOL_FUNDS))
      (total-votes (+ (get votes-for claim) (get votes-against claim)))
    )
    ;; Validate processing conditions
    (asserts! (>= total-votes MIN_VOTES_REQUIRED) ERR_INSUFFICIENT_COVERAGE)
    (asserts! (> (get votes-for claim) (get votes-against claim)) ERR_NOT_AUTHORIZED)
    (asserts! (>= (get pool-balance pool) (get claim-amount claim)) ERR_INSUFFICIENT_POOL_FUNDS)
    (asserts! (is-eq (get status claim) u0) ERR_CLAIM_ALREADY_EXISTS)
    
    ;; Transfer claim amount to claimant
    (try! (as-contract (stx-transfer? (get claim-amount claim) tx-sender (get claimant claim))))
    
    ;; Update claim status
    (map-set insurance-claims
      { claim-id: claim-id }
      (merge claim { status: u3 }) ;; Paid
    )
    
    ;; Update pool balance
    (map-set coverage-pools
      { coverage-type: (get coverage-type policy) }
      (merge pool {
        pool-balance: (- (get pool-balance pool) (get claim-amount claim)),
        total-claims-paid: (+ (get total-claims-paid pool) (get claim-amount claim))
      })
    )
    
    ;; Update risk assessment
    (let
      (
        (risk-data (unwrap! (get-risk-assessment (get claimant claim) (get coverage-type policy)) 
                           ERR_CLAIM_NOT_FOUND))
      )
      (map-set risk-assessments
        { holder: (get claimant claim), coverage-type: (get coverage-type policy) }
        (merge risk-data {
          claims-approved: (+ (get claims-approved risk-data) u1),
          risk-score: (+ (get risk-score risk-data) u10), ;; Increase risk after claim
          last-assessment: block-height
        })
      )
    )
    
    (var-set total-claims-processed (+ (var-get total-claims-processed) u1))
    (ok (get claim-amount claim))
  )
)