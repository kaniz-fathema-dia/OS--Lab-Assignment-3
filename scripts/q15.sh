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

if (( $# < 1 )); then
    echo "Usage: bash scripts/q15.sh <integer1> [integer2 ...]" >&2
    echo "Error: at least one integer argument is required." >&2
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

echo "Q15: Bubble Sort and Swap Count"
echo "Original: ${values[*]}"

n=${#values[@]}
swaps=0

for (( pass = 0; pass < n - 1; pass++ )); do
    swapped=0
    for (( j = 0; j < n - 1 - pass; j++ )); do
        if (( values[j] > values[j + 1] )); then
            temporary=${values[j]}
            values[j]=${values[j + 1]}
            values[j + 1]=$temporary
            swaps=$(( swaps + 1 ))
            swapped=1
        fi
    done
    if (( swapped == 0 )); then
        break
    fi
done

echo "Sorted  : ${values[*]}"
echo "Swaps   : $swaps"
