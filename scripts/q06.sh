#!/usr/bin/env bash
normalize_unsigned() {
    local value=$1

    while [[ ${#value} -gt 1 && $value == 0* ]]; do
        value=${value#0}
    done
    printf '%s\n' "$value"
}

gcd() {
    local a=$1
    local b=$2
    local remainder

    while (( b != 0 )); do
        remainder=$(( a % b ))
        a=$b
        b=$remainder
    done
    printf '%s\n' "$a"
}

if (( $# < 2 )); then
    echo "Usage: bash scripts/q06.sh <number1> <number2> [number3 ...]" >&2
    echo "Error: at least two positive integer arguments are required." >&2
    exit 1
fi

declare -a numbers=()
for arg in "$@"; do
    if [[ ! $arg =~ ^[0-9]+$ ]]; then
        echo "Error: '$arg' is not a valid positive integer." >&2
        exit 1
    fi
    value=$(normalize_unsigned "$arg")
    if (( value == 0 )); then
        echo "Error: every number must be greater than 0 (division by zero is not allowed)." >&2
        exit 1
    fi
    numbers+=("$value")
done

echo "Q6: GCD and LCM of Two or More Numbers"
echo "Numbers: ${numbers[*]}"

overall_gcd=${numbers[0]}
overall_lcm=${numbers[0]}

for (( i = 1; i < ${#numbers[@]}; i++ )); do
    current=${numbers[i]}

    overall_gcd=$(gcd "$overall_gcd" "$current")

    step_gcd=$(gcd "$overall_lcm" "$current")
    overall_lcm=$(( (overall_lcm / step_gcd) * current ))
done

echo "GCD: $overall_gcd"
echo "LCM: $overall_lcm"
