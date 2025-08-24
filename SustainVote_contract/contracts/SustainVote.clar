
;; title: SustainVote
;; version: 1.0.0
;; summary: A decentralized voting system for sustainability initiative prioritization
;; description: This contract allows users to propose sustainability initiatives, vote on them,
;;              and track the most supported initiatives for implementation.

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROPOSAL-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-VOTED (err u102))
(define-constant ERR-VOTING-ENDED (err u103))
(define-constant ERR-INVALID-PROPOSAL (err u104))

;; data vars
(define-data-var next-proposal-id uint u1)
(define-data-var voting-duration uint u1008) ;; ~1 week in blocks (assuming 10 min blocks)

;; data maps
(define-map proposals
  uint
  {
    title: (string-utf8 100),
    description: (string-utf8 500),
    proposer: principal,
    votes-for: uint,
    votes-against: uint,
    created-at: uint,
    voting-ends-at: uint,
    category: (string-utf8 50),
    status: (string-ascii 20)
  }
)

(define-map user-votes
  {proposal-id: uint, voter: principal}
  {vote: bool, voted-at: uint}
)

(define-map user-voting-power
  principal
  uint
)

;; public functions

;; Create a new sustainability initiative proposal
(define-public (create-proposal (title (string-utf8 100)) 
                               (description (string-utf8 500))
                               (category (string-utf8 50)))
  (let ((proposal-id (var-get next-proposal-id)))
    (asserts! (> (len title) u0) ERR-INVALID-PROPOSAL)
    (asserts! (> (len description) u0) ERR-INVALID-PROPOSAL)
    (map-set proposals proposal-id
      {
        title: title,
        description: description,
        proposer: tx-sender,
        votes-for: u0,
        votes-against: u0,
        created-at: block-height,
        voting-ends-at: (+ block-height (var-get voting-duration)),
        category: category,
        status: "active"
      }
    )
    (var-set next-proposal-id (+ proposal-id u1))
    (ok proposal-id)
  )
)

;; Vote on a proposal (true for support, false for opposition)
(define-public (vote (proposal-id uint) (support bool))
  (let ((proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND))
        (voter-power (default-to u1 (map-get? user-voting-power tx-sender))))
    (asserts! (< block-height (get voting-ends-at proposal)) ERR-VOTING-ENDED)
    (asserts! (is-none (map-get? user-votes {proposal-id: proposal-id, voter: tx-sender})) ERR-ALREADY-VOTED)
    
    ;; Record the vote
    (map-set user-votes 
      {proposal-id: proposal-id, voter: tx-sender}
      {vote: support, voted-at: block-height}
    )
    
    ;; Update proposal vote counts
    (if support
      (map-set proposals proposal-id
        (merge proposal {votes-for: (+ (get votes-for proposal) voter-power)})
      )
      (map-set proposals proposal-id
        (merge proposal {votes-against: (+ (get votes-against proposal) voter-power)})
      )
    )
    (ok true)
  )
)

;; Set voting power for a user (only contract owner can call this)
(define-public (set-voting-power (user principal) (power uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set user-voting-power user power)
    (ok true)
  )
)

;; Finalize a proposal after voting period ends
(define-public (finalize-proposal (proposal-id uint))
  (let ((proposal (unwrap! (map-get? proposals proposal-id) ERR-PROPOSAL-NOT-FOUND)))
    (asserts! (>= block-height (get voting-ends-at proposal)) ERR-VOTING-ENDED)
    (let ((new-status (if (> (get votes-for proposal) (get votes-against proposal))
                        "approved"
                        "rejected")))
      (map-set proposals proposal-id
        (merge proposal {status: new-status})
      )
      (ok new-status)
    )
  )
)

;; read only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id)
)

;; Get user's vote on a specific proposal
(define-read-only (get-user-vote (proposal-id uint) (voter principal))
  (map-get? user-votes {proposal-id: proposal-id, voter: voter})
)

;; Get user's voting power
(define-read-only (get-voting-power (user principal))
  (default-to u1 (map-get? user-voting-power user))
)

;; Get total number of proposals
(define-read-only (get-total-proposals)
  (- (var-get next-proposal-id) u1)
)

;; Get voting duration setting
(define-read-only (get-voting-duration)
  (var-get voting-duration)
)

;; Check if voting is still active for a proposal
(define-read-only (is-voting-active (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal (< block-height (get voting-ends-at proposal))
    false
  )
)

;; Get proposal results summary
(define-read-only (get-proposal-results (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal (ok {
      total-votes: (+ (get votes-for proposal) (get votes-against proposal)),
      votes-for: (get votes-for proposal),
      votes-against: (get votes-against proposal),
      result: (if (> (get votes-for proposal) (get votes-against proposal)) "approved" "rejected"),
      participation: (+ (get votes-for proposal) (get votes-against proposal))
    })
    ERR-PROPOSAL-NOT-FOUND
  )
)

;; private functions

;; Helper function to check if a proposal exists
(define-private (proposal-exists (proposal-id uint))
  (is-some (map-get? proposals proposal-id))
)

