(define-map email-correspondence
  { email-id: uint }
  {
    sender: principal,
    recipient: principal,
    timestamp: uint,
    subject: (string-ascii 100),
    review-status: (string-ascii 20),
    compliance-flagged: bool,
    reviewed-by: principal
  }
)

(define-map correspondence-archive
  { archive-id: uint }
  {
    email-id: uint,
    firm-principal: principal,
    archived-at: uint,
    retention-period-days: uint,
    archive-location: (string-ascii 100),
    retrieval-allowed: bool
  }
)

(define-map supervision-workflows
  { workflow-id: uint }
  {
    firm-principal: principal,
    email-id: uint,
    supervisor-assigned: principal,
    escalation-reason: (string-ascii 150),
    action-required: bool,
    resolution-status: (string-ascii 20)
  }
)

(define-map audit-logs
  { log-id: uint }
  {
    timestamp: uint,
    actor: principal,
    action-type: (string-ascii 50),
    email-id: uint,
    details: (string-ascii 200),
    event-type: (string-ascii 30)
  }
)

(define-map compliance-rules
  { rule-id: uint }
  {
    rule-name: (string-ascii 80),
    rule-type: (string-ascii 50),
    severity: (string-ascii 10),
    active: bool,
    description: (string-ascii 150)
  }
)

(define-map firm-compliance-status
  { firm-principal: principal }
  {
    total-emails-processed: uint,
    flagged-emails: uint,
    compliance-score: uint,
    last-audit-date: uint,
    supervision-status: (string-ascii 20)
  }
)

(define-constant REVIEW-STATUS-PENDING "pending")
(define-constant REVIEW-STATUS-APPROVED "approved")
(define-constant REVIEW-STATUS-REJECTED "rejected")
(define-constant ARCHIVE-STATUS-ACTIVE "active")
(define-constant ARCHIVE-STATUS-ARCHIVED "archived")
(define-constant RESOLUTION-STATUS-OPEN "open")
(define-constant RESOLUTION-STATUS-RESOLVED "resolved")

(define-public (record-correspondence
  (email-id uint)
  (sender principal)
  (recipient principal)
  (subject (string-ascii 100))
)
  (begin
    (map-set email-correspondence
      { email-id: email-id }
      {
        sender: sender,
        recipient: recipient,
        timestamp: u0,
        subject: subject,
        review-status: REVIEW-STATUS-PENDING,
        compliance-flagged: false,
        reviewed-by: sender
      }
    )
    (ok true)
  )
)

(define-public (review-correspondence
  (email-id uint)
  (reviewer principal)
  (compliance-flagged bool)
  (approval-status (string-ascii 20))
)
  (let ((current-email (map-get? email-correspondence { email-id: email-id })))
    (match current-email
      email (begin
        (map-set email-correspondence
          { email-id: email-id }
          (merge email {
            review-status: approval-status,
            compliance-flagged: compliance-flagged,
            reviewed-by: reviewer
          })
        )
        (ok true)
      )
      (err u404)
    )
  )
)

(define-public (archive-correspondence
  (archive-id uint)
  (email-id uint)
  (firm-principal principal)
  (retention-period-days uint)
  (archive-location (string-ascii 100))
)
  (begin
    (map-set correspondence-archive
      { archive-id: archive-id }
      {
        email-id: email-id,
        firm-principal: firm-principal,
        archived-at: u0,
        retention-period-days: retention-period-days,
        archive-location: archive-location,
        retrieval-allowed: true
      }
    )
    (ok true)
  )
)

(define-public (escalate-to-supervision
  (workflow-id uint)
  (email-id uint)
  (firm-principal principal)
  (supervisor principal)
  (escalation-reason (string-ascii 150))
)
  (begin
    (map-set supervision-workflows
      { workflow-id: workflow-id }
      {
        firm-principal: firm-principal,
        email-id: email-id,
        supervisor-assigned: supervisor,
        escalation-reason: escalation-reason,
        action-required: true,
        resolution-status: RESOLUTION-STATUS-OPEN
      }
    )
    (ok true)
  )
)

(define-public (resolve-supervision-workflow (workflow-id uint))
  (let ((current-workflow (map-get? supervision-workflows { workflow-id: workflow-id })))
    (match current-workflow
      workflow (begin
        (map-set supervision-workflows
          { workflow-id: workflow-id }
          (merge workflow {
            resolution-status: RESOLUTION-STATUS-RESOLVED,
            action-required: false
          })
        )
        (ok true)
      )
      (err u404)
    )
  )
)

(define-public (create-audit-log
  (log-id uint)
  (actor principal)
  (action-type (string-ascii 50))
  (email-id uint)
  (details (string-ascii 200))
  (event-type (string-ascii 30))
)
  (begin
    (map-set audit-logs
      { log-id: log-id }
      {
        timestamp: u0,
        actor: actor,
        action-type: action-type,
        email-id: email-id,
        details: details,
        event-type: event-type
      }
    )
    (ok true)
  )
)

(define-public (update-firm-compliance-status
  (firm-principal principal)
  (total-emails uint)
  (flagged-emails uint)
  (compliance-score uint)
  (supervision-status (string-ascii 20))
)
  (begin
    (map-set firm-compliance-status
      { firm-principal: firm-principal }
      {
        total-emails-processed: total-emails,
        flagged-emails: flagged-emails,
        compliance-score: compliance-score,
        last-audit-date: u0,
        supervision-status: supervision-status
      }
    )
    (ok true)
  )
)

(define-read-only (get-correspondence (email-id uint))
  (map-get? email-correspondence { email-id: email-id })
)

(define-read-only (get-archive (archive-id uint))
  (map-get? correspondence-archive { archive-id: archive-id })
)

(define-read-only (get-supervision-workflow (workflow-id uint))
  (map-get? supervision-workflows { workflow-id: workflow-id })
)

(define-read-only (get-audit-log (log-id uint))
  (map-get? audit-logs { log-id: log-id })
)

(define-read-only (get-firm-compliance-status (firm-principal principal))
  (map-get? firm-compliance-status { firm-principal: firm-principal })
)

