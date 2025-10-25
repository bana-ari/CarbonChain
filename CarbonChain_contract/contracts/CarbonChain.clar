;; title: CarbonChain
;; version: 1.0.0
;; summary: Emission reduction governance with energy transition voting
;; description: A smart contract for managing emission reduction proposals and voting on energy transition initiatives

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-voted (err u102))
(define-constant err-proposal-ended (err u103))
(define-constant err-proposal-active (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-invalid-parameters (err u106))

;; data vars
(define-data-var proposal-nonce uint u0)

;; data maps
(define-map proposals
    { proposal-id: uint }
    {
        proposer: principal,
        title: (string-ascii 100),
        description: (string-ascii 500),
        emission-reduction-target: uint, ;; in metric tons CO2
        voting-start: uint,
        voting-end: uint,
        votes-for: uint,
        votes-against: uint,
        executed: bool,
        active: bool
    }
)

(define-map votes
    { proposal-id: uint, voter: principal }
    { vote: bool } ;; true = for, false = against
)

(define-map member-voting-power
    { member: principal }
    { power: uint }
)

;; public functions

;; Initialize voting power for a member (only owner can call)
(define-public (set-voting-power (member principal) (power uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set member-voting-power { member: member } { power: power }))
    )
)

;; Create a new emission reduction proposal
(define-public (create-proposal
    (title (string-ascii 100))
    (description (string-ascii 500))
    (emission-reduction-target uint)
    (duration uint))
    (let
        (
            (proposal-id (var-get proposal-nonce))
            (start-block stacks-block-height)
            (end-block (+ stacks-block-height duration))
        )
        (asserts! (> duration u0) err-invalid-parameters)
        (asserts! (> emission-reduction-target u0) err-invalid-parameters)

        (map-set proposals
            { proposal-id: proposal-id }
            {
                proposer: tx-sender,
                title: title,
                description: description,
                emission-reduction-target: emission-reduction-target,
                voting-start: start-block,
                voting-end: end-block,
                votes-for: u0,
                votes-against: u0,
                executed: false,
                active: true
            }
        )

        (var-set proposal-nonce (+ proposal-id u1))
        (ok proposal-id)
    )
)

;; Cast a vote on a proposal
(define-public (cast-vote (proposal-id uint) (vote-for bool))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
            (voter-power (default-to u1 (get power (map-get? member-voting-power { member: tx-sender }))))
        )
        ;; Check if proposal is active
        (asserts! (get active proposal) err-proposal-ended)

        ;; Check if voting period is active
        (asserts! (>= stacks-block-height (get voting-start proposal)) err-proposal-ended)
        (asserts! (<= stacks-block-height (get voting-end proposal)) err-proposal-ended)

        ;; Check if user has already voted
        (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: tx-sender })) err-already-voted)

        ;; Record the vote
        (map-set votes
            { proposal-id: proposal-id, voter: tx-sender }
            { vote: vote-for }
        )

        ;; Update vote counts
        (if vote-for
            (map-set proposals
                { proposal-id: proposal-id }
                (merge proposal { votes-for: (+ (get votes-for proposal) voter-power) })
            )
            (map-set proposals
                { proposal-id: proposal-id }
                (merge proposal { votes-against: (+ (get votes-against proposal) voter-power) })
            )
        )

        (ok true)
    )
)

;; Execute a proposal (mark as executed after voting ends)
(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
        )
        ;; Check if voting has ended
        (asserts! (> stacks-block-height (get voting-end proposal)) err-proposal-active)

        ;; Check if not already executed
        (asserts! (not (get executed proposal)) err-invalid-parameters)

        ;; Check if proposal passed (more votes for than against)
        (asserts! (> (get votes-for proposal) (get votes-against proposal)) err-unauthorized)

        ;; Mark as executed
        (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal { executed: true, active: false })
        )

        (ok true)
    )
)

;; Cancel a proposal (only proposer or owner can call)
(define-public (cancel-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
        )
        ;; Check if caller is proposer or owner
        (asserts! (or
            (is-eq tx-sender (get proposer proposal))
            (is-eq tx-sender contract-owner)
        ) err-unauthorized)

        ;; Check if proposal is still active
        (asserts! (get active proposal) err-proposal-ended)

        ;; Deactivate the proposal
        (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal { active: false })
        )

        (ok true)
    )
)

;; read only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (ok (map-get? proposals { proposal-id: proposal-id }))
)

;; Get vote status for a specific voter on a proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (ok (map-get? votes { proposal-id: proposal-id, voter: voter }))
)

;; Get voting power for a member
(define-read-only (get-voting-power (member principal))
    (ok (default-to u1 (get power (map-get? member-voting-power { member: member }))))
)

;; Get current proposal nonce (total proposals created)
(define-read-only (get-proposal-count)
    (ok (var-get proposal-nonce))
)

;; Check if a proposal has passed
(define-read-only (has-proposal-passed (proposal-id uint))
    (match (map-get? proposals { proposal-id: proposal-id })
        proposal (ok (> (get votes-for proposal) (get votes-against proposal)))
        (ok false)
    )
)

;; Get vote results for a proposal
(define-read-only (get-vote-results (proposal-id uint))
    (match (map-get? proposals { proposal-id: proposal-id })
        proposal (ok {
            votes-for: (get votes-for proposal),
            votes-against: (get votes-against proposal),
            total-votes: (+ (get votes-for proposal) (get votes-against proposal))
        })
        err-not-found
    )
)
