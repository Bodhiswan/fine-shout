# Fine-Shout: AI-Powered Complaint Management System

Fine-Shout is a comprehensive complaint management system that uses AI to enhance complaint emails, automatically discovers relevant recipient email addresses, and manages the entire complaint lifecycle with intelligent response monitoring and auto-replies.

## 🚀 Features

- **AI-Enhanced Complaints**: Claude AI improves complaint tone and effectiveness
- **Smart Email Discovery**: Automated email address discovery using domain patterns and web scraping
- **Automated Email Sending**: Gmail API integration for reliable email delivery
- **Response Monitoring**: Automatic monitoring of incoming email responses
- **Intelligent Auto-Replies**: AI-powered auto-responses for unsatisfactory replies
- **User Dashboard**: Complete complaint tracking and management interface
- **Privacy Controls**: User-controlled complaint maintenance and response settings
- **Real-time Updates**: Live status updates and email tracking

## 🏗️ Architecture

### Technology Stack
- **Frontend**: React 18 + Material-UI
- **Backend**: Firebase Cloud Functions (Node.js)
- **Database**: Firebase Firestore
- **Authentication**: Firebase Auth
- **AI Service**: Claude API (Anthropic)
- **Email Service**: Gmail API
- **Hosting**: Firebase Hosting
- **Email Discovery**: Custom logic + Puppeteer web scraping

### System Flow
1. User submits complaint through React frontend
2. Cloud Function processes complaint and enhances it with Claude AI
3. Email discovery service finds relevant recipient addresses
4. Enhanced complaint is sent via Gmail API
5. Incoming responses are monitored and analyzed
6. Unsatisfactory responses trigger AI-generated follow-ups

## 📋 Prerequisites

Before setting up Fine-Shout, ensure you have:

- Node.js 18+ and npm
- Firebase CLI installed (`npm install -g firebase-tools`)
- Google Cloud Platform account
- Claude API key from Anthropic
- Gmail account for sending emails

## 🛠️ Setup Instructions

### 1. Clone and Install Dependencies

```bash
git clone <repository-url>
cd fine-shout
npm install
cd functions && npm install && cd ..
```

### 2. Firebase Project Setup

```bash
# Login to Firebase
firebase login

# Create a new Firebase project
firebase projects:create fine-shout-prod

# Initialize Firebase in your project
firebase init

# Select the following services:
# - Firestore: Configure security rules and indexes
# - Functions: Configure Cloud Functions
# - Hosting: Configure hosting
# - Storage: Configure Cloud Storage security rules
```

### 3. Environment Variables

#### Frontend Environment (.env)
```bash
cp .env.example .env
```

Edit `.env` with your Firebase configuration:
```bash
REACT_APP_FIREBASE_API_KEY=your_firebase_api_key
REACT_APP_FIREBASE_AUTH_DOMAIN=your_project.firebaseapp.com
REACT_APP_FIREBASE_PROJECT_ID=your_project_id
REACT_APP_FIREBASE_STORAGE_BUCKET=your_project.appspot.com
REACT_APP_FIREBASE_MESSAGING_SENDER_ID=your_sender_id
REACT_APP_FIREBASE_APP_ID=your_app_id
```

#### Functions Environment (functions/.env)
```bash
cd functions
cp .env.example .env
```

Edit `functions/.env`:
```bash
CLAUDE_API_KEY=your_claude_api_key
GMAIL_CLIENT_ID=your_gmail_client_id
GMAIL_CLIENT_SECRET=your_gmail_client_secret
GMAIL_REDIRECT_URI=your_redirect_uri
GMAIL_ACCESS_TOKEN=your_access_token
GMAIL_REFRESH_TOKEN=your_refresh_token
```

### 4. API Configurations

#### Claude API Setup
1. Sign up at [Anthropic](https://www.anthropic.com/)
2. Get your API key from the dashboard
3. Add it to `functions/.env` as `CLAUDE_API_KEY`

#### Gmail API Setup
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select existing
3. Enable Gmail API
4. Create OAuth 2.0 credentials
5. Download the credentials JSON
6. Use OAuth playground to get access/refresh tokens
7. Add all tokens to `functions/.env`

**Detailed Gmail API Setup:**

```bash
# 1. Enable Gmail API in Google Cloud Console
# 2. Create OAuth 2.0 Client ID credentials
# 3. Add authorized redirect URI: https://developers.google.com/oauthplayground
# 4. Go to OAuth 2.0 Playground: https://developers.google.com/oauthplayground
# 5. Select Gmail API v1 scopes:
#    - https://www.googleapis.com/auth/gmail.send
#    - https://www.googleapis.com/auth/gmail.readonly
# 6. Authorize and get access/refresh tokens
```

### 5. Firebase Configuration

#### Set Environment Variables for Cloud Functions
```bash
firebase functions:config:set \
  claude.api_key="your_claude_api_key" \
  gmail.client_id="your_gmail_client_id" \
  gmail.client_secret="your_gmail_client_secret" \
  gmail.access_token="your_access_token" \
  gmail.refresh_token="your_refresh_token"
```

#### Deploy Firestore Rules and Indexes
```bash
firebase deploy --only firestore:rules,firestore:indexes
```

## 🚢 Deployment

### 1. Deploy Cloud Functions
```bash
cd functions
npm run build
cd ..
firebase deploy --only functions
```

### 2. Build and Deploy Frontend
```bash
npm run build
firebase deploy --only hosting
```

### 3. Deploy All Services
```bash
firebase deploy
```

## 🧪 Testing

### Local Development
```bash
# Start Firebase emulators
firebase emulators:start

# In another terminal, start React development server
npm start

# Test functions locally
cd functions
npm test
```

### Test API Endpoints
```bash
# Test Claude API
curl -X POST https://your-region-your-project.cloudfunctions.net/testClaudeAPI \
  -H "Authorization: Bearer $(firebase auth:print-access-token)" \
  -H "Content-Type: application/json"

# Test Email Discovery
curl -X POST https://your-region-your-project.cloudfunctions.net/testEmailDiscovery \
  -H "Authorization: Bearer $(firebase auth:print-access-token)" \
  -H "Content-Type: application/json" \
  -d '{"targetEntity":"Google"}'
```

## 📖 Usage Guide

### For End Users

1. **Sign Up/Sign In**: Create account or sign in with Google
2. **Submit Complaint**: Fill out the complaint form with:
   - Your name
   - Target entity (company/organization)
   - Detailed complaint description
   - Privacy preferences
3. **AI Processing**: System enhances your complaint and finds email addresses
4. **Email Sending**: Enhanced complaint is sent to discovered recipients
5. **Track Progress**: Monitor complaint status and responses in dashboard
6. **Auto-Responses**: System automatically follows up on unsatisfactory responses

### For Administrators

Access admin functions through Firebase Console:
- Monitor complaint volume and success rates
- Review failed complaints and email delivery issues
- Manage user accounts and data
- Configure system settings and rate limits

## 🔧 Configuration Options

### Rate Limiting
Configure in `functions/src/utils/rate-limiter.js`:
- Default: 10 complaints per hour per user
- Adjustable via environment variables

### Email Discovery Settings
- Max emails per complaint: 10 (configurable)
- Scraping timeout: 30 seconds
- Confidence thresholds for email sources

### AI Enhancement Settings
- Claude model: claude-3-sonnet-20240229
- Max tokens: 1500 for enhancement, 500 for analysis
- Temperature: 0.3 for enhancement, 0.1 for analysis

## 🐛 Troubleshooting

### Common Issues

**1. Gmail API Authentication Errors**
```bash
# Regenerate tokens using OAuth playground
# Ensure scopes include gmail.send and gmail.readonly
# Check token expiration dates
```

**2. Claude API Rate Limiting**
```bash
# Monitor API usage in Anthropic dashboard
# Implement exponential backoff
# Consider upgrading API plan
```

**3. Email Discovery Failures**
```bash
# Check Puppeteer dependencies
# Verify website accessibility
# Review scraping timeout settings
```

**4. Firestore Permission Errors**
```bash
# Verify security rules are deployed
# Check user authentication status
# Review document structure and field names
```

### Debugging Tools

**View Cloud Function Logs:**
```bash
firebase functions:log
```

**Monitor Firestore Operations:**
```bash
# Use Firebase Console > Firestore > Usage tab
```

**Test Email Sending:**
```bash
# Use Gmail API playground to verify credentials
```

## 📊 Monitoring and Analytics

### Key Metrics to Monitor
- Complaint submission success rate
- Email discovery success rate
- Email delivery success rate
- Response satisfaction scores
- User engagement metrics

### Firebase Analytics Setup
```javascript
// Add to src/services/firebase.js
import { getAnalytics } from 'firebase/analytics';
export const analytics = getAnalytics(app);
```

## 🔒 Security Considerations

### Data Protection
- All complaint data encrypted at rest in Firestore
- User data access restricted by Firebase Security Rules
- API keys stored securely in Firebase Functions configuration
- Email addresses cached with privacy considerations

### Privacy Controls
- Users can disable complaint monitoring
- Option to delete complaint data
- GDPR compliance features
- Anonymous complaint submission option

## 🚀 Performance Optimization

### Frontend Optimization
- Code splitting with React.lazy()
- Image optimization and compression
- Service worker for offline functionality
- CDN delivery via Firebase Hosting

### Backend Optimization
- Function cold start minimization
- Database query optimization with indexes
- Email discovery result caching
- Rate limiting and request batching

## 📚 API Documentation

### Cloud Functions Endpoints

#### `processComplaint`
Process and send a new complaint
```javascript
// Request
{
  complainantName: string,
  complaintText: string,
  targetEntity: string,
  maintainComplaint: boolean
}

// Response
{
  success: boolean,
  complaintId: string,
  emailsSent: number,
  enhancedEmail: string
}
```

#### `getUserComplaints`
Get user's complaint history
```javascript
// Request
{
  status?: string,
  limit?: number
}

// Response
{
  success: boolean,
  complaints: Array<Complaint>
}
```

#### `getComplaintDetails`
Get detailed complaint information
```javascript
// Request
{
  complaintId: string
}

// Response
{
  success: boolean,
  complaint: Complaint,
  responses: Array<EmailResponse>
}
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Commit changes: `git commit -m 'Add amazing feature'`
4. Push to branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For support and questions:
- Create an issue in the GitHub repository
- Email: support@fine-shout.com
- Documentation: [Link to full documentation]

## 🗺️ Roadmap

### Version 1.1
- [ ] Email template customization
- [ ] Bulk complaint processing
- [ ] Advanced analytics dashboard
- [ ] Mobile app (React Native)

### Version 1.2
- [ ] Integration with additional email providers
- [ ] Custom AI model training
- [ ] Multi-language support
- [ ] Enterprise features

## 📈 Scaling Considerations

### High Volume Deployment
- Consider Cloud Run for better scaling
- Implement Cloud Tasks for queue management
- Use Cloud Storage for large file attachments
- Consider Elasticsearch for advanced search capabilities

---

**Fine-Shout v1.0.0** - Built with ❤️ for effective complaint management