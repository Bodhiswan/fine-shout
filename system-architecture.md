# Fine-Shout: Complaint Management System Architecture

## System Overview

Fine-Shout is a web-based complaint management system that automates the process of drafting, enhancing, and sending complaint emails using AI, while discovering relevant recipient email addresses through intelligent logic and web scraping.

## Technology Stack

- **Frontend**: React/HTML5 with responsive design
- **Backend**: Firebase Cloud Functions (Node.js)
- **Database**: Firebase Firestore
- **Authentication**: Firebase Auth
- **AI Service**: Claude API (Anthropic)
- **Email Service**: Gmail API
- **Hosting**: Firebase Hosting
- **Email Discovery**: Custom logic + web scraping

## System Architecture Flow

```mermaid
flowchart TD
    A[User Submits Complaint] --> B[Firebase Frontend]
    B --> C[Cloud Function: Process Complaint]
    C --> D[Firestore: Store Complaint]
    C --> E[Claude API: Enhance Email]
    E --> F[Email Discovery Service]
    F --> G[Web Scraping Module]
    F --> H[Domain Pattern Logic]
    G --> I[Found Email Addresses]
    H --> I
    I --> J[Gmail API: Send Emails]
    J --> K[Firestore: Log Sent Emails]
    L[Incoming Email Monitor] --> M[Gmail API: Check Inbox]
    M --> N[Cloud Function: Parse Response]
    N --> O[Claude API: Analyze Satisfaction]
    O --> P{Satisfactory Response?}
    P -->|No| Q[Claude API: Generate Auto-Reply]
    Q --> R[Gmail API: Send Auto-Reply]
    P -->|Yes| S[Mark Complaint Resolved]
    R --> T[Update Complaint Status]
    S --> T
    T --> U[Firestore: Update Status]
```

## Database Schema

### Collections Structure

#### 1. complaints
```json
{
  "id": "unique_complaint_id",
  "userId": "user_auth_id",
  "complainantName": "John Doe",
  "complaintText": "Original complaint text",
  "targetEntity": "Company/Person complained about",
  "maintainComplaint": true,
  "status": "pending|sent|resolved|escalated",
  "enhancedEmail": "AI-enhanced email text",
  "createdAt": "timestamp",
  "updatedAt": "timestamp",
  "sentEmails": ["email1@domain.com", "email2@domain.com"],
  "responses": ["response_id_1", "response_id_2"]
}
```

#### 2. email_addresses
```json
{
  "id": "email_address_id",
  "email": "contact@company.com",
  "domain": "company.com",
  "source": "scraped|pattern|manual",
  "entityName": "Company Name",
  "confidence": 0.8,
  "lastUsed": "timestamp",
  "verificationStatus": "verified|unverified|bounced"
}
```

#### 3. email_responses
```json
{
  "id": "response_id",
  "complaintId": "complaint_id",
  "fromEmail": "response@company.com",
  "subject": "Response subject",
  "body": "Response body text",
  "satisfactionScore": 0.7,
  "isSatisfactory": false,
  "autoReplyGenerated": true,
  "autoReplySent": true,
  "receivedAt": "timestamp"
}
```

#### 4. users
```json
{
  "id": "user_auth_id",
  "email": "user@email.com",
  "displayName": "User Name",
  "preferences": {
    "autoReply": true,
    "emailNotifications": true,
    "privacyLevel": "standard"
  },
  "createdAt": "timestamp",
  "complaintsCount": 5
}
```

## Component Breakdown

### 1. Frontend Components

#### Complaint Submission Form
- User input fields (name, complaint, target entity)
- Privacy toggle for complaint maintenance
- Real-time character count and validation
- Submit button with loading states

#### Dashboard
- List of submitted complaints with status
- Individual complaint detail view
- Response tracking and timeline
- Settings and preferences

### 2. Backend Cloud Functions

#### processComplaint
- Validates and stores complaint data
- Triggers AI enhancement
- Initiates email discovery and sending

#### enhanceComplaintEmail
- Integrates with Claude API
- Improves email tone and impact
- Maintains user's core message

#### discoverEmails
- Implements domain pattern logic
- Triggers web scraping for email discovery
- Validates and scores email addresses

#### sendComplaintEmails
- Manages Gmail API authentication
- Sends enhanced emails to discovered addresses
- Logs email sending status

#### monitorIncomingEmails
- Polls Gmail API for responses
- Parses and analyzes incoming emails
- Triggers auto-response if needed

#### generateAutoReply
- Uses Claude API to analyze response satisfaction
- Generates contextual follow-up emails
- Maintains conversation thread

### 3. Email Discovery Logic

#### Domain Pattern Analysis
```javascript
// Example patterns for common email formats
const emailPatterns = [
  'info@{domain}',
  'contact@{domain}',
  'support@{domain}',
  'admin@{domain}',
  'hello@{domain}',
  'complaints@{domain}'
];
```

#### Web Scraping Strategy
- Parse company websites for contact information
- Extract emails from "Contact Us" pages
- Search for executive team email patterns
- Validate email format and domain

### 4. AI Integration Points

#### Claude API Usage
1. **Email Enhancement**: Improve complaint tone and effectiveness
2. **Response Analysis**: Determine if responses are satisfactory
3. **Auto-Reply Generation**: Create contextual follow-up messages

#### Prompt Engineering Examples
```
Email Enhancement Prompt:
"Transform this complaint into a professional, impactful email that maintains the core message while improving tone and persuasiveness: [complaint_text]"

Response Analysis Prompt:
"Analyze this email response and determine if it adequately addresses the complaint. Score satisfaction 0-1: [response_text]"
```

## Security & Privacy Considerations

### Data Protection
- Encrypt sensitive complaint data
- Implement proper Firebase security rules
- Use environment variables for API keys
- Regular security audits

### Privacy Controls
- Optional complaint maintenance feature
- User data deletion capabilities
- Anonymous complaint submission option
- GDPR compliance measures

### Email Security
- OAuth 2.0 for Gmail API authentication
- Rate limiting for email sending
- Spam prevention measures
- Bounce handling and email validation

## API Integration Details

### Claude API
- Authentication via API key
- Rate limiting: 50 requests/minute
- Error handling for API failures
- Cost optimization strategies

### Gmail API
- OAuth 2.0 scope: gmail.send, gmail.readonly
- Quota: 1 billion requests/day
- Error handling for delivery failures
- Thread management for conversations

## Deployment Strategy

### Firebase Hosting
- Static asset hosting for frontend
- SSL/TLS encryption
- Global CDN distribution
- Custom domain configuration

### Cloud Functions
- Serverless execution environment
- Automatic scaling
- Environment variable management
- Monitoring and logging

## Monitoring & Analytics

### Performance Metrics
- Complaint submission success rate
- Email delivery success rate
- Response satisfaction scores
- User engagement metrics

### Error Tracking
- Failed email deliveries
- API integration failures
- User submission errors
- System performance issues

## Development Phases

### Phase 1: Core Infrastructure
- Firebase project setup
- Basic frontend complaint form
- Database schema implementation
- Claude API integration

### Phase 2: Email System
- Gmail API integration
- Basic email discovery logic
- Email sending functionality
- Response monitoring setup

### Phase 3: Advanced Features
- Web scraping implementation
- Auto-response system
- Dashboard and analytics
- Privacy controls

### Phase 4: Polish & Deploy
- Error handling and validation
- Security hardening
- Performance optimization
- Production deployment

## Cost Estimation (Monthly)

### Free Tier Usage
- Firebase: Free tier (limited usage)
- Gmail API: Free (within quotas)
- Firebase Hosting: Free tier

### Paid Services
- Claude API: ~$20-50/month (estimated)
- Firebase overages: ~$10-30/month
- Domain registration: ~$12/year

**Total Estimated Monthly Cost: $30-80**