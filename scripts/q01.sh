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

is_prime() {
    local number=$1
    local divisor

    if (( number < 2 )); then
        return 1
    fi
    if (( number == 2 )); then
        return 0
    fi
    if (( number % 2 == 0 )); then
        return 1
    fi
    for (( divisor = 3; divisor * divisor <= number; divisor += 2 )); do
        if (( number % divisor == 0 )); then
            return 1
        fi
    done
    return 0
}

if (( $# != 2 )); then
    echo "Usage: bash scripts/q01.sh <start_integer> <end_integer>" >&2
    exit 1
fi

if [[ ! $1 =~ ^-?[0-9]+$ || ! $2 =~ ^-?[0-9]+$ ]]; then
    echo "Error: both arguments must be integers." >&2
    exit 1
fi

start=$(normalize_int "$1")
end=$(normalize_int "$2")

if (( start > end )); then
    echo "Error: start ($start) must be smaller than or equal to end ($end)." >&2
    exit 1
fi

echo "Q1: Sum of Primes in an Inclusive Range"
echo "Range: $start to $end (inclusive)"

declare -a primes=()
sum=0

for (( number = start; number <= end; number++ )); do
    if is_prime "$number"; then
        primes+=("$number")
        sum=$(( sum + number ))
    fi
done

if (( ${#primes[@]} == 0 )); then
    echo "Primes: none"
else
    echo "Primes: ${primes[*]}"
fi
echo "Sum of primes: $sum"
