#!/bin/bash
# ==============================================================================
# Title:       Backup Helper Functions
# Description: Library providing date formatting, archive integrity validation,
#              and non-interactive SFTP remote transfer functions.
# ==============================================================================

get_date()          { date '+%Y_%m_%d'; }
get_year()          { date '+%Y'; }
get_month()         { date '+%m'; }
get_day_number()    { date '+%-d'; }

is_archive_invalid() {
    ! bzip2 -t "$1" 2>/dev/null
}

## Transfers a local archive to the remote backup server and verifies its integrity
transfer_remote() {  
    local archive="$1"
    local remote_dir="/srv/remote-vault/$(get_year)/$(get_month)"
    local filename="${archive##*/}"

    # Non-interactive SFTP transfer to backup node
    sftp -b - "backup-user@backup-server.internal" <<FIN || return 1
cd $remote_dir
put $archive
FIN

    # Remote integrity verification
    ssh "backup-user@backup-server.internal" bzip2 -t "$remote_dir/$filename"
    case $? in
        0)   return 0 ;;
        255) echo "Error: SSH connection failure."; return 1 ;;
        *)   echo "Error: Remote archive validation failed on $remote_dir/$filename"; return 1 ;;
    esac
}
