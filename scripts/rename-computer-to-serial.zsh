#!/bin/zsh

# Naming Macs by serial keeps inventory searchable and avoids names like "Dave's MacBook Air"
serial_number=$(ioreg -c IOPlatformExpertDevice -d 2 | awk -F'"' '/IOPlatformSerialNumber/ {print $4}')

# Jamf passes policy parameters from $4 onwards, so the prefix can change per policy without editing the script
name_prefix="${4:-MAC}"
new_name="${name_prefix}-${serial_number}"

/usr/local/bin/jamf setComputerName -name "$new_name"
echo "Renamed this Mac to ${new_name}"
