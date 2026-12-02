#!/usr/bin/env python3
"""
################################################################################
SCRIPT: Docker Cleanup and Disk Optimization
PURPOSE: Remove unused Docker resources (stopped containers, dangling images,
         unused volumes) to free up disk space and keep Docker clean
USAGE: python3 5_docker_cleanup.py
EXAMPLE: python3 5_docker_cleanup.py
OUTPUT: Shows cleanup progress and Docker disk usage after cleanup
NOTE: Safe to run - only removes unused/orphaned resources
      Requires Docker to be installed and running
################################################################################
"""

import os
import sys

print("\n=== Docker Cleanup ===")
print("=" * 50)
print()
print("Removing unused Docker resources...")
print()

# List of cleanup commands to run
# Each tuple contains (description, docker command)
commands = [
    ("Removing stopped containers", "docker container prune -f"),
    ("Removing dangling images", "docker image prune -f"),
    ("Removing unused volumes", "docker volume prune -f"),
]

# Execute each cleanup command
for description, cmd in commands:
    print(f"• {description}")
    # -f = force (no confirmation), 2>/dev/null = suppress error messages
    result = os.system(f"{cmd} 2>/dev/null")
    
    if result == 0:
        print("  ✓ Done")
    else:
        # If command fails, Docker may not be installed or running
        print("  (Note: Docker may not be running or installed)")

print()
print("Docker Disk Usage After Cleanup:")
print("-" * 50)
# Show Docker system statistics (images, containers, volumes sizes)
# 2>/dev/null = suppress errors, || echo = show message if docker unavailable
os.system("docker system df 2>/dev/null || echo 'Docker not available or not running'")

print()
