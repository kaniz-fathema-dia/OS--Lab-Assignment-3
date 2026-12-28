#!/usr/bin/env bash
normalize_unsigned() {
    local value=$1

    while [[ ${#value} -gt 1 && $value == 0* ]]; do
        value=${value#0}
    done
    printf '%s\n' "$value"
}

if (( $# != 1 )); then
    echo "Usage: bash scripts/q04.sh <positive_decimal_integer>" >&2
    exit 1
fi

if [[ ! $1 =~ ^[0-9]+$ ]]; then
    echo "Error: '$1' is not a valid decimal integer." >&2
    exit 1
fi

digits=$(normalize_unsigned "$1")
number=$(( 10#$digits ))

if (( number <= 0 )); then
    echo "Error: please provide a positive integer greater than 0." >&2
    exit 1
fi

binary=""
while (( number > 0 )); do
    binary="$(( number % 2 ))${binary}"
    number=$(( number / 2 ))
done

echo "Q4: Decimal to Binary (using Bash arithmetic only, no bc)"
echo "Decimal: $digits"
echo "Binary: $binary"
