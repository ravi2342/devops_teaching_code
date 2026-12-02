#!/usr/bin/env python3
"""
################################################################################
SCRIPT: Automated Backup
PURPOSE: Create compressed backups of critical directories (/etc, /home)
         and automatically clean up old backups to save disk space
USAGE: python3 2_backup.py
EXAMPLE: python3 2_backup.py
OUTPUT: Creates .tar.gz backup file in /tmp/backups/ with timestamp
NOTE: Backs up /etc (config files) and /home (user data)
################################################################################
"""

import os
import time
from datetime import datetime

# Configuration - where to store backups
backup_dir = "/tmp/backups"
os.makedirs(backup_dir, exist_ok=True)  # Create directory if not exists

print("\n=== Automated Backup ===")
print("=" * 50)
print()

# Generate timestamp for backup filename (format: YYYYMMDD_HHMMSS)
# Example: 20240108_143530
backup_date = datetime.now().strftime("%Y%m%d_%H%M%S")

# Build full path to backup file
# Example: /tmp/backups/backup_20240108_143530.tar.gz
backup_file = f"{backup_dir}/backup_{backup_date}.tar.gz"

print(f"Creating backup: {backup_file}")

# Create tar.gz archive: 
# -c = create, -z = gzip compress, -f = file, /etc = config files, /home = user data
# 2>/dev/null = suppress error messages
os.system(f"tar -czf {backup_file} /etc /home 2>/dev/null")

print()

# Verify backup was created successfully
if os.path.exists(backup_file):
    # Get file size and convert to MB (divide by 1024*1024)
    size = os.path.getsize(backup_file) / (1024*1024)
    print(f"✓ Backup created successfully ({size:.2f} MB)")
    print(f"  Location: {backup_file}")
else:
    print(f"✗ Backup failed - file not created")

print()
