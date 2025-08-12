# Fine-Shout: Technical Specifications

## API Integration Specifications

### Claude API Integration

#### Authentication
```javascript
const CLAUDE_API_KEY = process.env.CLAUDE_API_KEY;
const CLAUDE_API_URL = 'https://api.anthropic.com/v1/messages';

const headers = {
  'Content-Type': 'application/json',
  'x-api-key': CLAUDE_API_KEY,
  'anthropic-version': '2023-06-01'
};
```

#### Email Enhancement Function
```javascript
async function enhanceComplaint(originalComplaint, targetEntity) {
  const prompt = `Transform this complaint into a professional, impactful email that maintains the core message while improving tone and persuasiveness. The complaint is about: ${targetEntity}

Original complaint: "${originalComplaint}"

Please enhance this complaint to:
1. Use professional, assertive language
2. Clearly state the issue and desired resolution
3. Maintain the complainant's original intent
4. Include appropriate urgency without being aggressive
5. Structure it as a formal complaint email

Enhanced email:`;

  const response = await fetch(CLAUDE_API_URL, {
    method: 'POST',
    headers,
    body: JSON.stringify({
      model: 'claude-3-sonnet-20240229',
      max_tokens: 1000,
      messages: [{
        role: 'user',
        content: prompt
      }]
    })
  });

  return response.json();
}
```

### Gmail API Integration

#### OAuth 2.0 Setup
```javascript
const { google } = require('googleapis');

const oauth2Client = new google.auth.OAuth2(
  process.env.GMAIL_CLIENT_ID,
  process.env.GMAIL_CLIENT_SECRET,
  process.env.GMAIL_REDIRECT_URI
);

// Set credentials from stored tokens
oauth2Client.setCredentials({
  access_token: process.env.GMAIL_ACCESS_TOKEN,
  refresh_token: process.env.GMAIL_REFRESH_TOKEN
});

const gmail = google.gmail({ version: 'v1', auth: oauth2Client });
```

#### Email Sending Function
```javascript
async function sendComplaintEmail(to, subject, htmlBody, plainBody) {
  const email = [
    `To: ${to}`,
    `Subject: ${subject}`,
    'Content-Type: text/html; charset=utf-8',
    'MIME-Version: 1.0',
    '',
    htmlBody
  ].join('\n');

  const encodedEmail = Buffer.from(email).toString('base64url');

  try {
    const result = await gmail.users.messages.send({
      userId: 'me',
      requestBody: {
        raw: encodedEmail
      }
    });
    return { success: true, messageId: result.data.id };
  } catch (error) {
    return { success: false, error: error.message };
  }
}
```

## Email Discovery Implementation

### Domain Pattern Logic
```javascript
class EmailDiscovery {
  constructor() {
    this.commonPatterns = [
      'info@{domain}',
      'contact@{domain}',
      'support@{domain}',
      'complaints@{domain}',
      'customer.service@{domain}',
      'help@{domain}',
      'admin@{domain}',
      'office@{domain}'
    ];
  }

  generateEmailCandidates(companyName, websiteUrl) {
    const domain = this.extractDomain(websiteUrl);
    const emails = [];

    // Pattern-based emails
    this.commonPatterns.forEach(pattern => {
      emails.push({
        email: pattern.replace('{domain}', domain),
        source: 'pattern',
        confidence: 0.6
      });
    });

    // Executive patterns based on company name
    const execPatterns = this.generateExecutiveEmails(companyName, domain);
    emails.push(...execPatterns);

    return emails;
  }

  generateExecutiveEmails(companyName, domain) {
    const roles = ['ceo', 'manager', 'director', 'president'];
    return roles.map(role => ({
      email: `${role}@${domain}`,
      source: 'executive_pattern',
      confidence: 0.4
    }));
  }

  extractDomain(url) {
    try {
      const hostname = new URL(url).hostname;
      return hostname.replace(/^www\./, '');
    } catch {
      return url.replace(/^www\./, '');
    }
  }
}
```

### Web Scraping Module
```javascript
const puppeteer = require('puppeteer');

class WebScraper {
  async scrapeContactEmails(websiteUrl) {
    let browser;
    try {
      browser = await puppeteer.launch({ headless: true });
      const page = await browser.newPage();
      
      // Set user agent to avoid blocking
      await page.setUserAgent('Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36');
      
      await page.goto(websiteUrl, { waitUntil: 'networkidle2', timeout: 30000 });
      
      // Look for contact page links
      const contactLinks = await this.findContactPageLinks(page);
      const emails = new Set();
      
      // Scrape main page
      const mainPageEmails = await this.extractEmailsFromPage(page);
      mainPageEmails.forEach(email => emails.add(email));
      
      // Scrape contact pages
      for (const link of contactLinks.slice(0, 3)) { // Limit to 3 pages
        try {
          await page.goto(link, { waitUntil: 'networkidle2', timeout: 15000 });
          const pageEmails = await this.extractEmailsFromPage(page);
          pageEmails.forEach(email => emails.add(email));
        } catch (error) {
          console.log(`Failed to scrape ${link}:`, error.message);
        }
      }
      
      return Array.from(emails).map(email => ({
        email,
        source: 'scraped',
        confidence: 0.8
      }));
      
    } catch (error) {
      console.error('Scraping failed:', error);
      return [];
    } finally {
      if (browser) await browser.close();
    }
  }

  async findContactPageLinks(page) {
    return await page.evaluate(() => {
      const links = Array.from(document.querySelectorAll('a[href]'));
      const contactKeywords = ['contact', 'about', 'team', 'support', 'help'];
      
      return links
        .filter(link => {
          const href = link.href.toLowerCase();
          const text = link.textContent.toLowerCase();
          return contactKeywords.some(keyword => 
            href.includes(keyword) || text.includes(keyword)
          );
        })
        .map(link => link.href)
        .slice(0, 5); // Limit results
    });
  }

  async extractEmailsFromPage(page) {
    return await page.evaluate(() => {
      const emailRegex = /[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}/g;
      const pageText = document.body.innerText;
      const emails = pageText.match(emailRegex) || [];
      
      // Filter out common false positives
      const validEmails = emails.filter(email => {
        const domain = email.split('@')[1];
        const invalidDomains = ['example.com', 'domain.com', 'email.com'];
        return !invalidDomains.includes(domain);
      });
      
      return [...new Set(validEmails)]; // Remove duplicates
    });
  }
}
```

## Firebase Security Rules

### Firestore Security Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only access their own data
    match /complaints/{complaintId} {
      allow read, write: if request.auth != null && request.auth.uid == resource.data.userId;
      allow create: if request.auth != null && request.auth.uid == request.resource.data.userId;
    }
    
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Email addresses are read-only for authenticated users
    match /email_addresses/{emailId} {
      allow read: if request.auth != null;
      allow write: if false; // Only cloud functions can write
    }
    
    // Email responses are linked to complaints
    match /email_responses/{responseId} {
      allow read: if request.auth != null && 
        request.auth.uid == get(/databases/$(database)/documents/complaints/$(resource.data.complaintId)).data.userId;
      allow write: if false; // Only cloud functions can write
    }
  }
}
```

### Cloud Function Security
```javascript
const admin = require('firebase-admin');
const functions = require('firebase-functions');

// Initialize Firebase Admin
admin.initializeApp();

// Middleware for authentication
function requireAuth(req, res, next) {
  const idToken = req.headers.authorization?.split('Bearer ')[1];
  
  if (!idToken) {
    return res.status(401).json({ error: 'No authorization token' });
  }
  
  admin.auth().verifyIdToken(idToken)
    .then(decodedToken => {
      req.user = decodedToken;
      next();
    })
    .catch(error => {
      res.status(401).json({ error: 'Invalid token' });
    });
}
```

## Rate Limiting and Error Handling

### Rate Limiting Implementation
```javascript
class RateLimiter {
  constructor() {
    this.requests = new Map();
  }

  isAllowed(userId, action, limit = 10, window = 3600000) { // 1 hour window
    const key = `${userId}:${action}`;
    const now = Date.now();
    
    if (!this.requests.has(key)) {
      this.requests.set(key, []);
    }
    
    const userRequests = this.requests.get(key);
    
    // Remove old requests outside the window
    const validRequests = userRequests.filter(timestamp => 
      now - timestamp < window
    );
    
    if (validRequests.length >= limit) {
      return false;
    }
    
    validRequests.push(now);
    this.requests.set(key, validRequests);
    return true;
  }
}
```

### Error Handling Patterns
```javascript
class AppError extends Error {
  constructor(message, statusCode, isOperational = true) {
    super(message);
    this.statusCode = statusCode;
    this.isOperational = isOperational;
    Error.captureStackTrace(this, this.constructor);
  }
}

function asyncHandler(fn) {
  return (req, res, next) => {
    Promise.resolve(fn(req, res, next)).catch(next);
  };
}

function globalErrorHandler(error, req, res, next) {
  error.statusCode = error.statusCode || 500;
  
  console.error('Error:', {
    message: error.message,
    stack: error.stack,
    statusCode: error.statusCode,
    url: req.url,
    method: req.method,
    userId: req.user?.uid
  });
  
  if (error.isOperational) {
    res.status(error.statusCode).json({
      success: false,
      error: error.message
    });
  } else {
    res.status(500).json({
      success: false,
      error: 'Something went wrong'
    });
  }
}
```

## Environment Variables Configuration

### Required Environment Variables
```bash
# Firebase Configuration
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_PRIVATE_KEY=your-private-key
FIREBASE_CLIENT_EMAIL=your-client-email

# Claude API
CLAUDE_API_KEY=your-claude-api-key

# Gmail API
GMAIL_CLIENT_ID=your-gmail-client-id
GMAIL_CLIENT_SECRET=your-gmail-client-secret
GMAIL_REDIRECT_URI=your-redirect-uri
GMAIL_ACCESS_TOKEN=your-access-token
GMAIL_REFRESH_TOKEN=your-refresh-token

# Application Settings
NODE_ENV=production
LOG_LEVEL=info
RATE_LIMIT_WINDOW=3600000
RATE_LIMIT_MAX_REQUESTS=10
```

## Testing Strategy

### Unit Tests
```javascript
// Example test for email enhancement
describe('Email Enhancement', () => {
  test('should enhance complaint text', async () => {
    const originalComplaint = "This company is terrible!";
    const enhanced = await enhanceComplaint(originalComplaint, "XYZ Corp");
    
    expect(enhanced).toBeDefined();
    expect(enhanced.length).toBeGreaterThan(originalComplaint.length);
    expect(enhanced).not.toContain("terrible");
  });
});

// Example test for email discovery
describe('Email Discovery', () => {
  test('should generate email candidates', () => {
    const discovery = new EmailDiscovery();
    const emails = discovery.generateEmailCandidates("Test Company", "https://testcompany.com");
    
    expect(emails).toHaveLength(12); // 8 common + 4 executive patterns
    expect(emails[0].email).toBe("info@testcompany.com");
  });
});
```

### Integration Tests
```javascript
describe('End-to-End Complaint Flow', () => {
  test('should process complaint from submission to email sending', async () => {
    // Mock user authentication
    const mockUser = { uid: 'test-user-123' };
    
    // Submit complaint
    const complaint = {
      complainantName: "John Doe",
      complaintText: "Poor service quality",
      targetEntity: "Example Corp",
      maintainComplaint: true
    };
    
    const result = await processComplaint(complaint, mockUser);
    expect(result.success).toBe(true);
    expect(result.complaintId).toBeDefined();
  });
});
```

## Performance Optimization

### Database Optimization
- Index frequently queried fields (userId, status, createdAt)
- Use composite indexes for complex queries
- Implement data archival for old complaints
- Cache email addresses for faster lookup

### API Optimization
- Implement request caching for Claude API responses
- Use connection pooling for external API calls
- Compress responses and enable gzip
- Implement lazy loading for dashboard data

### Frontend Optimization
- Code splitting and lazy loading
- Image optimization and compression
- Service worker for offline functionality
- Progressive Web App (PWA) features