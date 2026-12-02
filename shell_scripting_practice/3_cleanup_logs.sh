#!/bin/bash
################################################################################
# SCRIPT: Log File Cleanup and Management
# PURPOSE: Remove old log files (>30 days) and compress recent logs (>7 days)
#          to save disk space while keeping recent logs accessible
# USAGE: sudo ./3_cleanup_logs.sh  (requires root)
# OUTPUT: Deletes old logs, compresses recent ones, shows final size
################################################################################

LOG_DIR="/var/log"
DAYS=30  # Delete logs older than 30 days

echo "Cleaning logs older than $DAYS days..."

# Remove old logs: find files modified more than DAYS ago and delete
find "$LOG_DIR" -type f -name "*.log" -mtime +$DAYS -delete
echo "✓ Old logs deleted (older than $DAYS days)"

# Compress recent logs: find files 7+ days old but not already compressed
find "$LOG_DIR" -type f -name "*.log" -mtime +7 ! -name "*.gz" -exec gzip {} \;
echo "✓ Recent logs compressed (saves space while keeping them accessible)"

# Show disk space statistics after cleanup
echo ""
echo "Current log directory size:"
du -sh "$LOG_DIR"  # Display human-readable total size
