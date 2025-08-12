# Fine-Shout Deployment Checklist

## Pre-Deployment Setup

### 1. Firebase Project Setup
- [ ] Create Firebase project at [Firebase Console](https://console.firebase.google.com/)
- [ ] Enable Authentication, Firestore, Cloud Functions, and Hosting
- [ ] Get Firebase configuration and update `.env`
- [ ] Set up billing account for Cloud Functions

### 2. API Keys Configuration

#### Claude API (Anthropic)
- [ ] Sign up at [Anthropic](https://www.anthropic.com/)
- [ ] Get API key from dashboard
- [ ] Add to `functions/.env` as `CLAUDE_API_KEY`

#### Gmail API Setup
- [ ] Go to [Google Cloud Console](https://console.cloud.google.com/)
- [ ] Create project or select existing
- [ ] Enable Gmail API
- [ ] Create OAuth 2.0 credentials
- [ ] Set authorized redirect URI: `https://developers.google.com/oauthplayground`
- [ ] Use OAuth playground to get access/refresh tokens
- [ ] Add all tokens to `functions/.env`

### 3. Environment Configuration

#### Frontend (.env)
```bash
REACT_APP_FIREBASE_API_KEY=your_api_key
REACT_APP_FIREBASE_AUTH_DOMAIN=your_project.firebaseapp.com
REACT_APP_FIREBASE_PROJECT_ID=your_project_id
REACT_APP_FIREBASE_STORAGE_BUCKET=your_project.appspot.com
REACT_APP_FIREBASE_MESSAGING_SENDER_ID=your_sender_id
REACT_APP_FIREBASE_APP_ID=your_app_id
```

#### Functions (functions/.env)
```bash
CLAUDE_API_KEY=your_claude_api_key
GMAIL_CLIENT_ID=your_gmail_client_id
GMAIL_CLIENT_SECRET=your_gmail_client_secret
GMAIL_REDIRECT_URI=https://developers.google.com/oauthplayground
GMAIL_ACCESS_TOKEN=your_access_token
GMAIL_REFRESH_TOKEN=your_refresh_token
```

## Deployment Process

### 1. Install Dependencies
```bash
# Install Firebase CLI globally
npm install -g firebase-tools

# Login to Firebase
firebase login

# Install project dependencies
npm install
cd functions && npm install && cd ..
```

### 2. Firebase Configuration
```bash
# Initialize Firebase (if not done)
firebase init

# Set Functions environment variables
firebase functions:config:set \
  claude.api_key="your_claude_api_key" \
  gmail.client_id="your_gmail_client_id" \
  gmail.client_secret="your_gmail_client_secret" \
  gmail.access_token="your_access_token" \
  gmail.refresh_token="your_refresh_token"
```

### 3. Deploy Services
```bash
# Option 1: Use deployment script
chmod +x deploy.sh
./deploy.sh

# Option 2: Manual deployment
firebase deploy --only firestore:rules,firestore:indexes
firebase deploy --only functions
npm run build
firebase deploy --only hosting
```

## Post-Deployment Testing

### 1. Basic Functionality Tests
- [ ] User registration and login works
- [ ] Complaint submission processes successfully
- [ ] Dashboard shows submitted complaints
- [ ] Complaint details view displays properly

### 2. API Integration Tests
- [ ] Claude API enhances complaints (check function logs)
- [ ] Email discovery finds addresses
- [ ] Gmail API sends emails successfully
- [ ] Email monitoring receives responses

### 3. End-to-End Test
- [ ] Submit a test complaint
- [ ] Verify enhanced email generation
- [ ] Check email delivery (send to your own email)
- [ ] Reply to the email and verify response processing
- [ ] Test auto-reply functionality

## Production Configuration

### 1. Security Settings
- [ ] Review and tighten Firestore security rules
- [ ] Set up proper CORS policies
- [ ] Configure rate limiting
- [ ] Enable security monitoring

### 2. Monitoring Setup
- [ ] Set up Cloud Function monitoring
- [ ] Configure error reporting
- [ ] Set up usage alerts
- [ ] Monitor API quotas

### 3. Performance Optimization
- [ ] Enable Cloud Function concurrent execution
- [ ] Set up CDN for static assets
- [ ] Configure database indexes
- [ ] Optimize function cold starts

## Troubleshooting

### Common Issues

#### 1. Authentication Errors
```bash
# Check Firebase configuration
firebase projects:list
firebase use your-project-id
```

#### 2. Function Deployment Errors
```bash
# Check function logs
firebase functions:log

# Verify environment variables
firebase functions:config:get
```

#### 3. Gmail API Issues
```bash
# Test OAuth tokens in OAuth Playground
# Regenerate tokens if expired
# Check Gmail API quotas
```

#### 4. Claude API Issues
```bash
# Verify API key is valid
# Check usage limits
# Review API response format
```

## Maintenance Tasks

### Daily
- [ ] Monitor error logs
- [ ] Check email delivery rates
- [ ] Review complaint submission volume

### Weekly
- [ ] Review API usage and costs
- [ ] Check security alerts
- [ ] Update dependencies if needed

### Monthly
- [ ] Analyze system performance
- [ ] Review user feedback
- [ ] Plan feature updates
- [ ] Update documentation

## Support Resources

- **Firebase Console**: https://console.firebase.google.com/
- **Google Cloud Console**: https://console.cloud.google.com/
- **Anthropic Dashboard**: https://console.anthropic.com/
- **Project Documentation**: README.md
- **Architecture Guide**: system-architecture.md
- **Technical Specs**: technical-specifications.md

## Emergency Contacts

- Firebase Support: [Firebase Support](https://firebase.google.com/support)
- Google Cloud Support: [GCP Support](https://cloud.google.com/support)
- Anthropic Support: [Anthropic Support](https://www.anthropic.com/support)

---

**Last Updated**: $(date)
**Version**: 1.0.0