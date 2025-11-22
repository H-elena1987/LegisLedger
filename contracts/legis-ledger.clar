;; legis-ledger.clar
;; A contract for tracking the lifecycle of legislative bills, including
;; introduction, co-sponsorship, and status updates.

;; --- Constants and Data Structures ---

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-BILL-NOT-FOUND (err u501))
(define-constant ERR-ALREADY-COSPONSOR (err u502))
(define-constant ERR-NOT-A-LEGISLATOR (err u503))
(define-constant ERR-INVALID-STATUS-TRANSITION (err u504))

(define-map legislators principal bool)

(define-map bills uint {
  id: uint,
  title: (string-utf8 256),
  sponsor: principal,
  introduction-block: uint,
  bill-text-hash: (buff 64),
  status: (string-ascii 20) ;; "introduced", "in-committee", "passed", "failed"
})

(define-map cosponsors (tuple uint principal) bool)

(define-data-var bill-count uint u0)

;; --- Admin Functions ---

(define-public (add-legislator (legislator principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set legislators legislator true)
    (ok true)))

(define-public (remove-legislator (legislator principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set legislators legislator false)
    (ok true)))

;; --- Legislator Functions ---

;; @desc Introduces a new bill
;; @param title: The title of the bill
;; @param bill-text-hash: A hash of the full bill text
(define-public (introduce-bill (title (string-utf8 256)) (bill-text-hash (buff 64)))
  (begin
    (asserts! (is-legislator tx-sender) ERR-NOT-A-LEGISLATOR)
    (let ((bill-id (+ u1 (var-get bill-count)))
          (current-block (get-block-info 'burn-block-height u0)))
      (var-set bill-count bill-id)
      (map-set bills bill-id {
        id: bill-id,
        title: title,
        sponsor: tx-sender,
        introduction-block: current-block,
        bill-text-hash: bill-text-hash,
        status: "introduced"
      })
      (ok bill-id))))

;; @desc Allows a legislator to co-sponsor a bill
;; @param bill-id: The ID of the bill to co-sponsor
(define-public (cosponsor-bill (bill-id uint))
  (begin
    (asserts! (is-legislator tx-sender) ERR-NOT-A-LEGISLATOR)
    (let ((bill (unwrap! (map-get? bills bill-id) ERR-BILL-NOT-FOUND)))
      (asserts! (not (is-eq (get sponsor bill) tx-sender)) ERR-ALREADY-COSPONSOR)
      (asserts! (is-none (map-get? cosponsors (tuple bill-id tx-sender))) ERR-ALREADY-COSPONSOR)
      (map-set cosponsors (tuple bill-id tx-sender) true)
      (ok true))))

;; @desc Updates the status of a bill
;; @param bill-id: The ID of the bill to update
;; @param new-status: The new status of the bill
(define-public (update-bill-status (bill-id uint) (new-status (string-ascii 20)))
  (begin
    (asserts! (is-legislator tx-sender) ERR-NOT-A-LEGISLATOR) ;; Or a specific committee role
    (let ((bill (unwrap! (map-get? bills bill-id) ERR-BILL-NOT-FOUND)))
      ;; In a real scenario, more complex logic would govern status transitions.
      (map-set bills bill-id (merge bill { status: new-status }))
      (ok true))))

;; --- Read-Only Functions ---

;; @desc Retrieves the details of a specific bill
;; @param bill-id: The ID of the bill
(define-read-only (get-bill-details (bill-id uint))
  (map-get? bills bill-id))

;; @desc Checks if a principal is a registered legislator
;; @param who: The principal to check
(define-read-only (is-legislator (who principal))
  (default-to false (map-get? legislators who)))

;; @desc Checks if a legislator is a co-sponsor of a bill
;; @param bill-id: The ID of the bill
;; @param legislator: The principal of the legislator
(define-read-only (is-cosponsor (bill-id uint) (legislator principal))
  (is-some (map-get? cosponsors (tuple bill-id legislator))))