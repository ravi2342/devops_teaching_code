#!/bin/bash
################################################################################
# SCRIPT: Automated Backup
# PURPOSE: Create compressed backups of critical directories and maintain backup
#          history by keeping only the 5 most recent backups
# USAGE: ./2_backup.sh
# OUTPUT: Creates .tar.gz files in /tmp/backups/ and removes old ones
# NOTE: Backs up /etc (configurations) and /home (user data)
################################################################################

BACKUP_DIR="/tmp/backups"
BACKUP_DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p "$BACKUP_DIR"  # Create backup directory if it doesn't exist

# Create compressed archive of important directories
echo "Creating backup..."
# Create tar.gz archive: -c=create, -z=gzip, -f=file, 2>/dev/null=suppress errors
tar -czf "$BACKUP_DIR/backup_$BACKUP_DATE.tar.gz" /etc /home 2>/dev/null

if [ $? -eq 0 ]; then  # Check if tar command succeeded (exit code 0)
    size=$(du -sh "$BACKUP_DIR/backup_$BACKUP_DATE.tar.gz" | cut -f1)  # Get file size
    echo "✓ Backup created: $BACKUP_DIR/backup_$BACKUP_DATE.tar.gz ($size)"  # Success message
else
    echo "✗ Backup failed"
    exit 1
fi

# Retention policy: Keep only last 5 backups to save disk space
echo "Cleaning old backups..."
# ls -t = sort by modification time, tail -n +6 = keep 5, delete rest
ls -t "$BACKUP_DIR"/backup_*.tar.gz | tail -n +6 | xargs rm -f
echo "Done"
