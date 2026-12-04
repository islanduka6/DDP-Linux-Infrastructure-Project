#!/bin/bash
# ==============================================================================
# Script Name: create_users.sh
# Description: Automates creation of 30 employee accounts and 4 department groups
#              (IT, Management, Sales, HR) from Users.txt for DDP ehf. (ddp.is).
# Usage:       sudo ./create_users.sh Users.txt
# ==============================================================================

# Ensure script is run as root
if [[ $EUID -ne 0 ]]; then
    echo "Error: Please run with sudo (e.g., sudo ./create_users.sh Users.txt)"
    exit 1
fi

USER_FILE="${1:-Users.txt}"
if [[ ! -f "$USER_FILE" ]]; then
    echo "Error: Users file '$USER_FILE' not found."
    exit 1
fi

echo "Starting automated user provisioning from $USER_FILE..."
echo "------------------------------------------------------------"

while IFS=',' read -r username password fullname department; do
    # Strip Windows carriage returns and whitespace
    username=$(echo "$username" | tr -d '\r' | xargs)
    password=$(echo "$password" | tr -d '\r' | xargs)
    fullname=$(echo "$fullname" | tr -d '\r' | xargs)
    department=$(echo "$department" | tr -d '\r' | xargs)

    # Skip blank lines and comment headers
    [[ -z "$username" || "$username" == \#* ]] && continue

    # Create department group if it does not exist yet
    if ! getent group "$department" > /dev/null; then
        groupadd "$department"
        echo "[GROUP] Created department group: $department"
    fi

    # Create user with home directory (-m), bash shell (-s), full name (-c), and department group (-G)
    if id "$username" &>/dev/null; then
        echo "[SKIP]  User $username already exists."
    else
        useradd -m -s /bin/bash -c "$fullname" -G "$department" "$username"
        echo "${username}:${password}" | chpasswd
        echo "[OK]    Created user: $username ($fullname) -> Group: $department"
    fi
done < "$USER_FILE"

echo "------------------------------------------------------------"
echo "Completed provisioning all users!"
