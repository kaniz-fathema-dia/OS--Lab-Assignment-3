#!/usr/bin/env bash
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
PROJECT_DIR=$(cd -- "$SCRIPT_DIR/.." && pwd)
DEFAULT_CONTACTS_FILE="$PROJECT_DIR/data/contacts.tsv"
CONTACTS_FILE="${CONTACTS_FILE:-$DEFAULT_CONTACTS_FILE}"

trim_string() {
    local value=$1
    value="${value#"${value%%[![:space:]]*}"}"
    value="${value%"${value##*[![:space:]]}"}"
    printf '%s\n' "$value"
}

read_input() {
    local prompt=$1
    local __var=$2
    local value

    printf '%s' "$prompt"
    if ! IFS= read -r value; then
        [[ -t 0 ]] || echo
        echo "Error: no input received." >&2
        return 1
    fi
    [[ -t 0 ]] || echo
    printf -v "$__var" '%s' "$value"
    return 0
}

initialize_contacts_file() {
    local directory

    if [[ -d $CONTACTS_FILE ]]; then
        echo "Error: contacts file path is a directory: $CONTACTS_FILE" >&2
        exit 1
    fi

    if [[ ! -e $CONTACTS_FILE ]]; then
        directory=$(dirname -- "$CONTACTS_FILE")
        if ! mkdir -p -- "$directory" 2>/dev/null; then
            echo "Error: cannot create contacts directory: $directory" >&2
            exit 1
        fi
        if ! : > "$CONTACTS_FILE" 2>/dev/null; then
            echo "Error: cannot create contacts file: $CONTACTS_FILE" >&2
            exit 1
        fi
        echo "Initialized a new empty contacts file: $CONTACTS_FILE"
    fi
}

declare -a contact_names=()
declare -a contact_phones=()

load_contacts() {
    contact_names=()
    contact_phones=()

    if [[ ! -r $CONTACTS_FILE ]]; then
        echo "Error: contacts file is not readable: $CONTACTS_FILE" >&2
        exit 1
    fi

    local line name phone extra
    while IFS= read -r line || [[ -n $line ]]; do
        [[ -z $line ]] && continue
        if [[ $line != *$'\t'* ]]; then
            echo "Warning: skipping malformed contact line (no tab separator): $line" >&2
            continue
        fi
        IFS=$'\t' read -r name phone extra <<< "$line"
        if [[ -z $name || -z $phone || -n ${extra:-} ]]; then
            echo "Warning: skipping malformed contact line: $line" >&2
            continue
        fi
        contact_names+=("$name")
        contact_phones+=("$phone")
    done < "$CONTACTS_FILE"
}

save_contacts() {
    local directory temporary i

    if [[ -d $CONTACTS_FILE ]]; then
        echo "Error: contacts path is a directory: $CONTACTS_FILE" >&2
        return 1
    fi
    if [[ -e $CONTACTS_FILE && ! -w $CONTACTS_FILE ]]; then
        echo "Error: contacts file is not writable: $CONTACTS_FILE" >&2
        return 1
    fi

    directory=$(dirname -- "$CONTACTS_FILE")
    if ! mkdir -p -- "$directory" 2>/dev/null; then
        echo "Error: cannot create contacts directory: $directory" >&2
        return 1
    fi
    if ! temporary=$(mktemp "$directory/.contacts.XXXXXX" 2>/dev/null); then
        echo "Error: cannot create a temporary file in: $directory" >&2
        return 1
    fi

    if ! { for (( i = 0; i < ${#contact_names[@]}; i++ )); do
                printf '%s\t%s\n' "${contact_names[i]}" "${contact_phones[i]}"
            done > "$temporary"; } 2>/dev/null; then
        rm -f -- "$temporary"
        echo "Error: cannot write contacts file: $CONTACTS_FILE" >&2
        return 1
    fi

    if ! mv -f -- "$temporary" "$CONTACTS_FILE" 2>/dev/null; then
        rm -f -- "$temporary"
        echo "Error: cannot update contacts file: $CONTACTS_FILE" >&2
        return 1
    fi
    return 0
}

read_contact_name() {
    local prompt=$1
    local __var=$2
    local raw

    while true; do
        if ! read_input "$prompt" raw; then
            return 1
        fi
        raw=$(trim_string "$raw")
        if [[ -z $raw ]]; then
            echo "Invalid name: name cannot be empty. Please try again." >&2
            continue
        fi
        if [[ $raw == *$'\t'* ]]; then
            echo "Invalid name: tab characters are not allowed." >&2
            continue
        fi
        printf -v "$__var" '%s' "$raw"
        return 0
    done
}

read_contact_phone() {
    local prompt=$1
    local __var=$2
    local raw

    while true; do
        if ! read_input "$prompt" raw; then
            return 1
        fi
        raw=$(trim_string "$raw")
        if [[ $raw =~ ^\+?[0-9]{7,15}$ ]]; then
            printf -v "$__var" '%s' "$raw"
            return 0
        fi
        echo "Invalid phone number: use 7 to 15 digits, optionally starting with '+'. Please try again." >&2
    done
}

find_contact_by_phone() {
    local phone=$1
    local i

    for (( i = 0; i < ${#contact_phones[@]}; i++ )); do
        if [[ ${contact_phones[i]} == "$phone" ]]; then
            printf '%s\n' "$i"
            return 0
        fi
    done
    return 1
}

phone_exists() {
    find_contact_by_phone "$1" >/dev/null
}

list_contacts() {
    if (( ${#contact_names[@]} == 0 )); then
        echo "No contacts saved."
        return
    fi
    echo "================ CONTACTS ================"
    printf '%-4s %-25s %s\n' "No." "Name" "Phone"
    for (( i = 0; i < ${#contact_names[@]}; i++ )); do
        printf '%-4d %-25s %s\n' "$(( i + 1 ))" "${contact_names[i]}" "${contact_phones[i]}"
    done
}

print_menu() {
    cat <<'EOF'
===== Q22: Persistent Phone Book =====
1) List   2) Add   3) Search   4) Update   5) Delete   6) Exit
EOF
}

initialize_contacts_file
load_contacts

echo "Q22: Persistent Phone Book"
echo "Contacts file: $CONTACTS_FILE"
echo "Contacts loaded: ${#contact_names[@]}"

while true; do
    echo
    print_menu
    if ! read_input "Enter your choice (1-6): " raw_choice; then
        exit 1
    fi
    choice=$(trim_string "$raw_choice")

    case $choice in
        1)
            list_contacts
            ;;
        2)
            if ! read_contact_name "Enter contact name: " name; then
                exit 1
            fi
            if ! read_contact_phone "Enter phone number (7-15 digits, optional +): " phone; then
                exit 1
            fi
            if phone_exists "$phone"; then
                echo "Error: a contact with phone number '$phone' already exists; duplicate phone numbers are not allowed." >&2
                continue
            fi
            contact_names+=("$name")
            contact_phones+=("$phone")
            if save_contacts; then
                echo "Added contact '$name' with phone '$phone'."
            else
                echo "Error: the new contact could not be saved; reloading the saved contacts." >&2
                load_contacts
            fi
            ;;
        3)
            while true; do
                if ! read_input "Enter a name or phone text to search for: " raw_query; then
                    exit 1
                fi
                query=$(trim_string "$raw_query")
                if [[ -n $query ]]; then
                    break
                fi
                echo "Invalid search: query cannot be empty. Please try again." >&2
            done
            query_lower=${query,,}
            matches=0
            for (( i = 0; i < ${#contact_names[@]}; i++ )); do
                name_lower=${contact_names[i],,}
                phone_lower=${contact_phones[i],,}
                if [[ $name_lower == *"$query_lower"* || $phone_lower == *"$query_lower"* ]]; then
                    printf 'Name: %s | Phone: %s\n' "${contact_names[i]}" "${contact_phones[i]}"
                    matches=$(( matches + 1 ))
                fi
            done
            if (( matches == 0 )); then
                echo "No contacts found matching '$query'."
            else
                echo "Matches found: $matches"
            fi
            ;;
        4)
            if ! read_input "Enter the phone number of the contact to update: " raw_phone; then
                exit 1
            fi
            old_phone=$(trim_string "$raw_phone")
            if ! index=$(find_contact_by_phone "$old_phone"); then
                echo "Error: no contact found with phone number '$old_phone'." >&2
                continue
            fi
            echo "Updating contact: ${contact_names[index]} | ${contact_phones[index]}"
            if ! read_contact_name "Enter the new name: " new_name; then
                exit 1
            fi
            if ! read_contact_phone "Enter the new phone number (7-15 digits, optional +): " new_phone; then
                exit 1
            fi
            if [[ $new_phone != "$old_phone" ]] && phone_exists "$new_phone"; then
                echo "Error: phone number '$new_phone' already belongs to another contact." >&2
                continue
            fi
            contact_names[index]=$new_name
            contact_phones[index]=$new_phone
            if save_contacts; then
                echo "Updated contact to '$new_name' with phone '$new_phone'."
            else
                echo "Error: the update could not be saved; reloading the saved contacts." >&2
                load_contacts
            fi
            ;;
        5)
            if ! read_input "Enter the phone number of the contact to delete: " raw_phone; then
                exit 1
            fi
            phone=$(trim_string "$raw_phone")
            if ! index=$(find_contact_by_phone "$phone"); then
                echo "Error: no contact found with phone number '$phone'." >&2
                continue
            fi
            deleted_name=${contact_names[index]}
            contact_names=("${contact_names[@]:0:index}" "${contact_names[@]:index + 1}")
            contact_phones=("${contact_phones[@]:0:index}" "${contact_phones[@]:index + 1}")
            if save_contacts; then
                echo "Deleted contact '$deleted_name' with phone '$phone'."
            else
                echo "Error: the deletion could not be saved; reloading the saved contacts." >&2
                load_contacts
            fi
            ;;
        6)
            echo "Exiting phone book. Goodbye."
            break
            ;;
        *)
            echo "Invalid menu choice: '$choice'. Please enter a number from 1 to 6." >&2
            ;;
    esac
done
