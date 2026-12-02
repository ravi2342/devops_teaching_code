#!/usr/bin/env python3
"""
################################################################################
SCRIPT: Git-based Application Deployment
PURPOSE: Clone new Git repository or update existing one to deploy/update
         application code from Git remote repository
USAGE: python3 7_git_deployment.py <repo_url> [branch]
EXAMPLES:
  python3 7_git_deployment.py https://github.com/user/app.git main
  python3 7_git_deployment.py https://github.com/user/app.git develop
OUTPUT: Clones/updates repo in /opt/app and shows latest commit
NOTE: Requires git to be installed
      First deployment: clones repository
      Subsequent deployments: updates existing code
################################################################################
"""

import sys
import os

print("\n=== Git Application Deployment ===")
print("=" * 50)
print()

# Check if user provided repository URL
if len(sys.argv) < 2:
    print("Usage: python3 7_git_deployment.py <repo_url> [branch]")
    print()
    print("Examples:")
    print("  python3 7_git_deployment.py https://github.com/user/app.git main")
    print("  python3 7_git_deployment.py https://github.com/user/app.git develop")
    print()
    sys.exit(1)

# Get parameters from command line
repo_url = sys.argv[1]  # Git repository URL
branch = sys.argv[2] if len(sys.argv) > 2 else "main"  # Git branch (default: main)
deploy_dir = "/opt/app"  # Where to deploy the application

print(f"Repository: {repo_url}")
print(f"Branch: {branch}")
print(f"Deploy Location: {deploy_dir}")
print()

# Create deploy directory if it doesn't exist
os.makedirs(deploy_dir, exist_ok=True)

# Check if Git repository already exists (has .git folder)
if os.path.exists(f"{deploy_dir}/.git"):
    # Repository exists - update it
    print("Existing repository found. Updating...")
    print()
    
    # git commands to update:
    # fetch origin = get latest changes from remote
    # checkout branch = switch to desired branch
    # pull origin branch = merge remote changes into local
    os.system(f"cd {deploy_dir} && git fetch origin && git checkout {branch} && git pull origin {branch}")
else:
    # Repository doesn't exist - clone it
    print("No existing repository found. Cloning new repository...")
    print()
    
    # git clone command:
    # --branch = checkout specific branch immediately
    # repo_url = clone from this URL
    # deploy_dir = clone into this directory
    os.system(f"git clone --branch {branch} {repo_url} {deploy_dir}")

print()
print("Latest Commit:")
print("-" * 50)
# git log -1 --oneline = show latest commit (one line format)
os.system(f"cd {deploy_dir} && git log -1 --oneline 2>/dev/null || echo 'Deployment complete'")

print()
