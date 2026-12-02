#!/usr/bin/env python3
"""
################################################################################
SCRIPT: Log File Cleanup and Compression
PURPOSE: Remove old log files (>30 days) and compress recent logs (>7 days)
         to save disk space while keeping recent logs accessible
USAGE: sudo python3 6_cleanup_logs.py  (requires root privileges)
EXAMPLE: sudo python3 6_cleanup_logs.py
OUTPUT: Shows logs deleted, logs compressed, and final directory size
NOTE: Requires sudo/root to access /var/log directory
################################################################################
"""

import os
import sys

# Configuration
log_dir = "/var/log"  # System log directory
days_old = 30  # Delete logs older than this many days

print("\n=== Log File Cleanup ===")
print("=" * 50)
print()

# 1. DELETE OLD LOGS
print(f"Deleting logs older than {days_old} days...")
# find command:
#   -type f = find files only
#   -name '*.log' = match files ending in .log
#   -mtime +{days_old} = modified more than N days ago
#   -delete = delete matching files
#   2>/dev/null = suppress error messages
cmd = f"find {log_dir} -type f -name '*.log' -mtime +{days_old} -delete 2>/dev/null"
os.system(cmd)
print("✓ Old logs deleted")
print()

# 2. COMPRESS RECENT LOGS
print("Compressing recent logs (7+ days old)...")
# find command:
#   -mtime +7 = files modified more than 7 days ago
#   ! -name '*.gz' = exclude files already compressed
#   -exec gzip {} = run gzip on each matching file (compresses to .gz)
#   2>/dev/null = suppress error messages
cmd = f"find {log_dir} -type f -name '*.log' -mtime +7 ! -name '*.gz' -exec gzip {{}} \\; 2>/dev/null"
os.system(cmd)
print("✓ Recent logs compressed (saves ~80-90% space)")
print()

# 3. SHOW FINAL DISK USAGE
print("Current log directory size:")
print("-" * 50)
# du -sh = show disk usage in human-readable format (K, M, G)
os.system(f"du -sh {log_dir} 2>/dev/null")

print()
