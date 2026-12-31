#!/bin/bash
set -euo pipefail
umask 077

backup_dir="$HOME/homelab/backups"
timestamp=$(date -u +%Y-%m-%d_%H-%M-%S)
archive="$backup_dir/website_$timestamp.tar.gz"
mkdir -p "$backup_dir"

# Keep unfinished backups out of the Windows transfer.
temp=$(mktemp "$backup_dir/.website.XXXXXX")
trap 'rm -f "$temp"' EXIT
tar -czf "$temp" -C /var/www html
gzip -t "$temp"
tar -tzf "$temp" > /dev/null
mv "$temp" "$archive"
echo "Backup successful: $archive"
echo "Backup size: $(du -h "$archive" | cut -f1)"

# Keep seven days of website backups.
find "$backup_dir" -maxdepth 1 -type f -name 'website_*.tar.gz' -mmin +10080 -delete
