;; Intellectual Property Rights Management
;; Enables creators to register, manage, and monetize intellectual property rights
;; with transparent licensing, royalty distribution, and usage tracking

;; Define NFT trait locally instead of importing from an external contract
(define-trait digital-asset-trait
  (
    ;; Last token ID, limited to uint range
    (get-last-token-id () (response uint uint))
    ;; URI for metadata associated with the token
    (get-token-uri (uint) (response (optional (string-utf8 256)) uint))
    ;; Owner of a specific token
    (get-owner (uint) (response (optional principal) uint))
    ;; Transfer token to a new principal
    (transfer (uint principal principal) (response bool uint))
  )
)

;; Intellectual property registrations
(define-map creative-works
  { work-id: uint }
  {
    title: (string-utf8 256),
    description: (string-utf8 1024),
    author: principal,
    created-at: uint,
    content-type: (string-ascii 32),     ;; "image", "music", "text", "code", "video", "design", etc.
    content-hash: (buff 64),        ;; Hash of the IP content
    status: (string-ascii 16),      ;; "registered", "disputed", "revoked"
    digital-token-contract: (optional principal),  ;; Optional NFT contract for this IP
    digital-token-id: (optional uint),        ;; Optional NFT ID within the contract
    public-domain: bool,            ;; Whether the work is in the public domain
    registration-expiry: (optional uint)  ;; Optional block height when registration expires
  }
)

;; IP ownership shares (can be fractional)
(define-map creative-ownership
  { work-id: uint, stakeholder: principal }
  {
    ownership-percentage: uint,         ;; Out of 10000 (e.g., 5000 = 50%)
    acquired-at: uint,
    acquired-from: (optional principal)
  }
)

;; License templates
(define-map agreement-templates
  { template-id: uint }
  {
    name: (string-utf8 64),
    description: (string-utf8 1024),
    author: principal,
    created-at: uint,
    permitted-uses: (list 10 (string-ascii 32)),  ;; e.g., "reproduce", "distribute", "derivative", "commercial"
    pricing-model: (string-ascii 16),        ;; "one-time", "recurring", "usage-based", "free"
    standard-fee: uint,                          ;; Default fee amount
    standard-duration: (optional uint),          ;; Default duration in blocks
    transferable: bool,                         ;; Whether license can be transferred
    exclusivity-available: bool,                ;; Whether exclusive licenses are available
    territory-restricted: bool,                 ;; Whether license can be territory-restricted
    template-uri: (string-utf8 256)             ;; URI to the full legal template
  }
)

;; Granted licenses
(define-map issued-agreements
  { agreement-id: uint }
  {
    work-id: uint,          ;; The IP being licensed
    template-id: uint,              ;; The license template used
    grantor: principal,            ;; Entity granting the license
    grantee: principal,            ;; Entity receiving the license
    granted-at: uint,
    expires-at: (optional uint),
    fee-paid: uint,
    territory: (optional (string-ascii 64)),
    exclusive: bool,
    active: bool,
    usage-counter: uint,            ;; Counter for usage-based licensing
    max-usage: (optional uint),     ;; Max allowed usage
    custom-terms: (optional (string-utf8 1024)),
    revoked: bool,
    revoked-reason: (optional (string-utf8 256))
  }
)

;; Usage logs for IP
(define-map content-usage-logs
  { work-id: uint, usage-id: uint }
  {
    user: principal,
    agreement-id: (optional uint),
    usage-type: (string-ascii 32),
    platform: (string-ascii 64),
    usage-hash: (buff 32),          ;; Hash of usage evidence
    timestamp: uint,
    revenue-generated: (optional uint),
    verified: bool,
    verifier: (optional principal)
  }
)

;; Royalty recipients
(define-map payment-recipients
  { work-id: uint, beneficiary: principal }
  {
    allocation-percentage: uint,         ;; Out of 10000
    beneficiary-type: (string-ascii 16),  ;; "creator", "collaborator", "label", "publisher", etc.
    active: bool
  }
)

;; Royalty payments
(define-map revenue-distributions
  { distribution-id: uint }
  {
    work-id: uint,
    agreement-id: (optional uint),
    payer: principal,
    amount: uint,
    timestamp: uint,
    usage-id: (optional uint),
    payment-type: (string-ascii 16),  ;; "license-fee", "royalty", "settlement"
    distributed: bool
  }
)

;; Dispute records
(define-map content-disputes
  { dispute-id: uint }
  {
    work-id: uint,
    claimant: principal,
    filed-at: uint,
    claim-basis: (string-utf8 256),
    evidence-hash: (buff 32),
    status: (string-ascii 16),      ;; "pending", "resolved", "rejected", "withdrawn"
    resolution: (optional (string-utf8 256)),
    resolver: (optional principal),
    resolved-at: (optional uint)
  }
)

;; Derivative works
(define-map derived-works
  { source-id: uint, derived-id: uint }
  {
    relationship-type: (string-ascii 32),  ;; "adaptation", "translation", "remix", etc.
    approved: bool,
    approval-date: (optional uint),
    royalty-percentage: uint        ;; How much goes back to original work
  }
)

;; Next available IDs
(define-data-var next-work-id uint u0)
(define-data-var next-template-id uint u0)
(define-data-var next-agreement-id uint u0)
(define-data-var next-dispute-id uint u0)
(define-data-var next-distribution-id uint u0)
(define-map next-usage-id { work-id: uint } { id: uint })

;; Protocol configuration
(define-data-var arbitration-address principal tx-sender)
(define-data-var platform-fee-percentage uint u250)  ;; 2.5% of transactions
(define-data-var dispute-filing-fee uint u1000000)   ;; 1 STX

;; Validation functions
(define-private (validate-work-id (work-id uint))
  (if (< work-id (var-get next-work-id))
      (ok work-id)
      (err u"Invalid work ID"))
)

(define-private (validate-utf8-256 (text (string-utf8 256)))
  (if (> (len text) u0)
      (ok text)
      (err u"Text cannot be empty"))
)

(define-private (validate-utf8-64 (text (string-utf8 64)))
  (if (> (len text) u0)
      (ok text)
      (err u"Text cannot be empty"))
)

(define-private (validate-utf8-1024 (text (string-utf8 1024)))
  (if (> (len text) u0)
      (ok text)
      (err u"Text cannot be empty"))
)

(define-private (validate-content-hash (content-hash (buff 64)))
  (if (> (len content-hash) u0)
      (ok content-hash)
      (err u"Content hash cannot be empty"))
)

(define-private (validate-template-id (template-id uint))
  (if (< template-id (var-get next-template-id))
      (ok template-id)
      (err u"Invalid template ID"))
)

(define-private (validate-agreement-id (agreement-id uint))
  (if (< agreement-id (var-get next-agreement-id))
      (ok agreement-id)
      (err u"Invalid agreement ID"))
)

(define-private (validate-dispute-id (dispute-id uint))
  (if (< dispute-id (var-get next-dispute-id))
      (ok dispute-id)
      (err u"Invalid dispute ID"))
)

(define-private (validate-usage-id (work-id uint) (usage-id uint))
  (match (map-get? next-usage-id { work-id: work-id })
    counter (if (< usage-id (get id counter))
               (ok usage-id)
               (err u"Invalid usage ID"))
    (err u"Work ID not found"))
)

(define-private (validate-relationship-type (relationship-type (string-ascii 32)))
  (if (or (is-eq relationship-type "adaptation")
          (or (is-eq relationship-type "translation")
              (or (is-eq relationship-type "remix")
                  (is-eq relationship-type "derivative"))))
      (ok relationship-type)
      (err u"Invalid relationship type"))
)

(define-private (validate-usage-type (usage-type (string-ascii 32)))
  (if (or (is-eq usage-type "online-display")
          (or (is-eq usage-type "broadcast")
              (or (is-eq usage-type "print")
                  (or (is-eq usage-type "merchandise")
                      (is-eq usage-type "performance")))))
      (ok usage-type)
      (err u"Invalid usage type"))
)

(define-private (validate-beneficiary-type (beneficiary-type (string-ascii 16)))
  (if (or (is-eq beneficiary-type "creator")
          (or (is-eq beneficiary-type "collaborator")
              (or (is-eq beneficiary-type "label")
                  (or (is-eq beneficiary-type "publisher")
                      (is-eq beneficiary-type "distributor")))))
      (ok beneficiary-type)
      (err u"Invalid beneficiary type"))
)

(define-private (validate-payment-type (payment-type (string-ascii 16)))
  (if (or (is-eq payment-type "license-fee")
          (or (is-eq payment-type "royalty")
              (is-eq payment-type "settlement")))
      (ok payment-type)
      (err u"Invalid payment type"))
)

;; Register new intellectual property
(define-public (register-creative-work
                (title (string-utf8 256))
                (description (string-utf8 1024))
                (content-type (string-ascii 32))
                (content-hash (buff 64))
                (public-domain bool)
                (registration-expiry (optional uint)))
  (let
    ((validated-title-resp (validate-utf8-256 title))
     (validated-description-resp (validate-utf8-1024 description))
     (validated-content-hash-resp (validate-content-hash content-hash))
     (work-id (var-get next-work-id)))
    
    ;; Validate parameters
    (asserts! (is-valid-content-type content-type) (err u"Invalid content type"))
    (asserts! (is-ok validated-title-resp) (err (unwrap-err! validated-title-resp (err u"Title validation failed"))))
    (asserts! (is-ok validated-description-resp) (err (unwrap-err! validated-description-resp (err u"Description validation failed"))))
    (asserts! (is-ok validated-content-hash-resp) (err (unwrap-err! validated-content-hash-resp (err u"Content hash validation failed"))))
    
    ;; Create the registration
    (map-set creative-works
      { work-id: work-id }
      {
        title: (unwrap-panic validated-title-resp),
        description: (unwrap-panic validated-description-resp),
        author: tx-sender,
        created-at: block-height,
        content-type: content-type,
        content-hash: (unwrap-panic validated-content-hash-resp),
        status: "registered",
        digital-token-contract: none,
        digital-token-id: none,
        public-domain: public-domain,
        registration-expiry: registration-expiry
      }
    )
    
    ;; Set initial ownership
    (map-set creative-ownership
      { work-id: work-id, stakeholder: tx-sender }
      {
        ownership-percentage: u10000,     ;; 100%
        acquired-at: block-height,
        acquired-from: none
      }
    )
    
    ;; Initialize usage counter
    (map-set next-usage-id
      { work-id: work-id }
      { id: u0 }
    )
    
    ;; Increment registration ID counter
    (var-set next-work-id (+ work-id u1))
    
    (ok work-id)
  )
)

;; Check if IP type is valid
(define-private (is-valid-content-type (content-type (string-ascii 32)))
  (or (is-eq content-type "image")
      (or (is-eq content-type "music")
          (or (is-eq content-type "text")
              (or (is-eq content-type "code")
                  (or (is-eq content-type "video")
                      (is-eq content-type "design"))))))
)

;; Link an NFT to an IP registration
(define-public (link-digital-token-to-work
                (work-id uint)
                (digital-token-contract principal)
                (digital-token-id uint))
  (let
    ((validated-id-resp (validate-work-id work-id)))
    
    ;; Validate registration ID is valid
    (asserts! (is-ok validated-id-resp) 
              (err (unwrap-err! validated-id-resp (err u"Invalid work ID"))))
    
    (let ((validated-id (unwrap-panic validated-id-resp)))
      ;; Get the registration
      (let ((work (unwrap! (map-get? creative-works { work-id: validated-id }) 
                                  (err u"Work not found"))))
        ;; Validate
        (asserts! (is-eq tx-sender (get author work)) 
                  (err u"Only author can link digital token"))
        (asserts! (is-eq (get status work) "registered") 
                  (err u"Work not in valid state"))
        
        ;; TODO: In a real implementation, verify NFT ownership
        
        ;; Update registration with NFT info
        (map-set creative-works
          { work-id: validated-id }
          (merge work 
            { 
              digital-token-contract: (some digital-token-contract),
              digital-token-id: (some digital-token-id)
            }
          )
        )
        
        (ok true)
      )
    )
  )
)

;; Create a license template
(define-public (create-agreement-template
                (name (string-utf8 64))
                (description (string-utf8 1024))
                (permitted-uses (list 10 (string-ascii 32)))
                (pricing-model (string-ascii 16))
                (standard-fee uint)
                (standard-duration (optional uint))
                (transferable bool)
                (exclusivity-available bool)
                (territory-restricted bool)
                (template-uri (string-utf8 256)))
  (let
    ((validated-name-resp (validate-utf8-64 name))
     (validated-description-resp (validate-utf8-1024 description))
     (template-id (var-get next-template-id)))
    
    ;; Validate parameters
    (asserts! (is-ok validated-name-resp) 
              (err (unwrap-err! validated-name-resp (err u"Name validation failed"))))
    (asserts! (is-ok validated-description-resp) 
              (err (unwrap-err! validated-description-resp (err u"Description validation failed"))))
    (asserts! (is-valid-pricing-model pricing-model) (err u"Invalid pricing model"))
    (asserts! (> (len permitted-uses) u0) (err u"Must provide at least one permitted use"))
    
    (let
      ((validated-name (unwrap-panic validated-name-resp))
       (validated-description (unwrap-panic validated-description-resp)))
      
      ;; Create the template
      (map-set agreement-templates
        { template-id: template-id }
        {
          name: validated-name,
          description: validated-description,
          author: tx-sender,
          created-at: block-height,
          permitted-uses: permitted-uses,
          pricing-model: pricing-model,
          standard-fee: standard-fee,
          standard-duration: standard-duration,
          transferable: transferable,
          exclusivity-available: exclusivity-available,
          territory-restricted: territory-restricted,
          template-uri: template-uri
        }
      )
      
      ;; Increment template ID counter
      (var-set next-template-id (+ template-id u1))
      
      (ok template-id)
    )
  )
)

;; Check if fee type is valid
(define-private (is-valid-pricing-model (pricing-model (string-ascii 16)))
  (or (is-eq pricing-model "one-time")
      (or (is-eq pricing-model "recurring")
          (or (is-eq pricing-model "usage-based")
              (is-eq pricing-model "free"))))
)

;; Grant a license to use IP - split into free and paid versions
;; This version is for free licenses (fee = 0)
(define-public (grant-free-agreement
                (work-id uint)
                (template-id uint)
                (grantee principal)
                (duration (optional uint))
                (territory (optional (string-ascii 64)))
                (exclusive bool)
                (max-usage (optional uint))
                (custom-terms (optional (string-utf8 1024))))
  (let
    ((validated-work-id-resp (validate-work-id work-id))
     (validated-template-id-resp (validate-template-id template-id)))
    
    ;; Check validation results
    (asserts! (is-ok validated-work-id-resp) 
              (err (unwrap-err! validated-work-id-resp (err u"Invalid work ID"))))
    (asserts! (is-ok validated-template-id-resp) 
              (err (unwrap-err! validated-template-id-resp (err u"Invalid template ID"))))
    
    (let ((validated-work-id (unwrap-panic validated-work-id-resp))
          (validated-template-id (unwrap-panic validated-template-id-resp)))
      
      ;; Get registration and template records
      (let ((work (unwrap! (map-get? creative-works { work-id: validated-work-id }) 
                                 (err u"Work not found")))
            (template (unwrap! (map-get? agreement-templates { template-id: validated-template-id }) 
                             (err u"Template not found")))
            (ownership (unwrap! (map-get? creative-ownership 
                               { work-id: validated-work-id, stakeholder: tx-sender })
                              (err u"Not a stakeholder of this work")))
            (agreement-id (var-get next-agreement-id)))
        
        ;; Validate
        (asserts! (is-eq (get status work) "registered") 
                  (err u"Work not in valid state"))
        (asserts! (not (get public-domain work)) 
                  (err u"Public domain works don't require agreements"))
        (asserts! (or (not exclusive) (get exclusivity-available template)) 
                  (err u"Exclusive agreement not available for this template"))
        (asserts! (or (is-none territory) (get territory-restricted template)) 
                  (err u"Territory restrictions not available for this template"))
        
        ;; Calculate expiration if duration provided
        (let ((expiry (if (is-some duration)
                          (some (+ block-height (unwrap-panic duration)))
                          (get standard-duration template))))
          
          ;; Create the license grant
          (map-set issued-agreements
            { agreement-id: agreement-id }
            {
              work-id: validated-work-id,
              template-id: validated-template-id,
              grantor: tx-sender,
              grantee: grantee,
              granted-at: block-height,
              expires-at: expiry,
              fee-paid: u0,  ;; Free license
              territory: territory,
              exclusive: exclusive,
              active: true,
              usage-counter: u0,
              max-usage: max-usage,
              custom-terms: custom-terms,
              revoked: false,
              revoked-reason: none
            }
          )
          
          ;; Increment license ID counter
          (var-set next-agreement-id (+ agreement-id u1))
          
          (ok agreement-id)
        )
      )
    )
  )
)

;; Grant a license with payment
(define-public (grant-paid-agreement
                (work-id uint)
                (template-id uint)
                (grantee principal)
                (fee uint)  ;; Must be > 0
                (duration (optional uint))
                (territory (optional (string-ascii 64)))
                (exclusive bool)
                (max-usage (optional uint))
                (custom-terms (optional (string-utf8 1024))))
  (let
    ((validated-work-id-resp (validate-work-id work-id))
     (validated-template-id-resp (validate-template-id template-id)))
    
    ;; Check validation results
    (asserts! (is-ok validated-work-id-resp) 
              (err (unwrap-err! validated-work-id-resp (err u"Invalid work ID"))))
    (asserts! (is-ok validated-template-id-resp) 
              (err (unwrap-err! validated-template-id-resp (err u"Invalid template ID"))))
    
    (let ((validated-work-id (unwrap-panic validated-work-id-resp))
          (validated-template-id (unwrap-panic validated-template-id-resp)))
      
      ;; Get registration and template records
      (let ((work (unwrap! (map-get? creative-works { work-id: validated-work-id }) 
                                 (err u"Work not found")))
            (template (unwrap! (map-get? agreement-templates { template-id: validated-template-id }) 
                             (err u"Template not found")))
            (ownership (unwrap! (map-get? creative-ownership 
                               { work-id: validated-work-id, stakeholder: tx-sender })
                              (err u"Not a stakeholder of this work")))
            (agreement-id (var-get next-agreement-id))
            (platform-fee (/ (* fee (var-get platform-fee-percentage)) u10000)))
        
        ;; Validate
        (asserts! (is-eq (get status work) "registered") 
                  (err u"Work not in valid state"))
        (asserts! (not (get public-domain work)) 
                  (err u"Public domain works don't require agreements"))
        (asserts! (or (not exclusive) (get exclusivity-available template)) 
                  (err u"Exclusive agreement not available for this template"))
        (asserts! (or (is-none territory) (get territory-restricted template)) 
                  (err u"Territory restrictions not available for this template"))
        (asserts! (> fee u0) (err u"Fee must be greater than 0"))
        
        ;; Transfer fee from licensee
        (asserts! (is-ok (stx-transfer? fee grantee (as-contract tx-sender))) 
                  (err u"Agreement fee transfer failed"))
        
        ;; Transfer protocol fee
        (asserts! (is-ok (as-contract (stx-transfer? platform-fee tx-sender (var-get arbitration-address))))
                  (err u"Platform fee transfer failed"))
        
        ;; Calculate expiration if duration provided
        (let ((expiry (if (is-some duration)
                          (some (+ block-height (unwrap-panic duration)))
                          (get standard-duration template))))
          
          ;; Create the license grant
          (map-set issued-agreements
            { agreement-id: agreement-id }
            {
              work-id: validated-work-id,
              template-id: validated-template-id,
              grantor: tx-sender,
              grantee: grantee,
              granted-at: block-height,
              expires-at: expiry,
              fee-paid: fee,
              territory: territory,
              exclusive: exclusive,
              active: true,
              usage-counter: u0,
              max-usage: max-usage,
              custom-terms: custom-terms,
              revoked: false,
              revoked-reason: none
            }
          )
          
          ;; Record payment
          (let ((distribution-id (var-get next-distribution-id)))
            ;; Create payment record
            (map-set revenue-distributions
              { distribution-id: distribution-id }
              {
                work-id: validated-work-id,
                agreement-id: (some agreement-id),
                payer: grantee,
                amount: fee,
                timestamp: block-height,
                usage-id: none,
                payment-type: "license-fee",
                distributed: true  ;; Simplified for this example
              }
            )
            
            ;; Increment payment ID counter
            (var-set next-distribution-id (+ distribution-id u1))
          )
          
          ;; Increment license ID counter
          (var-set next-agreement-id (+ agreement-id u1))
          
          (ok agreement-id)
        )
      )
    )
  )
)

;; Record IP usage
(define-public (record-content-usage
                (work-id uint)
                (agreement-id (optional uint))
                (usage-type (string-ascii 32))
                (platform (string-ascii 64))
                (usage-hash (buff 32))
                (revenue-generated (optional uint)))
  (let
    ((validated-work-id-resp (validate-work-id work-id))
     (validated-usage-type-resp (validate-usage-type usage-type)))
    
    ;; Validate parameters
    (asserts! (is-ok validated-work-id-resp) 
              (err (unwrap-err! validated-work-id-resp (err u"Invalid work ID"))))
    (asserts! (is-ok validated-usage-type-resp) 
              (err (unwrap-err! validated-usage-type-resp (err u"Invalid usage type"))))
    
    (let ((validated-work-id (unwrap-panic validated-work-id-resp))
          (validated-usage-type (unwrap-panic validated-usage-type-resp)))
      
      ;; Get registration and usage counter
      (let ((work (unwrap! (map-get? creative-works 
                                 { work-id: validated-work-id }) 
                                (err u"Work not found")))
            (usage-counter (unwrap! (map-get? next-usage-id 
                                  { work-id: validated-work-id }) 
                                   (err u"Counter not found")))
            (usage-id (get id usage-counter)))
        
        ;; Validate license if provided
        (if (is-some agreement-id)
            (let ((agreement-id-value (unwrap-panic agreement-id))
                  (validated-agreement-id-resp (validate-agreement-id (unwrap-panic agreement-id))))
              
              (asserts! (is-ok validated-agreement-id-resp)
                        (err (unwrap-err! validated-agreement-id-resp (err u"Invalid agreement ID"))))
              
              (let ((validated-agreement-id (unwrap-panic validated-agreement-id-resp))
                    (agreement (unwrap! (map-get? issued-agreements 
                                     { agreement-id: validated-agreement-id })
                                    (err u"Agreement not found"))))
                ;; Check license validity
                (asserts! (and (is-eq (get work-id agreement) validated-work-id)
                              (is-eq (get grantee agreement) tx-sender))
                          (err u"Invalid agreement for this usage"))
                (asserts! (get active agreement) (err u"Agreement not active"))
                (asserts! (not (get revoked agreement)) (err u"Agreement revoked"))
                
                ;; Check license expiration
                (if (is-some (get expires-at agreement))
                    (asserts! (< block-height (unwrap-panic (get expires-at agreement))) 
                              (err u"Agreement expired"))
                    true)
                
                ;; Check usage limits
                (if (is-some (get max-usage agreement))
                    (asserts! (< (get usage-counter agreement) (unwrap-panic (get max-usage agreement)))
                              (err u"Usage limit exceeded"))
                    true)
                
                ;; Update usage counter for license
                (map-set issued-agreements
                  { agreement-id: validated-agreement-id }
                  (merge agreement { usage-counter: (+ (get usage-counter agreement) u1) })
                )
              )
            )
            ;; If no license provided, ensure the work is public domain
            (asserts! (get public-domain work) (err u"Non-public domain works require an agreement"))
        )
        
        ;; Create the usage record
        (map-set content-usage-logs
          { work-id: validated-work-id, usage-id: usage-id }
          {
            user: tx-sender,
            agreement-id: agreement-id,
            usage-type: validated-usage-type,
            platform: platform,
            usage-hash: usage-hash,
            timestamp: block-height,
            revenue-generated: revenue-generated,
            verified: false,
            verifier: none
          }
        )
        
        ;; Increment usage counter
        (map-set next-usage-id
          { work-id: validated-work-id }
          { id: (+ usage-id u1) }
        )
        
        ;; If revenue was generated, process royalty payment
        (if (and (is-some revenue-generated) (> (unwrap-panic revenue-generated) u0))
            (record-usage-revenue validated-work-id usage-id (unwrap-panic revenue-generated))
            (ok usage-id))
      )
    )
  )
)

;; Record royalty from usage revenue
(define-public (record-usage-revenue (work-id uint) (usage-id uint) (revenue uint))
  (let
    ((validated-work-id-resp (validate-work-id work-id)))
    
    ;; Validate registration ID
    (asserts! (is-ok validated-work-id-resp) 
              (err (unwrap-err! validated-work-id-resp (err u"Invalid work ID"))))
    
    (let ((validated-work-id (unwrap-panic validated-work-id-resp)))
      ;; Validate usage ID with the unwrapped registration ID
      (let ((validated-usage-id-resp (validate-usage-id validated-work-id usage-id)))
        
        ;; Check if usage ID is valid
        (asserts! (is-ok validated-usage-id-resp)
                  (err (unwrap-err! validated-usage-id-resp (err u"Invalid usage ID"))))
        
        (let ((validated-usage-id (unwrap-panic validated-usage-id-resp))
              (standard-royalty-rate u1000)  ;; 10% standard rate
              (royalty-amount (/ (* revenue standard-royalty-rate) u10000))
              (distribution-id (var-get next-distribution-id)))
          
          ;; Create payment record
          (map-set revenue-distributions
            { distribution-id: distribution-id }
            {
              work-id: validated-work-id,
              agreement-id: none,
              payer: tx-sender,
              amount: royalty-amount,
              timestamp: block-height,
              usage-id: (some validated-usage-id),
              payment-type: "royalty",
              distributed: false
            }
          )
          
          ;; Increment payment ID counter
          (var-set next-distribution-id (+ distribution-id u1))
          
          ;; Transfer royalty payment
          (asserts! (is-ok (stx-transfer? royalty-amount tx-sender (as-contract tx-sender)))
                    (err u"Royalty payment transfer failed"))
          
          ;; Mark as distributed
          (map-set revenue-distributions
            { distribution-id: distribution-id }
            (merge (unwrap-panic (map-get? revenue-distributions { distribution-id: distribution-id }))
              { distributed: true })
          )
          
          (ok distribution-id)
        )
      )
    )
  )
)

;; Verify IP usage
(define-public (verify-content-usage (work-id uint) (usage-id uint))
  (let
    ((validated-work-id-resp (validate-work-id work-id)))
    
    ;; Validate registration ID
    (asserts! (is-ok validated-work-id-resp) 
              (err (unwrap-err! validated-work-id-resp (err u"Invalid work ID"))))
    
    (let ((validated-work-id (unwrap-panic validated-work-id-resp)))
      ;; Validate usage ID with the unwrapped registration ID
      (let ((validated-usage-id-resp (validate-usage-id validated-work-id usage-id)))
        
        ;; Check if usage ID is valid
        (asserts! (is-ok validated-usage-id-resp)
                  (err (unwrap-err! validated-usage-id-resp (err u"Invalid usage ID"))))
        
        (let ((validated-usage-id (unwrap-panic validated-usage-id-resp))
              (work (unwrap! (map-get? creative-works 
                                     { work-id: validated-work-id }) 
                                    (err u"Work not found")))
              (usage (unwrap! (map-get? content-usage-logs 
                             { work-id: validated-work-id, usage-id: validated-usage-id })
                            (err u"Usage not found"))))
          
          ;; Validate
          (asserts! (or (is-eq tx-sender (get author work))
                       (is-content-stakeholder validated-work-id tx-sender))
                    (err u"Not authorized to verify usage"))
          
          ;; Update usage verification
          (map-set content-usage-logs
            { work-id: validated-work-id, usage-id: validated-usage-id }
            (merge usage { 
              verified: true,
              verifier: (some tx-sender)
            })
          )
          
          (ok true)
        )
      )
    )
  )
)

;; Check if principal is an IP owner
(define-private (is-content-stakeholder (work-id uint) (user principal))
  (is-some (map-get? creative-ownership { work-id: work-id, stakeholder: user }))
)

;; Transfer IP ownership shares
(define-public (transfer-ownership-shares
                (work-id uint)
                (recipient principal)
                (ownership-percentage uint))
  (let
    ((validated-work-id-resp (validate-work-id work-id)))
    
    ;; Validate registration ID
    (asserts! (is-ok validated-work-id-resp) 
              (err (unwrap-err! validated-work-id-resp (err u"Invalid work ID"))))
    
    (let ((validated-work-id (unwrap-panic validated-work-id-resp))
          (work (unwrap! (map-get? creative-works 
                               { work-id: (unwrap-panic validated-work-id-resp) }) 
                              (err u"Work not found")))
          (sender-ownership (unwrap! (map-get? creative-ownership 
                                   { work-id: (unwrap-panic validated-work-id-resp), stakeholder: tx-sender })
                                  (err u"No ownership found")))
          (recipient-ownership (map-get? creative-ownership 
                              { work-id: (unwrap-panic validated-work-id-resp), stakeholder: recipient })))
      
      ;; Validate
      (asserts! (is-eq (get status work) "registered") 
                (err u"Work not in valid state"))
      (asserts! (<= ownership-percentage (get ownership-percentage sender-ownership)) 
                (err u"Insufficient ownership shares"))
      (asserts! (> ownership-percentage u0) 
                (err u"Ownership percentage must be greater than zero"))
      
      ;; Update sender's ownership
      (map-set creative-ownership
        { work-id: validated-work-id, stakeholder: tx-sender }
        (merge sender-ownership 
          { ownership-percentage: (- (get ownership-percentage sender-ownership) ownership-percentage) }
        )
      )
      
      ;; Update or create recipient's ownership
      (if (is-some recipient-ownership)
          (map-set creative-ownership
            { work-id: validated-work-id, stakeholder: recipient }
            (merge (unwrap-panic recipient-ownership)
              { 
                ownership-percentage: (+ (get ownership-percentage (unwrap-panic recipient-ownership)) 
                                   ownership-percentage),
                acquired-at: block-height,
                acquired-from: (some tx-sender)
              }
            )
          )
          (map-set creative-ownership
            { work-id: validated-work-id, stakeholder: recipient }
            {
              ownership-percentage: ownership-percentage,
              acquired-at: block-height,
              acquired-from: (some tx-sender)
            }
          )
      )
      
      (ok true)
    )
  )
)