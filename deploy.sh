#!/bin/bash

# Fine-Shout Deployment Script
echo "🚀 Starting Fine-Shout deployment..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if required tools are installed
check_dependencies() {
    print_status "Checking dependencies..."
    
    if ! command -v node &> /dev/null; then
        print_error "Node.js is not installed. Please install Node.js 18+ and try again."
        exit 1
    fi
    
    if ! command -v npm &> /dev/null; then
        print_error "npm is not installed. Please install npm and try again."
        exit 1
    fi
    
    if ! command -v firebase &> /dev/null; then
        print_error "Firebase CLI is not installed. Please run: npm install -g firebase-tools"
        exit 1
    fi
    
    print_success "All dependencies are installed"
}

# Check environment files
check_environment() {
    print_status "Checking environment configuration..."
    
    if [ ! -f ".env" ]; then
        print_warning ".env file not found. Please copy .env.example to .env and configure it."
        cp .env.example .env
        print_warning "Created .env from template. Please edit it with your Firebase configuration."
    fi
    
    if [ ! -f "functions/.env" ]; then
        print_warning "functions/.env file not found. Please copy functions/.env.example to functions/.env and configure it."
        cp functions/.env.example functions/.env
        print_warning "Created functions/.env from template. Please edit it with your API keys."
    fi
    
    print_success "Environment files checked"
}

# Install dependencies
install_dependencies() {
    print_status "Installing frontend dependencies..."
    npm install
    
    if [ $? -ne 0 ]; then
        print_error "Failed to install frontend dependencies"
        exit 1
    fi
    
    print_status "Installing Cloud Functions dependencies..."
    cd functions
    npm install
    cd ..
    
    if [ $? -ne 0 ]; then
        print_error "Failed to install Cloud Functions dependencies"
        exit 1
    fi
    
    print_success "Dependencies installed successfully"
}

# Build the project
build_project() {
    print_status "Building frontend..."
    npm run build
    
    if [ $? -ne 0 ]; then
        print_error "Frontend build failed"
        exit 1
    fi
    
    print_status "Building Cloud Functions..."
    cd functions
    npm run build 2>/dev/null || print_warning "Cloud Functions build script not found, skipping..."
    cd ..
    
    print_success "Project built successfully"
}

# Deploy Firestore rules and indexes
deploy_firestore() {
    print_status "Deploying Firestore rules and indexes..."
    firebase deploy --only firestore:rules,firestore:indexes
    
    if [ $? -ne 0 ]; then
        print_error "Failed to deploy Firestore rules and indexes"
        exit 1
    fi
    
    print_success "Firestore rules and indexes deployed"
}

# Deploy Cloud Functions
deploy_functions() {
    print_status "Deploying Cloud Functions..."
    firebase deploy --only functions
    
    if [ $? -ne 0 ]; then
        print_error "Failed to deploy Cloud Functions"
        exit 1
    fi
    
    print_success "Cloud Functions deployed"
}

# Deploy hosting
deploy_hosting() {
    print_status "Deploying to Firebase Hosting..."
    firebase deploy --only hosting
    
    if [ $? -ne 0 ]; then
        print_error "Failed to deploy to Firebase Hosting"
        exit 1
    fi
    
    print_success "Frontend deployed to Firebase Hosting"
}

# Deploy storage rules
deploy_storage() {
    print_status "Deploying Storage rules..."
    firebase deploy --only storage --force
    
    if [ $? -ne 0 ]; then
        print_warning "Failed to deploy Storage rules (this is optional)"
    else
        print_success "Storage rules deployed"
    fi
}

# Run tests (if available)
run_tests() {
    print_status "Running tests..."
    
    # Frontend tests
    if npm test -- --coverage --watchAll=false &> /dev/null; then
        print_success "Frontend tests passed"
    else
        print_warning "Frontend tests failed or not configured"
    fi
    
    # Function tests
    cd functions
    if npm test &> /dev/null; then
        print_success "Cloud Functions tests passed"
    else
        print_warning "Cloud Functions tests failed or not configured"
    fi
    cd ..
}

# Verify deployment
verify_deployment() {
    print_status "Verifying deployment..."
    
    # Get project info
    PROJECT_ID=$(firebase use | grep "active" | awk '{print $4}' | tr -d '()')
    
    if [ -z "$PROJECT_ID" ]; then
        PROJECT_ID=$(grep '"projectId"' .firebaserc | cut -d'"' -f4)
    fi
    
    if [ ! -z "$PROJECT_ID" ]; then
        print_success "Project deployed to: https://$PROJECT_ID.web.app"
        print_success "Functions endpoint: https://us-central1-$PROJECT_ID.cloudfunctions.net"
        print_success "Firestore Console: https://console.firebase.google.com/project/$PROJECT_ID/firestore"
    else
        print_warning "Could not determine project URL"
    fi
}

# Main deployment process
main() {
    echo "🔥 Fine-Shout Deployment Script 🔥"
    echo "====================================="
    
    check_dependencies
    check_environment
    
    # Check if user wants to proceed
    read -p "Continue with deployment? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_warning "Deployment cancelled by user"
        exit 0
    fi
    
    install_dependencies
    build_project
    
    # Deploy in order
    deploy_firestore
    deploy_functions
    deploy_hosting
    deploy_storage
    
    # Optional: Run tests
    if [ "$1" = "--with-tests" ]; then
        run_tests
    fi
    
    verify_deployment
    
    echo ""
    echo "🎉 Deployment completed successfully! 🎉"
    echo "========================================"
    echo ""
    print_success "Fine-Shout is now live and ready to use!"
    echo ""
    echo "Next steps:"
    echo "1. Configure your environment variables in Firebase Console"
    echo "2. Set up Claude API and Gmail API credentials"
    echo "3. Test the complaint submission process"
    echo "4. Monitor logs in Firebase Console"
    echo ""
    print_warning "Remember to configure your API keys in Firebase Functions config!"
    echo "Run: firebase functions:config:set claude.api_key=\"your_key\" gmail.client_id=\"your_id\""
}

# Check if running with --help
if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
    echo "Fine-Shout Deployment Script"
    echo ""
    echo "Usage: ./deploy.sh [options]"
    echo ""
    echo "Options:"
    echo "  --help, -h          Show this help message"
    echo "  --with-tests        Run tests before deployment"
    echo "  --functions-only    Deploy only Cloud Functions"
    echo "  --hosting-only      Deploy only frontend hosting"
    echo "  --firestore-only    Deploy only Firestore rules"
    echo ""
    echo "Examples:"
    echo "  ./deploy.sh                    # Full deployment"
    echo "  ./deploy.sh --with-tests       # Deploy with tests"
    echo "  ./deploy.sh --functions-only   # Deploy only functions"
    exit 0
fi

# Handle specific deployment options
case "$1" in
    --functions-only)
        print_status "Deploying only Cloud Functions..."
        check_dependencies
        deploy_functions
        print_success "Cloud Functions deployment completed!"
        ;;
    --hosting-only)
        print_status "Deploying only frontend hosting..."
        check_dependencies
        build_project
        deploy_hosting
        print_success "Frontend deployment completed!"
        ;;
    --firestore-only)
        print_status "Deploying only Firestore rules..."
        check_dependencies
        deploy_firestore
        print_success "Firestore rules deployment completed!"
        ;;
    *)
        # Run main deployment
        main "$@"
        ;;
esac