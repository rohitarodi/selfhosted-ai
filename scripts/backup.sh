#!/bin/bash
# Backup all selfhosted-ai data

BACKUP_DIR="./backups/$(date +%Y-%m-%d_%H-%M-%S)"
mkdir -p "$BACKUP_DIR"

echo "🔄 Backing up to $BACKUP_DIR..."
cp -r ./data "$BACKUP_DIR/"
cp .env "$BACKUP_DIR/"

echo "✅ Backup complete: $BACKUP_DIR"
