#!/bin/bash
# ==============================================================================
# Title:       Linux Incremental Backup Manager
# Description: Performs automated daily incremental backups in cpio.bz2 format
#              of critical datasets and securely transfers them via SFTP to a
#              remote backup vault with integrity verification.
# Author:      ASIR Tech Lead Portfolio
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="/opt/admin/backup"
DATA_DIR="/srv/critical-data"
ARCHIVE_DIR="/var/backups/vault"

# Load helper functions or abort
if [[ -f "$SCRIPT_DIR/backup-helpers.sh" ]]; then
    source "$SCRIPT_DIR/backup-helpers.sh"
else
    echo "Error: Required helper library not found." >&2
    exit 1
fi

exec 1>"$ARCHIVE_DIR/$(get_date).log" 2>&1

level=$(( $(get_day_number) - 1 ))
archive_file="$ARCHIVE_DIR/$(get_date)_level${level}.cpio.bz2"

if (( level == 0 )); then
    rm -f "$ARCHIVE_DIR"/*.bz2 "$ARCHIVE_DIR"/nivel*
    touch "$ARCHIVE_DIR/nivel0"
    find "$DATA_DIR" | cpio -ocv | bzip2 -c > "$archive_file"
else
    prev_level=$(( level - 1 ))
    [[ ! -f "$ARCHIVE_DIR/nivel$prev_level" ]] && { echo "Error: Missing previous backup level $prev_level"; exit 1; }
    touch "$ARCHIVE_DIR/nivel$level"
    find "$DATA_DIR" -newer "$ARCHIVE_DIR/nivel$prev_level" | cpio -ocv | bzip2 -c > "$archive_file"
fi

if is_archive_invalid "$archive_file"; then
    echo "Error: Local archive integrity check failed for $archive_file"
    exit 1
fi

transfer_remote "$archive_file" && { echo "Backup and remote transfer completed successfully."; exit 0; }
echo "Error: Remote transfer failed."
exit 1
