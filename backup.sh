#!/bin/bash

# Load config
source ./config.env

DATE=$(date +%Y-%m-%d_%H-%M-%S)
BACKUP_NAME="backup_$DATE.tar.gz"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

handle_error() {
    log "❌ ERROR: $1"
    exit 1
}

check_dependencies() {
    command -v aws >/dev/null 2>&1 || handle_error "AWS CLI not installed"
    command -v tar >/dev/null 2>&1 || handle_error "tar not installed"
}

create_backup() {
    mkdir -p "$BACKUP_DIR" || handle_error "Cannot create backup dir"

    tar -czf "$BACKUP_DIR/$BACKUP_NAME" "$SOURCE_DIR" \
        || handle_error "Backup failed"

    log "✅ Backup created: $BACKUP_NAME"
}

upload_s3() {
    aws s3 cp "$BACKUP_DIR/$BACKUP_NAME" "$S3_BUCKET/" \
        || handle_error "Upload failed"

    log "☁️ Uploaded to S3"
}

cleanup_local() {
    find "$BACKUP_DIR" -type f -mtime +$RETENTION_DAYS -delete
    log "🧹 Local cleanup done"
}

cleanup_s3() {
    aws s3 ls "$S3_BUCKET/" | while read -r line; do
        file_date=$(echo $line | awk '{print $1}')
        file_name=$(echo $line | awk '{print $4}')

        file_ts=$(date -d "$file_date" +%s)
        now_ts=$(date +%s)

        days=$(( (now_ts - file_ts) / 86400 ))

        if [ "$days" -gt "$RETENTION_DAYS" ]; then
            aws s3 rm "$S3_BUCKET/$file_name"
            log "🗑️ Removed old S3 file: $file_name"
        fi
    done
}

main() {
    log "🚀 Backup started"

    check_dependencies
    create_backup
    upload_s3
    cleanup_local
    cleanup_s3

    log "✅ Backup completed"
}

main