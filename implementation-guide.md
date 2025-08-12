# Fine-Shout: Implementation Guide

## Project Setup Instructions

### 1. Initial Project Structure
```
fine-shout/
├── public/
│   ├── index.html
│   ├── manifest.json
│   └── icons/
├── src/
│   ├── components/
│   │   ├── ComplaintForm.js
│   │   ├── Dashboard.js
│   │   ├── ComplaintDetail.js
│   │   └── Header.js
│   ├── services/
│   │   ├── firebase.js
│   │   ├── auth.js
│   │   └── api.js
│   ├── utils/
│   │   ├── validation.js
│   │   └── helpers.js
│   ├── styles/
│   │   ├── global.css
│   │   └── components.css
│   ├── App.js
│   └── index.js
├── functions/
│   ├── src/
│   │   ├── complaint-processor.js
│   │   ├── email-enhancer.js
│   │   ├── email-discovery.js
│   │   ├── email-sender.js
│   │   ├── response-monitor.js
│   │   └── utils/
│   ├── package.json
│   └── index.js
├── firebase.json
├── .firebaserc
├── package.json
└── README.md
```

### 2. Firebase Project Setup

#### Step 1: Create Firebase Project
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize Firebase project
firebase init

# Select the following:
# - Firestore: Configure security rules and indexes
# - Functions: Configure Cloud Functions
# - Hosting: Configure hosting
# - Storage: Configure Cloud Storage security rules
```

#### Step 2: Firebase Configuration
```javascript
// src/services/firebase.js
import { initializeApp } from 'firebase/app';
import { getAuth } from 'firebase/auth';
import { getFirestore } from 'firebase/firestore';
import { getFunctions } from 'firebase/functions';

const firebaseConfig = {
  apiKey: process.env.REACT_APP_FIREBASE_API_KEY,
  authDomain: process.env.REACT_APP_FIREBASE_AUTH_DOMAIN,
  projectId: process.env.REACT_APP_FIREBASE_PROJECT_ID,
  storageBucket: process.env.REACT_APP_FIREBASE_STORAGE_BUCKET,
  messagingSenderId: process.env.REACT_APP_FIREBASE_MESSAGING_SENDER_ID,
  appId: process.env.REACT_APP_FIREBASE_APP_ID
};

const app = initializeApp(firebaseConfig);
export const auth = getAuth(app);
export const db = getFirestore(app);
export const functions = getFunctions(app);
```

### 3. Frontend Implementation

#### Step 1: Install Dependencies
```bash
npm create-react-app fine-shout
cd fine-shout
npm install firebase
npm install @mui/material @emotion/react @emotion/styled
npm install @mui/icons-material
npm install axios
npm install react-router-dom
```

#### Step 2: Complaint Form Component
```javascript
// src/components/ComplaintForm.js
import React, { useState } from 'react';
import { 
  Container, 
  TextField, 
  Button, 
  FormControlLabel, 
  Checkbox, 
  Alert,
  Box,
  Typography,
  CircularProgress
} from '@mui/material';
import { submitComplaint } from '../services/api';

const ComplaintForm = () => {
  const [formData, setFormData] = useState({
    complainantName: '',
    complaintText: '',
    targetEntity: '',
    maintainComplaint: true
  });
  const [loading, setLoading] = useState(false);
  const [message, setMessage] = useState('');

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);
    setMessage('');

    try {
      const result = await submitComplaint(formData);
      if (result.success) {
        setMessage('Complaint submitted successfully!');
        setFormData({
          complainantName: '',
          complaintText: '',
          targetEntity: '',
          maintainComplaint: true
        });
      } else {
        setMessage('Failed to submit complaint. Please try again.');
      }
    } catch (error) {
      setMessage('An error occurred. Please try again.');
    }

    setLoading(false);
  };

  const handleChange = (e) => {
    const { name, value, checked, type } = e.target;
    setFormData(prev => ({
      ...prev,
      [name]: type === 'checkbox' ? checked : value
    }));
  };

  return (
    <Container maxWidth="md">
      <Box sx={{ mt: 4, mb: 4 }}>
        <Typography variant="h4" gutterBottom>
          Submit Your Complaint
        </Typography>
        
        {message && (
          <Alert severity={message.includes('success') ? 'success' : 'error'} sx={{ mb: 2 }}>
            {message}
          </Alert>
        )}

        <form onSubmit={handleSubmit}>
          <TextField
            fullWidth
            label="Your Name"
            name="complainantName"
            value={formData.complainantName}
            onChange={handleChange}
            required
            margin="normal"
          />

          <TextField
            fullWidth
            label="Who or what is your complaint about?"
            name="targetEntity"
            value={formData.targetEntity}
            onChange={handleChange}
            required
            margin="normal"
            helperText="e.g., Company name, organization, or individual"
          />

          <TextField
            fullWidth
            label="Describe your complaint or issue"
            name="complaintText"
            value={formData.complaintText}
            onChange={handleChange}
            required
            multiline
            rows={6}
            margin="normal"
            helperText={`${formData.complaintText.length}/2000 characters`}
            inputProps={{ maxLength: 2000 }}
          />

          <FormControlLabel
            control={
              <Checkbox
                name="maintainComplaint"
                checked={formData.maintainComplaint}
                onChange={handleChange}
              />
            }
            label="Keep my complaint active for follow-up responses"
            sx={{ mt: 2, mb: 2 }}
          />

          <Box sx={{ mt: 3 }}>
            <Button
              type="submit"
              variant="contained"
              size="large"
              disabled={loading}
              sx={{ minWidth: 200 }}
            >
              {loading ? <CircularProgress size={24} /> : 'Submit Complaint'}
            </Button>
          </Box>
        </form>
      </Box>
    </Container>
  );
};

export default ComplaintForm;
```

#### Step 3: API Service Layer
```javascript
// src/services/api.js
import { auth } from './firebase';
import { httpsCallable } from 'firebase/functions';
import { functions } from './firebase';

const processComplaint = httpsCallable(functions, 'processComplaint');
const getComplaints = httpsCallable(functions, 'getUserComplaints');
const getComplaintDetails = httpsCallable(functions, 'getComplaintDetails');

export const submitComplaint = async (complaintData) => {
  try {
    const user = auth.currentUser;
    if (!user) throw new Error('User not authenticated');

    const result = await processComplaint({
      ...complaintData,
      userId: user.uid
    });

    return result.data;
  } catch (error) {
    console.error('Error submitting complaint:', error);
    throw error;
  }
};

export const fetchUserComplaints = async () => {
  try {
    const user = auth.currentUser;
    if (!user) throw new Error('User not authenticated');

    const result = await getComplaints({ userId: user.uid });
    return result.data;
  } catch (error) {
    console.error('Error fetching complaints:', error);
    throw error;
  }
};

export const fetchComplaintDetails = async (complaintId) => {
  try {
    const user = auth.currentUser;
    if (!user) throw new Error('User not authenticated');

    const result = await getComplaintDetails({ 
      complaintId,
      userId: user.uid 
    });
    return result.data;
  } catch (error) {
    console.error('Error fetching complaint details:', error);
    throw error;
  }
};
```

### 4. Cloud Functions Implementation

#### Step 1: Initialize Functions
```bash
cd functions
npm install firebase-admin firebase-functions
npm install node-fetch puppeteer
npm install @anthropic-ai/sdk
npm install googleapis
```

#### Step 2: Main Cloud Function Handler
```javascript
// functions/index.js
const functions = require('firebase-functions');
const admin = require('firebase-admin');
const { processComplaint } = require('./src/complaint-processor');
const { monitorIncomingEmails } = require('./src/response-monitor');

admin.initializeApp();

// HTTP callable function for processing complaints
exports.processComplaint = functions.https.onCall(async (data, context) => {
  // Verify authentication
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
  }

  try {
    const result = await processComplaint(data, context.auth);
    return { success: true, ...result };
  } catch (error) {
    console.error('Process complaint error:', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});

// Scheduled function to monitor incoming emails
exports.monitorEmails = functions.pubsub.schedule('every 5 minutes').onRun(async (context) => {
  try {
    await monitorIncomingEmails();
    console.log('Email monitoring completed successfully');
  } catch (error) {
    console.error('Email monitoring failed:', error);
  }
});

// HTTP callable function to get user complaints
exports.getUserComplaints = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
  }

  try {
    const db = admin.firestore();
    const complaintsRef = db.collection('complaints')
      .where('userId', '==', context.auth.uid)
      .orderBy('createdAt', 'desc');
    
    const snapshot = await complaintsRef.get();
    const complaints = snapshot.docs.map(doc => ({
      id: doc.id,
      ...doc.data()
    }));

    return { success: true, complaints };
  } catch (error) {
    console.error('Get complaints error:', error);
    throw new functions.https.HttpsError('internal', error.message);
  }
});
```

#### Step 3: Complaint Processor
```javascript
// functions/src/complaint-processor.js
const admin = require('firebase-admin');
const { enhanceComplaintEmail } = require('./email-enhancer');
const { discoverEmails } = require('./email-discovery');
const { sendComplaintEmails } = require('./email-sender');

async function processComplaint(data, auth) {
  const db = admin.firestore();
  
  // Validate input data
  if (!data.complainantName || !data.complaintText || !data.targetEntity) {
    throw new Error('Missing required fields');
  }

  // Create complaint document
  const complaintData = {
    userId: auth.uid,
    complainantName: data.complainantName,
    complaintText: data.complaintText,
    targetEntity: data.targetEntity,
    maintainComplaint: data.maintainComplaint || false,
    status: 'processing',
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    sentEmails: [],
    responses: []
  };

  const complaintRef = await db.collection('complaints').add(complaintData);
  const complaintId = complaintRef.id;

  try {
    // Step 1: Enhance the complaint using Claude AI
    console.log('Enhancing complaint email...');
    const enhancedEmail = await enhanceComplaintEmail(
      data.complaintText, 
      data.targetEntity,
      data.complainantName
    );

    // Step 2: Discover email addresses
    console.log('Discovering email addresses...');
    const discoveredEmails = await discoverEmails(data.targetEntity);

    // Step 3: Send emails
    console.log('Sending complaint emails...');
    const emailResults = await sendComplaintEmails(
      discoveredEmails,
      enhancedEmail,
      data.complainantName,
      data.targetEntity
    );

    // Update complaint with results
    await complaintRef.update({
      enhancedEmail: enhancedEmail,
      sentEmails: emailResults.successful,
      status: emailResults.successful.length > 0 ? 'sent' : 'failed',
      emailsSentCount: emailResults.successful.length,
      updatedAt: admin.firestore.FieldValue.serverTimestamp()
    });

    return {
      complaintId,
      emailsSent: emailResults.successful.length,
      enhancedEmail: enhancedEmail
    };

  } catch (error) {
    // Update complaint status to failed
    await complaintRef.update({
      status: 'failed',
      error: error.message,
      updatedAt: admin.firestore.FieldValue.serverTimestamp()
    });
    
    throw error;
  }
}

module.exports = { processComplaint };
```

### 5. Development Workflow

#### Step 1: Local Development Setup
```bash
# Install dependencies for both frontend and functions
npm install
cd functions && npm install && cd ..

# Set up environment variables
# Create .env file in root directory
echo "REACT_APP_FIREBASE_API_KEY=your_api_key" >> .env
echo "REACT_APP_FIREBASE_AUTH_DOMAIN=your_project.firebaseapp.com" >> .env
# ... add other Firebase config variables

# Create functions/.env file
cd functions
echo "CLAUDE_API_KEY=your_claude_api_key" >> .env
echo "GMAIL_CLIENT_ID=your_gmail_client_id" >> .env
# ... add other function environment variables
```

#### Step 2: Testing Strategy
```bash
# Run frontend tests
npm test

# Run function tests locally
cd functions
npm test

# Test functions locally with Firebase emulator
firebase emulators:start --only functions,firestore,auth

# Test complete system locally
firebase serve --only hosting,functions
```

#### Step 3: Deployment Process
```bash
# Deploy functions first
firebase deploy --only functions

# Deploy firestore rules
firebase deploy --only firestore:rules

# Deploy frontend
firebase deploy --only hosting

# Deploy everything
firebase deploy
```

### 6. Monitoring and Maintenance

#### Logging Setup
```javascript
// functions/src/utils/logger.js
const functions = require('firebase-functions');

class Logger {
  static info(message, data = {}) {
    console.log(`[INFO] ${message}`, data);
  }

  static error(message, error = {}) {
    console.error(`[ERROR] ${message}`, {
      message: error.message,
      stack: error.stack,
      ...error
    });
  }

  static warn(message, data = {}) {
    console.warn(`[WARN] ${message}`, data);
  }
}

module.exports = Logger;
```

#### Performance Monitoring
```javascript
// Add to main functions file
const performance = require('perf_hooks').performance;

function measurePerformance(functionName, fn) {
  return async (...args) => {
    const start = performance.now();
    try {
      const result = await fn(...args);
      const end = performance.now();
      console.log(`${functionName} took ${end - start} milliseconds`);
      return result;
    } catch (error) {
      const end = performance.now();
      console.error(`${functionName} failed after ${end - start} milliseconds`, error);
      throw error;
    }
  };
}
```

### 7. Security Checklist

#### Pre-deployment Security Review
- [ ] Environment variables properly configured
- [ ] Firestore security rules tested
- [ ] Authentication flows verified
- [ ] API rate limiting implemented
- [ ] Input validation on all endpoints
- [ ] Error messages don't expose sensitive data
- [ ] HTTPS enforced for all communications
- [ ] User data encryption at rest
- [ ] Proper CORS configuration
- [ ] Security headers configured

#### Post-deployment Monitoring
- [ ] Monitor authentication failures
- [ ] Track API usage and rate limiting
- [ ] Monitor email delivery success rates
- [ ] Watch for spam or abuse patterns
- [ ] Regular security dependency updates
- [ ] Performance metrics tracking
- [ ] Error rate monitoring
- [ ] User feedback collection

### 8. Scaling Considerations

#### Performance Optimization
- Implement caching for email discovery results
- Use CDN for static assets
- Optimize database queries with proper indexes
- Implement pagination for large datasets
- Use connection pooling for external APIs

#### Cost Optimization
- Monitor Firebase usage and optimize queries
- Implement intelligent email discovery caching
- Use appropriate Claude API models for different tasks
- Optimize function execution time and memory usage
- Regular cleanup of old complaint data