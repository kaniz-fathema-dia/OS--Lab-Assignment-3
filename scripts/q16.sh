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

if (( $# < 1 )); then
    echo "Usage: bash scripts/q16.sh <sorted_number1> [sorted_number2 ...]" >&2
    echo "Error: provide at least one sorted integer argument, then enter the target." >&2
    exit 1
fi

declare -a values=()
for arg in "$@"; do
    if [[ ! $arg =~ ^-?[0-9]+$ ]]; then
        echo "Error: '$arg' is not an integer." >&2
        exit 1
    fi
    values+=("$(normalize_int "$arg")")
done

for (( i = 0; i < ${#values[@]} - 1; i++ )); do
    if (( values[i] > values[i + 1] )); then
        echo "Error: the array must be sorted in ascending order (index $i is greater than index $(( i + 1 )))." >&2
        exit 1
    fi
done

echo "Q16: Binary Search (Zero-Based Index)"
echo "Sorted array: ${values[*]}"

while true; do
    if ! read_input "Enter the target integer to search for: " raw_target; then
        exit 1
    fi
    raw_target=$(trim_string "$raw_target")
    if [[ $raw_target =~ ^-?[0-9]+$ ]]; then
        target=$(normalize_int "$raw_target")
        break
    fi
    echo "Invalid input: '$raw_target' is not an integer. Please try again." >&2
done

echo "Target: $target"

low=0
high=$(( ${#values[@]} - 1 ))
found_index=-1

while (( low <= high )); do
    middle=$(( (low + high) / 2 ))
    if (( values[middle] == target )); then
        found_index=$middle
        break
    elif (( values[middle] < target )); then
        low=$(( middle + 1 ))
    else
        high=$(( middle - 1 ))
    fi
done

if (( found_index >= 0 )); then
    while (( found_index > 0 && values[found_index - 1] == target )); do
        found_index=$(( found_index - 1 ))
    done
    echo "Found: $target is at index $found_index (zero-based)."
else
    echo "Not found: $target is not present in the array."
fi
