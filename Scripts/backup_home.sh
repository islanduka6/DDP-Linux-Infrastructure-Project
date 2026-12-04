#!/bin/bash
# ==============================================================================
# Script Name: backup_home.sh
# Description: Creates a compressed weekly backup archive of all /home directories
#              for DDP ehf. (ddp.is) and retains archives for 30 days.
# Schedule:    Every Friday at midnight (0 0 * * 5) via root crontab.
# ==============================================================================

# Ensure script is executed as root so all user home directories can be read
if [[ $EUID -ne 0 ]]; then
    echo "Error: Please run backup_home.sh with sudo or as root."
    exit 1
fi

# Define source, backup destination, timestamp, and log file
SOURCE_DIR="/home"
BACKUP_DIR="/var/backups/home_backups"
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
ARCHIVE_NAME="home_backup_${TIMESTAMP}.tar.gz"
LOG_FILE="/var/log/home_backup.log"

# Create backup directory if it does not already exist
mkdir -p "$BACKUP_DIR"

echo "[$(date)] Starting weekly backup of $SOURCE_DIR..." | tee -a "$LOG_FILE"

# Create compressed tar.gz archive of /home
if tar -czpf "${BACKUP_DIR}/${ARCHIVE_NAME}" "$SOURCE_DIR" 2>> "$LOG_FILE"; then
    SIZE=$(du -sh "${BACKUP_DIR}/${ARCHIVE_NAME}" | awk '{print $1}')
    echo "[$(date)] SUCCESS: Created ${BACKUP_DIR}/${ARCHIVE_NAME} (Size: ${SIZE})" | tee -a "$LOG_FILE"
else
    echo "[$(date)] ERROR: Backup of $SOURCE_DIR failed!" | tee -a "$LOG_FILE"
    exit 1
fi

# Retention policy: delete backup archives older than 30 days
find "$BACKUP_DIR" -name "home_backup_*.tar.gz" -type f -mtime +30 -delete
echo "[$(date)] Retention check complete (archives older than 30 days pruned)." | tee -a "$LOG_FILE"
