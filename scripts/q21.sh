#!/usr/bin/env bash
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

declare -a book_ids=("B101" "B102" "B103" "B104")
declare -a book_titles=(
    "Operating System Concepts"
    "Bash Scripting Guide"
    "Computer Networks"
    "Data Structures and Algorithms"
)
declare -a book_status=("available" "available" "available" "available")

find_book() {
    local id=$1
    local i

    for (( i = 0; i < ${#book_ids[@]}; i++ )); do
        if [[ ${book_ids[i]} == "$id" ]]; then
            printf '%s\n' "$i"
            return 0
        fi
    done
    return 1
}

list_books() {
    echo "================ LIBRARY CATALOGUE ================"
    printf '%-6s %-35s %s\n' "ID" "TITLE" "STATUS"
    for (( i = 0; i < ${#book_ids[@]}; i++ )); do
        printf '%-6s %-35s %s\n' "${book_ids[i]}" "${book_titles[i]}" "${book_status[i]}"
    done
}

print_menu() {
    cat <<'EOF'
===== Q21: Library Management =====
1) List books   2) Issue book   3) Return book   4) Exit
EOF
}

echo "Q21: Menu-Driven Library Management"
echo "Sample catalogue loaded: B101, B102, B103, B104 (all available)."

while true; do
    echo
    print_menu
    if ! read_input "Enter your choice (1-4): " raw_choice; then
        exit 1
    fi
    choice=$(trim_string "$raw_choice")

    case $choice in
        1)
            list_books
            ;;
        2)
            if ! read_input "Enter the book ID to issue: " raw_id; then
                exit 1
            fi
            id=$(trim_string "$raw_id")
            id=${id^^}
            if [[ -z $id ]]; then
                echo "Error: book ID cannot be empty." >&2
                continue
            fi
            if ! index=$(find_book "$id"); then
                echo "Error: unknown book ID '$id'. Use option 1 to view valid IDs." >&2
                continue
            fi
            if [[ ${book_status[index]} == "issued" ]]; then
                echo "Error: book '$id' (${book_titles[index]}) is already issued and cannot be issued again." >&2
                continue
            fi
            book_status[index]="issued"
            echo "Issued book '$id' (${book_titles[index]}) successfully."
            ;;
        3)
            if ! read_input "Enter the book ID to return: " raw_id; then
                exit 1
            fi
            id=$(trim_string "$raw_id")
            id=${id^^}
            if [[ -z $id ]]; then
                echo "Error: book ID cannot be empty." >&2
                continue
            fi
            if ! index=$(find_book "$id"); then
                echo "Error: unknown book ID '$id'. Use option 1 to view valid IDs." >&2
                continue
            fi
            if [[ ${book_status[index]} == "available" ]]; then
                echo "Error: book '$id' (${book_titles[index]}) is not currently issued, so it cannot be returned." >&2
                continue
            fi
            book_status[index]="available"
            echo "Returned book '$id' (${book_titles[index]}) successfully."
            ;;
        4)
            echo "Exiting library system. Goodbye."
            break
            ;;
        *)
            echo "Invalid menu choice: '$choice'. Please enter a number from 1 to 4." >&2
            ;;
    esac
done
