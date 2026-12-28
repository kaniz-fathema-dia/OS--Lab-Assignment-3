#!/usr/bin/env bash
normalize_int() {
    local value=$1
    local sign=""

    if [[ $value == -* ]]; then
        sign="-"
        value=${value#-}
    fi
    while [[ ${#value} -gt 1 && $value == 0* ]]; do
        value=${value#0}
    done
    if [[ -z $value ]]; then
        value=0
    fi

    if [[ $sign == "-" && $value != "0" ]]; then
        printf '%s\n' "-$value"
    else
        printf '%s\n' "$value"
    fi
}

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

read_integer() {
    local prompt=$1
    local __var=$2
    local raw

    while true; do
        if ! read_input "$prompt" raw; then
            return 1
        fi
        raw=$(trim_string "$raw")
        if [[ $raw =~ ^-?[0-9]+$ ]]; then
            printf -v "$__var" '%s' "$(normalize_int "$raw")"
            return 0
        fi
        echo "Invalid input: '$raw' is not an integer. Please try again." >&2
    done
}

print_menu() {
    cat <<'EOF'
===== Q19: Whole-Number Calculator =====
1) Addition   2) Subtraction   3) Multiplication   4) Division
5) Show calculation history   6) Exit
EOF
}

echo "Q19: Menu-Driven Whole-Number Calculator"
echo "Note: Division uses Bash integer division; non-exact results are"
echo "truncated toward zero (e.g., 7 / 2 = 3, -7 / 2 = -3)."

declare -a history=()

while true; do
    echo
    print_menu
    if ! read_input "Enter your choice (1-6): " raw_choice; then
        exit 1
    fi
    choice=$(trim_string "$raw_choice")

    case $choice in
        1|2|3|4)
            if ! read_integer "Enter the first integer: " first; then
                exit 1
            fi
            if ! read_integer "Enter the second integer: " second; then
                exit 1
            fi

            case $choice in
                1)
                    operator="+"
                    result=$(( first + second ))
                    ;;
                2)
                    operator="-"
                    result=$(( first - second ))
                    ;;
                3)
                    operator="*"
                    result=$(( first * second ))
                    ;;
                4)
                    if (( second == 0 )); then
                        echo "Error: division by zero is not allowed. Returning to the menu." >&2
                        continue
                    fi
                    operator="/"
                    result=$(( first / second ))
                    ;;
            esac

            entry="$first $operator $second = $result"
            history+=("$entry")
            echo "Result: $entry"
            if [[ $operator == "/" ]] && (( first % second != 0 )); then
                echo "Note: integer division truncated the non-exact quotient toward zero."
            fi
            ;;
        5)
            if (( ${#history[@]} == 0 )); then
                echo "No calculations yet."
            else
                echo "Calculation history:"
                for (( i = 0; i < ${#history[@]}; i++ )); do
                    echo "$(( i + 1 )). ${history[i]}"
                done
            fi
            ;;
        6)
            echo "Exiting calculator. Goodbye."
            break
            ;;
        *)
            echo "Invalid menu choice: '$choice'. Please enter a number from 1 to 6." >&2
            ;;
    esac
done
