;; Wellness AI Contract
;; Decentralized mental health support with privacy-preserving AI and community collaboration

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-USER-NOT-FOUND (err u101))
(define-constant ERR-INVALID-DATA (err u102))
(define-constant ERR-INSUFFICIENT-REPUTATION (err u103))
(define-constant ERR-MODEL-NOT-FOUND (err u104))
(define-constant ERR-RECOMMENDATION-NOT-FOUND (err u105))
(define-constant ERR-ALREADY-CONTRIBUTED (err u106))
(define-constant ERR-INVALID-CONTRIBUTION (err u107))
(define-constant ERR-RESEARCH-NOT-FOUND (err u108))
(define-constant ERR-ALREADY-REVIEWED (err u109))
(define-constant ERR-INSUFFICIENT-TOKENS (err u110))
(define-constant ERR-PRIVACY-VIOLATION (err u111))

;; Data Variables
(define-data-var user-counter uint u0)
(define-data-var model-counter uint u0)
(define-data-var recommendation-counter uint u0)
(define-data-var research-counter uint u0)
(define-data-var total-token-supply uint u0)

;; User Management Maps
(define-map users
    { user-id: uint }
    {
        address: principal,
        anonymous-id: (buff 32),
        privacy-level: uint,
        reputation-score: uint,
        total-contributions: uint,
        tokens-earned: uint,
        wellness-score: uint,
        created-at: uint,
        last-active: uint
    }
)

(define-map user-addresses
    { address: principal }
    { user-id: uint }
)

(define-map user-privacy-settings
    { user-id: uint }
    {
        data-sharing-level: uint,
        allow-research-participation: bool,
        anonymization-preference: uint,
        consent-for-ai-training: bool,
        data-retention-period: uint
    }
)

;; Data Contribution Maps
(define-map data-contributions
    { contribution-id: uint }
    {
        contributor-id: uint,
        data-type: (string-ascii 50),
        data-hash: (buff 32),
        quality-score: uint,
        privacy-level: uint,
        validation-status: (string-ascii 20),
        tokens-rewarded: uint,
        contribution-date: uint
    }
)

(define-map user-contributions
    { user-id: uint, contribution-date: uint }
    {
        mood-score: uint,
        stress-level: uint,
        sleep-quality: uint,
        exercise-minutes: uint,
        social-interactions: uint,
        medication-adherence: uint,
        therapy-sessions: uint,
        wellness-activities: uint
    }
)

;; AI Model Management Maps
(define-map ai-models
    { model-id: uint }
    {
        model-type: (string-ascii 50),
        version: uint,
        accuracy-score: uint,
        training-data-size: uint,
        validation-score: uint,
        deployment-status: (string-ascii 20),
        created-by: uint,
        created-at: uint,
        last-updated: uint
    }
)

(define-map model-performance
    { model-id: uint, metric-type: (string-ascii 30) }
    {
        metric-value: uint,
        measurement-date: uint,
        validation-count: uint
    }
)

;; Recommendation System Maps
(define-map wellness-recommendations
    { recommendation-id: uint }
    {
        user-id: uint,
        model-id: uint,
        recommendation-type: (string-ascii 50),
        recommendation-text: (string-ascii 500),
        confidence-score: uint,
        evidence-level: uint,
        implementation-difficulty: uint,
        expected-impact: uint,
        created-at: uint,
        user-feedback: uint
    }
)

(define-map recommendation-feedback
    { recommendation-id: uint, user-id: uint }
    {
        helpfulness-score: uint,
        implementation-success: bool,
        side-effects-reported: bool,
        feedback-text: (string-ascii 300),
        feedback-date: uint
    }
)

;; Research & Peer Review Maps
(define-map research-contributions
    { research-id: uint }
    {
        researcher-id: uint,
        research-type: (string-ascii 50),
        title: (string-ascii 100),
        abstract: (string-ascii 1000),
        methodology-hash: (buff 32),
        results-hash: (buff 32),
        peer-review-status: (string-ascii 20),
        validation-score: uint,
        tokens-rewarded: uint,
        submission-date: uint
    }
)

(define-map peer-reviews
    { research-id: uint, reviewer-id: uint }
    {
        review-score: uint,
        methodology-rating: uint,
        validity-rating: uint,
        significance-rating: uint,
        review-comments: (string-ascii 500),
        review-date: uint,
        tokens-earned: uint
    }
)

;; Token & Incentive Maps
(define-map user-tokens
    { user-id: uint }
    { token-balance: uint }
)

(define-map token-transactions
    { transaction-id: uint }
    {
        from-user: uint,
        to-user: uint,
        amount: uint,
        transaction-type: (string-ascii 30),
        description: (string-ascii 200),
        timestamp: uint
    }
)

;; Public Functions

;; Register a new user with privacy preferences
(define-public (register-user
    (anonymous-id (buff 32))
    (privacy-level uint)
    (data-sharing-level uint)
    (allow-research-participation bool)
)
    (let 
        (
            (new-user-id (+ (var-get user-counter) u1))
            (caller tx-sender)
        )
        (asserts! (is-none (map-get? user-addresses { address: caller })) ERR-INVALID-DATA)
        
        ;; Create user record
        (map-set users
            { user-id: new-user-id }
            {
                address: caller,
                anonymous-id: anonymous-id,
                privacy-level: privacy-level,
                reputation-score: u100,
                total-contributions: u0,
                tokens-earned: u0,
                wellness-score: u50,
                created-at: block-height,
                last-active: block-height
            }
        )
        
        ;; Map address to user ID
        (map-set user-addresses { address: caller } { user-id: new-user-id })
        
        ;; Set privacy preferences
        (map-set user-privacy-settings
            { user-id: new-user-id }
            {
                data-sharing-level: data-sharing-level,
                allow-research-participation: allow-research-participation,
                anonymization-preference: u2,
                consent-for-ai-training: true,
                data-retention-period: u365
            }
        )
        
        ;; Initialize token balance
        (map-set user-tokens
            { user-id: new-user-id }
            { token-balance: u10 } ;; Initial welcome tokens
        )
        
        (var-set user-counter new-user-id)
        (var-set total-token-supply (+ (var-get total-token-supply) u10))
        (ok new-user-id)
    )
)

;; Contribute mental health data
(define-public (contribute-wellness-data
    (mood-score uint)
    (stress-level uint)
    (sleep-quality uint)
    (exercise-minutes uint)
    (social-interactions uint)
    (medication-adherence uint)
    (therapy-sessions uint)
    (wellness-activities uint)
)
    (let 
        (
            (user-info (unwrap! (get-user-by-address tx-sender) ERR-USER-NOT-FOUND))
            (user-id (get user-id user-info))
            (contribution-date block-height)
            (quality-score (calculate-data-quality mood-score stress-level sleep-quality exercise-minutes))
            (token-reward (/ quality-score u10))
        )
        ;; Validate data ranges
        (asserts! (and (<= mood-score u100) (<= stress-level u100) (<= sleep-quality u100)) ERR-INVALID-DATA)
        (asserts! (<= exercise-minutes u1440) ERR-INVALID-DATA) ;; Max 24 hours
        
        ;; Record contribution
        (map-set user-contributions
            { user-id: user-id, contribution-date: contribution-date }
            {
                mood-score: mood-score,
                stress-level: stress-level,
                sleep-quality: sleep-quality,
                exercise-minutes: exercise-minutes,
                social-interactions: social-interactions,
                medication-adherence: medication-adherence,
                therapy-sessions: therapy-sessions,
                wellness-activities: wellness-activities
            }
        )
        
        ;; Update user stats
        (let 
            (
                (user (unwrap-panic (map-get? users { user-id: user-id })))
            )
            (map-set users
                { user-id: user-id }
                (merge user 
                    {
                        total-contributions: (+ (get total-contributions user) u1),
                        tokens-earned: (+ (get tokens-earned user) token-reward),
                        last-active: block-height
                    }
                )
            )
        )
        
        ;; Reward tokens
        (reward-tokens user-id token-reward "data-contribution")
        (ok token-reward)
    )
)

;; Generate personalized wellness recommendation
(define-public (generate-recommendation
    (model-id uint)
    (recommendation-type (string-ascii 50))
)
    (let 
        (
            (user-info (unwrap! (get-user-by-address tx-sender) ERR-USER-NOT-FOUND))
            (user-id (get user-id user-info))
            (model (unwrap! (map-get? ai-models { model-id: model-id }) ERR-MODEL-NOT-FOUND))
            (new-recommendation-id (+ (var-get recommendation-counter) u1))
        )
        (asserts! (is-eq (get deployment-status model) "active") ERR-MODEL-NOT-FOUND)
        
        ;; Generate recommendation based on user data and model
        (let 
            (
                (recommendation-text (generate-recommendation-text user-id model-id recommendation-type))
                (confidence-score (calculate-confidence-score user-id model-id))
                (evidence-level (get-evidence-level recommendation-type))
            )
            (map-set wellness-recommendations
                { recommendation-id: new-recommendation-id }
                {
                    user-id: user-id,
                    model-id: model-id,
                    recommendation-type: recommendation-type,
                    recommendation-text: recommendation-text,
                    confidence-score: confidence-score,
                    evidence-level: evidence-level,
                    implementation-difficulty: u50,
                    expected-impact: u70,
                    created-at: block-height,
                    user-feedback: u0
                }
            )
        )
        
        (var-set recommendation-counter new-recommendation-id)
        (ok new-recommendation-id)
    )
)

;; Provide feedback on recommendation
(define-public (provide-recommendation-feedback
    (recommendation-id uint)
    (helpfulness-score uint)
    (implementation-success bool)
    (side-effects-reported bool)
    (feedback-text (string-ascii 300))
)
    (let 
        (
            (user-info (unwrap! (get-user-by-address tx-sender) ERR-USER-NOT-FOUND))
            (user-id (get user-id user-info))
            (recommendation (unwrap! (map-get? wellness-recommendations { recommendation-id: recommendation-id }) ERR-RECOMMENDATION-NOT-FOUND))
        )
        (asserts! (is-eq (get user-id recommendation) user-id) ERR-NOT-AUTHORIZED)
        (asserts! (<= helpfulness-score u100) ERR-INVALID-DATA)
        
        ;; Record feedback
        (map-set recommendation-feedback
            { recommendation-id: recommendation-id, user-id: user-id }
            {
                helpfulness-score: helpfulness-score,
                implementation-success: implementation-success,
                side-effects-reported: side-effects-reported,
                feedback-text: feedback-text,
                feedback-date: block-height
            }
        )
        
        ;; Update recommendation with feedback
        (map-set wellness-recommendations
            { recommendation-id: recommendation-id }
            (merge recommendation { user-feedback: helpfulness-score })
        )
        
        ;; Reward tokens for providing feedback
        (reward-tokens user-id u5 "feedback")
        (ok true)
    )
)

;; Submit research contribution
(define-public (submit-research
    (research-type (string-ascii 50))
    (title (string-ascii 100))
    (abstract (string-ascii 1000))
    (methodology-hash (buff 32))
    (results-hash (buff 32))
)
    (let 
        (
            (user-info (unwrap! (get-user-by-address tx-sender) ERR-USER-NOT-FOUND))
            (user-id (get user-id user-info))
            (new-research-id (+ (var-get research-counter) u1))
            (user (unwrap-panic (map-get? users { user-id: user-id })))
        )
        (asserts! (>= (get reputation-score user) u50) ERR-INSUFFICIENT-REPUTATION)
        
        ;; Submit research
        (map-set research-contributions
            { research-id: new-research-id }
            {
                researcher-id: user-id,
                research-type: research-type,
                title: title,
                abstract: abstract,
                methodology-hash: methodology-hash,
                results-hash: results-hash,
                peer-review-status: "pending",
                validation-score: u0,
                tokens-rewarded: u0,
                submission-date: block-height
            }
        )
        
        (var-set research-counter new-research-id)
        (ok new-research-id)
    )
)

;; Conduct peer review
(define-public (conduct-peer-review
    (research-id uint)
    (review-score uint)
    (methodology-rating uint)
    (validity-rating uint)
    (significance-rating uint)
    (review-comments (string-ascii 500))
)
    (let 
        (
            (user-info (unwrap! (get-user-by-address tx-sender) ERR-USER-NOT-FOUND))
            (user-id (get user-id user-info))
            (research (unwrap! (map-get? research-contributions { research-id: research-id }) ERR-RESEARCH-NOT-FOUND))
            (user (unwrap-panic (map-get? users { user-id: user-id })))
        )
        (asserts! (>= (get reputation-score user) u70) ERR-INSUFFICIENT-REPUTATION)
        (asserts! (not (is-eq (get researcher-id research) user-id)) ERR-NOT-AUTHORIZED)
        (asserts! (is-none (map-get? peer-reviews { research-id: research-id, reviewer-id: user-id })) ERR-ALREADY-REVIEWED)
        (asserts! (and (<= review-score u100) (<= methodology-rating u100) (<= validity-rating u100) (<= significance-rating u100)) ERR-INVALID-DATA)
        
        ;; Record review
        (map-set peer-reviews
            { research-id: research-id, reviewer-id: user-id }
            {
                review-score: review-score,
                methodology-rating: methodology-rating,
                validity-rating: validity-rating,
                significance-rating: significance-rating,
                review-comments: review-comments,
                review-date: block-height,
                tokens-earned: u20
            }
        )
        
        ;; Reward tokens for peer review
        (reward-tokens user-id u20 "peer-review")
        (ok true)
    )
)

;; Read-only Functions

;; Get user by address
(define-read-only (get-user-by-address (address principal))
    (map-get? user-addresses { address: address })
)

;; Get user profile
(define-read-only (get-user-profile (user-id uint))
    (map-get? users { user-id: user-id })
)

;; Get user privacy settings
(define-read-only (get-privacy-settings (user-id uint))
    (map-get? user-privacy-settings { user-id: user-id })
)

;; Get user token balance
(define-read-only (get-token-balance (user-id uint))
    (default-to u0 (get token-balance (map-get? user-tokens { user-id: user-id })))
)

;; Get recommendation
(define-read-only (get-recommendation (recommendation-id uint))
    (map-get? wellness-recommendations { recommendation-id: recommendation-id })
)

;; Get AI model
(define-read-only (get-ai-model (model-id uint))
    (map-get? ai-models { model-id: model-id })
)

;; Get research contribution
(define-read-only (get-research (research-id uint))
    (map-get? research-contributions { research-id: research-id })
)

;; Private Helper Functions

;; Reward tokens to user
(define-private (reward-tokens (user-id uint) (amount uint) (transaction-type (string-ascii 30)))
    (let 
        (
            (current-balance (get-token-balance user-id))
        )
        (map-set user-tokens
            { user-id: user-id }
            { token-balance: (+ current-balance amount) }
        )
        (var-set total-token-supply (+ (var-get total-token-supply) amount))
    )
)

;; Calculate data quality score
(define-private (calculate-data-quality (mood uint) (stress uint) (sleep uint) (exercise uint))
    (let 
        (
            (completeness-score (if (and (> mood u0) (> stress u0) (> sleep u0)) u25 u0))
            (consistency-score (if (< (abs-diff mood stress) u30) u25 u10))
            (validity-score (if (and (<= mood u100) (<= stress u100) (<= sleep u100)) u25 u0))
            (engagement-score (if (> exercise u0) u25 u15))
        )
        (+ completeness-score consistency-score validity-score engagement-score)
    )
)

;; Generate recommendation text (simplified)
(define-private (generate-recommendation-text (user-id uint) (model-id uint) (rec-type (string-ascii 50)))
    "Based on your data patterns, we recommend focusing on sleep hygiene and stress management techniques."
)

;; Calculate confidence score
(define-private (calculate-confidence-score (user-id uint) (model-id uint))
    u75  ;; Simplified confidence score
)

;; Get evidence level for recommendation type
(define-private (get-evidence-level (rec-type (string-ascii 50)))
    u80  ;; Simplified evidence level
)

;; Helper function for absolute difference
(define-private (abs-diff (a uint) (b uint))
    (if (>= a b) (- a b) (- b a))
)


;; title: wellness-ai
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

