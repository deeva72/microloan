;; Micro Loan - Decentralized Peer-to-Peer Microfinance Platform
;; A production-ready smart contract for collateral-free microloans with reputation-based lending

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u1400))
(define-constant err-not-found (err u1401))
(define-constant err-unauthorized (err u1402))
(define-constant err-invalid-amount (err u1403))
(define-constant err-loan-active (err u1404))
(define-constant err-loan-closed (err u1405))
(define-constant err-repayment-complete (err u1406))
(define-constant err-insufficient-funds (err u1407))
(define-constant err-loan-defaulted (err u1408))
(define-constant err-already-funded (err u1409))
(define-constant err-poor-reputation (err u1410))

;; Loan parameters
(define-constant min-loan-amount u5000000)
(define-constant max-loan-amount u100000000)
(define-constant min-reputation-score u50)
(define-constant grace-period u2160)

;; Data Variables
(define-data-var loan-nonce uint u0)
(define-data-var total-loans uint u0)
(define-data-var total-funded uint u0)
(define-data-var total-repaid uint u0)
(define-data-var active-loans uint u0)

;; Loan Structure
(define-map loans
    uint
    {
        borrower: principal,
        lender: (optional principal),
        amount: uint,
        interest-rate: uint,
        total-due: uint,
        repaid-amount: uint,
        duration-blocks: uint,
        funded-at: (optional uint),
        due-date: (optional uint),
        status: (string-ascii 20),
        purpose: (string-utf8 200),
        created-at: uint
    }
)

;; Borrower Reputation
(define-map borrower-reputation
    principal
    {
        total-loans: uint,
        completed-loans: uint,
        defaulted-loans: uint,
        total-borrowed: uint,
        total-repaid: uint,
        reputation-score: uint,
        last-loan-date: uint
    }
)

;; Lender Statistics
(define-map lender-stats
    principal
    {
        total-loans-given: uint,
        active-loans: uint,
        total-lent: uint,
        total-earned: uint,
        default-rate: uint
    }
)

;; User loan tracking
(define-map user-loan-index
    { user: principal, index: uint }
    uint
)

(define-map user-loan-count
    principal
    uint
)

;; Read-Only Functions

(define-read-only (get-loan (loan-id uint))
    (ok (map-get? loans loan-id))
)

(define-read-only (get-borrower-reputation (borrower principal))
    (ok (map-get? borrower-reputation borrower))
)

(define-read-only (get-lender-stats (lender principal))
    (ok (map-get? lender-stats lender))
)

(define-read-only (get-user-loan-count (user principal))
    (ok (default-to u0 (map-get? user-loan-count user)))
)

(define-read-only (get-user-loan-id (user principal) (index uint))
    (ok (map-get? user-loan-index { user: user, index: index }))
)

(define-read-only (get-platform-stats)
    (ok {
        total-loans: (var-get total-loans),
        total-funded: (var-get total-funded),
        total-repaid: (var-get total-repaid),
        active-loans: (var-get active-loans)
    })
)

(define-read-only (calculate-reputation-score (borrower principal))
    (let (
        (rep (default-to 
            { total-loans: u0, completed-loans: u0, defaulted-loans: u0, total-borrowed: u0, total-repaid: u0, reputation-score: u100, last-loan-date: u0 }
            (map-get? borrower-reputation borrower)))
        (total (get total-loans rep))
        (completed (get completed-loans rep))
        (defaulted (get defaulted-loans rep))
    )
        (if (is-eq total u0)
            (ok u100)
            (ok (- u100 (/ (* defaulted u100) total)))
        )
    )
)

(define-read-only (is-loan-overdue (loan-id uint))
    (let (
        (loan (unwrap! (map-get? loans loan-id) err-not-found))
        (due-date (unwrap! (get due-date loan) err-not-found))
    )
        (ok (> stacks-block-height (+ due-date grace-period)))
    )
)

;; Private Helper Functions

(define-private (add-to-user-index (user principal) (loan-id uint))
    (let (
        (current-count (default-to u0 (map-get? user-loan-count user)))
    )
        (map-set user-loan-index
            { user: user, index: current-count }
            loan-id
        )
        (map-set user-loan-count user (+ current-count u1))
    )
)

(define-private (update-borrower-reputation-request (borrower principal) (amount uint))
    (let (
        (rep (default-to 
            { total-loans: u0, completed-loans: u0, defaulted-loans: u0, total-borrowed: u0, total-repaid: u0, reputation-score: u100, last-loan-date: u0 }
            (map-get? borrower-reputation borrower)))
    )
        (map-set borrower-reputation borrower
            (merge rep {
                total-loans: (+ (get total-loans rep) u1),
                total-borrowed: (+ (get total-borrowed rep) amount),
                last-loan-date: stacks-block-height
            })
        )
    )
)

;; Public Functions

;; Request a loan
(define-public (request-loan
    (amount uint)
    (interest-rate uint)
    (duration-blocks uint)
    (purpose (string-utf8 200)))
    (let (
        (loan-id (+ (var-get loan-nonce) u1))
        (rep (default-to 
            { total-loans: u0, completed-loans: u0, defaulted-loans: u0, total-borrowed: u0, total-repaid: u0, reputation-score: u100, last-loan-date: u0 }
            (map-get? borrower-reputation tx-sender)))
        (reputation-score (get reputation-score rep))
        (total-due (+ amount (/ (* amount interest-rate) u100)))
    )
        (asserts! (and (>= amount min-loan-amount) (<= amount max-loan-amount)) err-invalid-amount)
        (asserts! (>= reputation-score min-reputation-score) err-poor-reputation)
        (asserts! (> duration-blocks u0) err-invalid-amount)
        (asserts! (> (len purpose) u0) err-invalid-amount)
        
        (map-set loans loan-id {
            borrower: tx-sender,
            lender: none,
            amount: amount,
            interest-rate: interest-rate,
            total-due: total-due,
            repaid-amount: u0,
            duration-blocks: duration-blocks,
            funded-at: none,
            due-date: none,
            status: "requested",
            purpose: purpose,
            created-at: stacks-block-height
        })
        
        (add-to-user-index tx-sender loan-id)
        (update-borrower-reputation-request tx-sender amount)
        
        (var-set loan-nonce loan-id)
        (var-set total-loans (+ (var-get total-loans) u1))
        
        (ok loan-id)
    )
)

;; Fund a loan
(define-public (fund-loan (loan-id uint))
    (let (
        (loan (unwrap! (map-get? loans loan-id) err-not-found))
        (amount (get amount loan))
        (borrower (get borrower loan))
        (due-date (+ stacks-block-height (get duration-blocks loan)))
        (lender-stat (default-to 
            { total-loans-given: u0, active-loans: u0, total-lent: u0, total-earned: u0, default-rate: u0 }
            (map-get? lender-stats tx-sender)))
    )
        (asserts! (is-eq (get status loan) "requested") err-already-funded)
        (asserts! (not (is-eq tx-sender borrower)) err-unauthorized)
        
        ;; Transfer loan amount to borrower
        (try! (stx-transfer? amount tx-sender borrower))
        
        ;; Update loan
        (map-set loans loan-id
            (merge loan {
                lender: (some tx-sender),
                funded-at: (some stacks-block-height),
                due-date: (some due-date),
                status: "active"
            })
        )
        
        ;; Update lender stats
        (map-set lender-stats tx-sender
            (merge lender-stat {
                total-loans-given: (+ (get total-loans-given lender-stat) u1),
                active-loans: (+ (get active-loans lender-stat) u1),
                total-lent: (+ (get total-lent lender-stat) amount)
            })
        )
        
        ;; Add to lender's index
        (add-to-user-index tx-sender loan-id)
        
        ;; Update global stats
        (var-set total-funded (+ (var-get total-funded) amount))
        (var-set active-loans (+ (var-get active-loans) u1))
        
        (ok true)
    )
)

;; Make repayment
(define-public (make-repayment (loan-id uint) (amount uint))
    (let (
        (loan (unwrap! (map-get? loans loan-id) err-not-found))
        (lender (unwrap! (get lender loan) err-not-found))
        (borrower (get borrower loan))
        (total-due (get total-due loan))
        (repaid (get repaid-amount loan))
        (new-repaid (+ repaid amount))
        (borrower-rep (unwrap! (map-get? borrower-reputation borrower) err-not-found))
        (lender-stat (unwrap! (map-get? lender-stats lender) err-not-found))
    )
        (asserts! (is-eq tx-sender borrower) err-unauthorized)
        (asserts! (is-eq (get status loan) "active") err-loan-closed)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (<= new-repaid total-due) err-invalid-amount)
        
        ;; Transfer repayment to lender
        (try! (stx-transfer? amount tx-sender lender))
        
        ;; Update loan
        (map-set loans loan-id
            (merge loan {
                repaid-amount: new-repaid,
                status: (if (is-eq new-repaid total-due) "completed" "active")
            })
        )
        
        ;; Update borrower reputation
        (map-set borrower-reputation borrower
            (merge borrower-rep {
                total-repaid: (+ (get total-repaid borrower-rep) amount),
                completed-loans: (if (is-eq new-repaid total-due) 
                    (+ (get completed-loans borrower-rep) u1)
                    (get completed-loans borrower-rep)),
                reputation-score: (if (is-eq new-repaid total-due) 
                    (if (> (+ (get reputation-score borrower-rep) u5) u100)
                        u100
                        (+ (get reputation-score borrower-rep) u5))
                    (get reputation-score borrower-rep))
            })
        )
        
        ;; Update lender stats if loan completed
        (if (is-eq new-repaid total-due)
            (begin
                (map-set lender-stats lender
                    (merge lender-stat {
                        active-loans: (if (> (get active-loans lender-stat) u0)
                            (- (get active-loans lender-stat) u1)
                            u0),
                        total-earned: (+ (get total-earned lender-stat) (- total-due (get amount loan)))
                    })
                )
                (var-set active-loans (if (> (var-get active-loans) u0)
                    (- (var-get active-loans) u1)
                    u0))
            )
            true
        )
        
        ;; Update global stats
        (var-set total-repaid (+ (var-get total-repaid) amount))
        
        (ok true)
    )
)

;; Mark loan as defaulted
(define-public (mark-defaulted (loan-id uint))
    (let (
        (loan (unwrap! (map-get? loans loan-id) err-not-found))
        (lender (unwrap! (get lender loan) err-not-found))
        (borrower (get borrower loan))
        (due-date (unwrap! (get due-date loan) err-not-found))
        (borrower-rep (unwrap! (map-get? borrower-reputation borrower) err-not-found))
        (lender-stat (unwrap! (map-get? lender-stats lender) err-not-found))
        (lender-total-loans (get total-loans-given lender-stat))  ;; Renamed from total-loans
        (new-defaults (+ (get defaulted-loans borrower-rep) u1))
    )
        (asserts! (is-eq tx-sender lender) err-unauthorized)
        (asserts! (is-eq (get status loan) "active") err-loan-closed)
        (asserts! (> stacks-block-height (+ due-date grace-period)) err-loan-active)
        
        ;; Update loan status
        (map-set loans loan-id
            (merge loan { status: "defaulted" })
        )
        
        ;; Update borrower reputation (penalty)
        (map-set borrower-reputation borrower
            (merge borrower-rep {
                defaulted-loans: new-defaults,
                reputation-score: (if (> (get reputation-score borrower-rep) u20)
                    (- (get reputation-score borrower-rep) u20)
                    u0)
            })
        )
        
        ;; Update lender stats
        (map-set lender-stats lender
            (merge lender-stat {
                active-loans: (if (> (get active-loans lender-stat) u0)
                    (- (get active-loans lender-stat) u1)
                    u0),
                default-rate: (/ (* new-defaults u100) lender-total-loans)  ;; Using renamed variable
            })
        )
        
        ;; Update global stats
        (var-set active-loans (if (> (var-get active-loans) u0)
            (- (var-get active-loans) u1)
            u0))
        
        (ok true)
    )
)

;; Cancel loan request (borrower only, before funding)
(define-public (cancel-loan (loan-id uint))
    (let (
        (loan (unwrap! (map-get? loans loan-id) err-not-found))
    )
        (asserts! (is-eq tx-sender (get borrower loan)) err-unauthorized)
        (asserts! (is-eq (get status loan) "requested") err-loan-active)
        
        (map-set loans loan-id
            (merge loan { status: "cancelled" })
        )
        
        (ok true)
    )
)

;; Update loan purpose
(define-public (update-purpose (loan-id uint) (new-purpose (string-utf8 200)))
    (let (
        (loan (unwrap! (map-get? loans loan-id) err-not-found))
    )
        (asserts! (is-eq tx-sender (get borrower loan)) err-unauthorized)
        (asserts! (is-eq (get status loan) "requested") err-loan-active)
        (asserts! (> (len new-purpose) u0) err-invalid-amount)
        
        (map-set loans loan-id
            (merge loan { purpose: new-purpose })
        )
        
        (ok true)
    )
)