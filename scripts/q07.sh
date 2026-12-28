#!/usr/bin/env bash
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

trim_string() {
    local value=$1
    value="${value#"${value%%[![:space:]]*}"}"
    value="${value%"${value##*[![:space:]]}"}"
    printf '%s\n' "$value"
}

echo "Q7: Centered Number Pyramid"

while true; do
    if ! read_input "Enter N (1-9): " raw; then
        exit 1
    fi
    raw=$(trim_string "$raw")
    if [[ ! $raw =~ ^[0-9]+$ ]]; then
        echo "Invalid input: '$raw' is not an integer from 1 to 9. Please try again." >&2
        continue
    fi
    while [[ ${#raw} -gt 1 && $raw == 0* ]]; do
        raw=${raw#0}
    done
    if (( raw < 1 || raw > 9 )); then
        echo "Invalid input: N must be between 1 and 9. Please try again." >&2
        continue
    fi
    n=$raw
    break
done

width=$(( 2 * n - 1 ))
echo "Pyramid for N = $n:"

for (( row = 1; row <= n; row++ )); do
    digits=""
    for (( digit = 1; digit <= row; digit++ )); do
        digits+="$digit"
    done
    for (( digit = row - 1; digit >= 1; digit-- )); do
        digits+="$digit"
    done
    padding=$(( (width - ${#digits}) / 2 ))
    printf '%*s%s\n' "$padding" "" "$digits"
done
