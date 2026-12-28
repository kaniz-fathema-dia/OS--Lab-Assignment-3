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

if (( $# < 2 )); then
    echo "Usage: bash scripts/q17.sh K number1 number2 ..." >&2
    echo "Error: provide a non-negative rotation count K and at least one number." >&2
    exit 1
fi

if [[ ! $1 =~ ^-?[0-9]+$ ]]; then
    echo "Error: K ('$1') must be a non-negative integer." >&2
    exit 1
fi
k=$(normalize_int "$1")
if (( k < 0 )); then
    echo "Error: K must be a non-negative integer." >&2
    exit 1
fi

declare -a numbers=()
for arg in "${@:2}"; do
    if [[ ! $arg =~ ^-?[0-9]+$ ]]; then
        echo "Error: '$arg' is not an integer." >&2
        exit 1
    fi
    numbers+=("$(normalize_int "$arg")")
done

count=${#numbers[@]}
shift_count=$(( k % count ))

declare -a rotated=()
for (( i = 0; i < count; i++ )); do
    rotated+=("${numbers[(i + shift_count) % count]}")
done

echo "Q17: Rotate Array Left by K Positions"
echo "Original array : ${numbers[*]}"
echo "K              : $k (effective left shift after modulo $count: $shift_count)"
echo "Rotated array  : ${rotated[*]}"
