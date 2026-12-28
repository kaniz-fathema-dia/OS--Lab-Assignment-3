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

read_nonnegative_integer() {
    local prompt=$1
    local __var=$2
    local raw number

    while true; do
        if ! read_input "$prompt" raw; then
            return 1
        fi
        if [[ ! $raw =~ ^-?[0-9]+$ ]]; then
            echo "Invalid input: '$raw' is not an integer. Please try again." >&2
            continue
        fi
        number=$(normalize_int "$raw")
        if (( number < 0 )); then
            echo "Invalid input: Armstrong numbers are non-negative; enter a value >= 0." >&2
            continue
        fi
        printf -v "$__var" '%s' "$number"
        return 0
    done
}

is_armstrong() {
    local number=$1
    local temp=$number
    local digits=0
    local digit power sum=0 place

    if (( number == 0 )); then
        return 0
    fi

    while (( temp > 0 )); do
        digits=$(( digits + 1 ))
        temp=$(( temp / 10 ))
    done

    temp=$number
    while (( temp > 0 )); do
        digit=$(( temp % 10 ))
        power=1
        for (( place = 0; place < digits; place++ )); do
            power=$(( power * digit ))
        done
        sum=$(( sum + power ))
        temp=$(( temp / 10 ))
    done

    (( sum == number ))
}

echo "Q2: Armstrong Numbers in a Range"

if ! read_nonnegative_integer "Enter the starting integer (>= 0): " start; then
    exit 1
fi
if ! read_nonnegative_integer "Enter the ending integer (>= 0): " end; then
    exit 1
fi

if (( start > end )); then
    echo "Error: the starting value ($start) must not be greater than the ending value ($end)." >&2
    exit 1
fi

echo "Range: $start to $end (inclusive)"

declare -a armstrongs=()
for (( number = start; number <= end; number++ )); do
    if is_armstrong "$number"; then
        armstrongs+=("$number")
    fi
done

if (( ${#armstrongs[@]} == 0 )); then
    echo "Armstrong numbers: none"
else
    echo "Armstrong numbers: ${armstrongs[*]}"
fi
