;; EduNFT - Education Access NFT Smart Contract
;; A blockchain-based platform for managing course access through NFTs

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-not-found (err u103))
(define-constant err-invalid-price (err u104))
(define-constant err-insufficient-payment (err u105))
(define-constant err-course-full (err u106))
(define-constant err-not-instructor (err u107))
(define-constant err-already-enrolled (err u108))
(define-constant err-not-enrolled (err u109))
(define-constant err-invalid-capacity (err u110))
(define-constant err-invalid-transfer (err u111))
(define-constant err-course-inactive (err u112))

;; Data Variables
(define-data-var next-course-id uint u1)
(define-data-var next-nft-id uint u1)
(define-data-var platform-fee-percentage uint u5) ;; 5% platform fee
(define-data-var total-courses-created uint u0)
(define-data-var total-nfts-minted uint u0)

;; Data Maps

;; Course information
(define-map courses
  { course-id: uint }
  {
    instructor: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    price: uint,
    max-capacity: uint,
    current-enrollment: uint,
    active: bool,
    created-at: uint,
    category: (string-ascii 50)
  }
)

;; NFT ownership - maps nft-id to owner
(define-map nft-owners
  { nft-id: uint }
  { owner: principal }
)

;; Course access - maps nft-id to course-id
(define-map nft-course-access
  { nft-id: uint }
  { course-id: uint }
)

;; User enrollments - track which courses a user is enrolled in
(define-map user-course-enrollment
  { user: principal, course-id: uint }
  { nft-id: uint, enrolled-at: uint, completed: bool }
)

;; Instructor registry
(define-map instructors
  { instructor: principal }
  { verified: bool, courses-created: uint, total-students: uint }
)

;; Course completion tracking
(define-map course-completions
  { user: principal, course-id: uint }
  { completed-at: uint, certificate-issued: bool }
)

;; Course statistics
(define-map course-stats
  { course-id: uint }
  { total-enrollments: uint, total-completions: uint, revenue: uint }
)

;; NFT metadata
(define-map nft-metadata
  { nft-id: uint }
  { uri: (string-ascii 256), minted-at: uint }
)

;; Read-only functions

;; Get course information
(define-read-only (get-course-info (course-id uint))
  (map-get? courses { course-id: course-id })
)

;; Get NFT owner
(define-read-only (get-nft-owner (nft-id uint))
  (map-get? nft-owners { nft-id: nft-id })
)

;; Get course access for an NFT
(define-read-only (get-nft-course-access (nft-id uint))
  (map-get? nft-course-access { nft-id: nft-id })
)

;; Check if user has access to a course
(define-read-only (has-course-access (user principal) (course-id uint))
  (is-some (map-get? user-course-enrollment { user: user, course-id: course-id }))
)

;; Get user's enrollment info for a course
(define-read-only (get-user-enrollment (user principal) (course-id uint))
  (map-get? user-course-enrollment { user: user, course-id: course-id })
)

;; Check if principal is a verified instructor
(define-read-only (is-instructor (instructor principal))
  (default-to false
    (get verified (map-get? instructors { instructor: instructor }))
  )
)

;; Get instructor information
(define-read-only (get-instructor-info (instructor principal))
  (map-get? instructors { instructor: instructor })
)

;; Get course statistics
(define-read-only (get-course-stats (course-id uint))
  (map-get? course-stats { course-id: course-id })
)

;; Get course completion status
(define-read-only (get-completion-status (user principal) (course-id uint))
  (map-get? course-completions { user: user, course-id: course-id })
)

;; Get NFT metadata
(define-read-only (get-nft-metadata (nft-id uint))
  (map-get? nft-metadata { nft-id: nft-id })
)

;; Get platform statistics
(define-read-only (get-platform-stats)
  {
    total-courses: (var-get total-courses-created),
    total-nfts: (var-get total-nfts-minted),
    next-course-id: (var-get next-course-id),
    platform-fee: (var-get platform-fee-percentage)
  }
)

;; Admin functions

;; Add a verified instructor
(define-public (add-instructor (instructor principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? instructors { instructor: instructor })) err-already-exists)
    (ok (map-set instructors
      { instructor: instructor }
      { verified: true, courses-created: u0, total-students: u0 }
    ))
  )
)

;; Remove instructor verification
(define-public (remove-instructor (instructor principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set instructors
      { instructor: instructor }
      { verified: false, courses-created: u0, total-students: u0 }
    ))
  )
)

;; Update platform fee
(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u20) err-invalid-price) ;; Max 20% fee
    (ok (var-set platform-fee-percentage new-fee))
  )
)

;; Instructor functions

;; Create a new course
(define-public (create-course 
    (title (string-ascii 100))
    (description (string-ascii 500))
    (price uint)
    (max-capacity uint)
    (category (string-ascii 50)))
  (let
    (
      (course-id (var-get next-course-id))
      (instructor tx-sender)
    )
    (asserts! (is-instructor instructor) err-not-instructor)
    (asserts! (> price u0) err-invalid-price)
    (asserts! (> max-capacity u0) err-invalid-capacity)
    
    ;; Create the course
    (map-set courses
      { course-id: course-id }
      {
        instructor: instructor,
        title: title,
        description: description,
        price: price,
        max-capacity: max-capacity,
        current-enrollment: u0,
        active: true,
        created-at: stacks-block-height,
        category: category
      }
    )
    
    ;; Initialize course stats
    (map-set course-stats
      { course-id: course-id }
      { total-enrollments: u0, total-completions: u0, revenue: u0 }
    )
    
    ;; Update instructor stats
    (match (map-get? instructors { instructor: instructor })
      instructor-data
      (map-set instructors
        { instructor: instructor }
        (merge instructor-data { courses-created: (+ (get courses-created instructor-data) u1) })
      )
      false
    )
    
    ;; Increment counters
    (var-set next-course-id (+ course-id u1))
    (var-set total-courses-created (+ (var-get total-courses-created) u1))
    
    (ok course-id)
  )
)

;; Update course information
(define-public (update-course-info
    (course-id uint)
    (title (string-ascii 100))
    (description (string-ascii 500))
    (price uint))
  (let
    (
      (course (unwrap! (map-get? courses { course-id: course-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get instructor course)) err-not-authorized)
    (asserts! (> price u0) err-invalid-price)
    
    (ok (map-set courses
      { course-id: course-id }
      (merge course { title: title, description: description, price: price })
    ))
  )
)

;; Toggle course active status
(define-public (toggle-course-status (course-id uint))
  (let
    (
      (course (unwrap! (map-get? courses { course-id: course-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get instructor course)) err-not-authorized)
    
    (ok (map-set courses
      { course-id: course-id }
      (merge course { active: (not (get active course)) })
    ))
  )
)

;; Student functions

;; Mint course access NFT (enroll in course)
(define-public (mint-course-access (course-id uint))
  (let
    (
      (course (unwrap! (map-get? courses { course-id: course-id }) err-not-found))
      (nft-id (var-get next-nft-id))
      (student tx-sender)
      (price (get price course))
      (platform-fee (/ (* price (var-get platform-fee-percentage)) u100))
      (instructor-payment (- price platform-fee))
    )
    ;; Validations
    (asserts! (get active course) err-course-inactive)
    (asserts! (< (get current-enrollment course) (get max-capacity course)) err-course-full)
    (asserts! (is-none (map-get? user-course-enrollment { user: student, course-id: course-id })) err-already-enrolled)
    
    ;; Payment transfers would go here in production
    ;; For now, we'll just track the payment
    
    ;; Mint the NFT
    (map-set nft-owners
      { nft-id: nft-id }
      { owner: student }
    )
    
    ;; Link NFT to course
    (map-set nft-course-access
      { nft-id: nft-id }
      { course-id: course-id }
    )
    
    ;; Record enrollment
    (map-set user-course-enrollment
      { user: student, course-id: course-id }
      { nft-id: nft-id, enrolled-at: stacks-block-height, completed: false }
    )
    
    ;; Set NFT metadata
    (map-set nft-metadata
      { nft-id: nft-id }
      { uri: "ipfs://course-access-nft", minted-at: stacks-block-height }
    )
    
    ;; Update course enrollment
    (map-set courses
      { course-id: course-id }
      (merge course { current-enrollment: (+ (get current-enrollment course) u1) })
    )
    
    ;; Update course stats
    (match (map-get? course-stats { course-id: course-id })
      stats
      (map-set course-stats
        { course-id: course-id }
        {
          total-enrollments: (+ (get total-enrollments stats) u1),
          total-completions: (get total-completions stats),
          revenue: (+ (get revenue stats) price)
        }
      )
      false
    )
    
    ;; Update instructor stats
    (match (map-get? instructors { instructor: (get instructor course) })
      instructor-data
      (map-set instructors
        { instructor: (get instructor course) }
        (merge instructor-data { total-students: (+ (get total-students instructor-data) u1) })
      )
      false
    )
    
    ;; Increment NFT counter
    (var-set next-nft-id (+ nft-id u1))
    (var-set total-nfts-minted (+ (var-get total-nfts-minted) u1))
    
    (ok nft-id)
  )
)

;; Transfer course access NFT
(define-public (transfer-nft (nft-id uint) (recipient principal))
  (let
    (
      (nft-data (unwrap! (map-get? nft-owners { nft-id: nft-id }) err-not-found))
      (course-access (unwrap! (map-get? nft-course-access { nft-id: nft-id }) err-not-found))
      (course-id (get course-id course-access))
      (sender tx-sender)
    )
    ;; Verify ownership
    (asserts! (is-eq (get owner nft-data) sender) err-not-authorized)
    (asserts! (not (is-eq sender recipient)) err-invalid-transfer)
    
    ;; Check recipient not already enrolled
    (asserts! (is-none (map-get? user-course-enrollment { user: recipient, course-id: course-id })) err-already-enrolled)
    
    ;; Transfer NFT ownership
    (map-set nft-owners
      { nft-id: nft-id }
      { owner: recipient }
    )
    
    ;; Remove sender's enrollment
    (map-delete user-course-enrollment { user: sender, course-id: course-id })
    
    ;; Add recipient's enrollment
    (map-set user-course-enrollment
      { user: recipient, course-id: course-id }
      { nft-id: nft-id, enrolled-at: stacks-block-height, completed: false }
    )
    
    (ok true)
  )
)

;; Burn NFT (revoke course access)
(define-public (burn-nft (nft-id uint))
  (let
    (
      (nft-data (unwrap! (map-get? nft-owners { nft-id: nft-id }) err-not-found))
      (course-access (unwrap! (map-get? nft-course-access { nft-id: nft-id }) err-not-found))
      (course-id (get course-id course-access))
    )
    ;; Verify ownership
    (asserts! (is-eq (get owner nft-data) tx-sender) err-not-authorized)
    
    ;; Delete NFT ownership
    (map-delete nft-owners { nft-id: nft-id })
    
    ;; Delete course access
    (map-delete nft-course-access { nft-id: nft-id })
    
    ;; Remove enrollment
    (map-delete user-course-enrollment { user: tx-sender, course-id: course-id })
    
    ;; Delete metadata
    (map-delete nft-metadata { nft-id: nft-id })
    
    ;; Update course enrollment count
    (match (map-get? courses { course-id: course-id })
      course
      (map-set courses
        { course-id: course-id }
        (merge course { current-enrollment: (- (get current-enrollment course) u1) })
      )
      false
    )
    
    (ok true)
  )
)

;; Mark course as completed
(define-public (complete-course (course-id uint))
  (let
    (
      (enrollment (unwrap! (map-get? user-course-enrollment { user: tx-sender, course-id: course-id }) err-not-enrolled))
    )
    ;; Mark enrollment as completed
    (map-set user-course-enrollment
      { user: tx-sender, course-id: course-id }
      (merge enrollment { completed: true })
    )
    
    ;; Record completion
    (map-set course-completions
      { user: tx-sender, course-id: course-id }
      { completed-at: stacks-block-height, certificate-issued: true }
    )
    
    ;; Update course stats
    (match (map-get? course-stats { course-id: course-id })
      stats
      (map-set course-stats
        { course-id: course-id }
        (merge stats { total-completions: (+ (get total-completions stats) u1) })
      )
      false
    )
    
    (ok true)
  )
)

;; Initialize contract with owner as first instructor
(map-set instructors
  { instructor: contract-owner }
  { verified: true, courses-created: u0, total-students: u0 }
)

;; title: edu-access-nft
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

