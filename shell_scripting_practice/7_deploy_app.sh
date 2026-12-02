#!/bin/bash
################################################################################
# SCRIPT: Git-based Application Deployment
# PURPOSE: Clone or update application code from git repository and deploy
# USAGE: ./7_deploy_app.sh <repo_url> [branch]
# EXAMPLES:
#   ./7_deploy_app.sh https://github.com/user/myapp.git main
#   ./7_deploy_app.sh https://github.com/user/myapp.git develop
# OUTPUT: Clones/updates repo in /opt/app and shows latest commit
################################################################################

REPO_URL="${1:-https://github.com/yourname/yourrepo.git}"  # Git repository URL
DEPLOY_DIR="/opt/app"  # Where to deploy the application
BRANCH="${2:-main}"  # Git branch to deploy (default: main)

echo "=== Deploying Application ==="
echo "Repository: $REPO_URL"
echo "Branch: $BRANCH"
echo ""

# Create deploy directory if not exists
mkdir -p "$DEPLOY_DIR"

# Check if repo already exists and update, or clone fresh
if [ -d "$DEPLOY_DIR/.git" ]; then
    echo "Updating existing repository..."
    cd "$DEPLOY_DIR"
    git fetch origin  # Get latest changes from remote
    git checkout "$BRANCH"  # Switch to desired branch
    git pull origin "$BRANCH"  # Pull latest code
else
    echo "Cloning repository for first time..."
    git clone --branch "$BRANCH" "$REPO_URL" "$DEPLOY_DIR"  # Clone specific branch
fi

# Check if git commands succeeded (exit code 0)
if [ $? -eq 0 ]; then
    echo ""
    echo "✓ Deployment successful"
    echo "Latest commit info:"
    cd "$DEPLOY_DIR"
    git log -1 --oneline  # Show latest commit
else
    echo "✗ Deployment failed - check git URL and permissions"
    exit 1
fi
