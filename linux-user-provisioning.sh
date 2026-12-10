#!/bin/bash
# ==============================================================================
# Title:       Automated Batch User Provisioning Script
# Description: Reads configuration lists for usernames, groups, and shell 
#              assignments, allocating secure UIDs within system policy ranges.
# Author:      ASIR Tech Lead Portfolio
# ==============================================================================

set -euo pipefail

error() { echo "Error: Provisioning failed." >&2; exit 1; }

[[ $# -ne 1 || ! -d "$1" ]] && error

work_dir="$1"
name_file="$work_dir/users.list"
group_file="$work_dir/groups.list"
shell_file="$work_dir/shells.list"
output_file="$work_dir/candidates.passwd"
> "$output_file"

for file in "$name_file" "$group_file" "$shell_file"; do
    [[ ! -e "$file" ]] && error
done

# Read UID range from policy
while read -r key value _; do
    [[ "$key" == "UID_MIN" ]] && uid_min="$value"
    [[ "$key" == "UID_MAX" ]] && uid_max="$value"
done < /etc/login.defs

staff_gid=$(grep "^staff:" /etc/group | cut -d: -f3)

while IFS=: read -r type path _; do
    [[ "$type" == "1" ]] && shell_odd="$path"
    [[ "$type" == "2" ]] && shell_even="$path"
done < "$shell_file"

current_uid="$uid_min"

while IFS= read -r username; do
    [[ -z "$username" ]] && continue

    while cut -d: -f3 /etc/passwd "$output_file" | grep -qx "$current_uid"; do
        current_uid=$((current_uid + 1))
        [[ "$current_uid" -gt "$uid_max" ]] && error
    done
    [[ "$current_uid" -gt "$uid_max" ]] && error

    group_name=$(grep -m1 "^${username}:" "$group_file" | cut -d: -f2)
    gid=$(grep -m1 "^${group_name}:" /etc/group | cut -d: -f3)
    [[ -z "$gid" ]] && gid="$staff_gid"

    if (( current_uid % 2 != 0 )); then
        user_shell="$shell_odd"
    else
        user_shell="$shell_even"
    fi

    echo "${username}:x:${current_uid}:${gid}::/home/${username}:${user_shell}" >> "$output_file"
    ((current_uid++))
done < "$name_file"
