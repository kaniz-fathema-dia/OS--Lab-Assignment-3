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

echo "Q3: Repeated Digit-Sum Reduction"

while true; do
    if ! read_input "Enter a positive integer: " raw; then
        exit 1
    fi
    if [[ ! $raw =~ ^-?[0-9]+$ ]]; then
        echo "Invalid input: '$raw' is not an integer. Please try again." >&2
        continue
    fi
    number=$(normalize_int "$raw")
    if (( number <= 0 )); then
        echo "Invalid input: please enter a positive integer greater than 0." >&2
        continue
    fi
    break
done

echo "Starting number: $number"

while (( ${#number} > 1 )); do
    sum=0
    expression=""
    for (( i = 0; i < ${#number}; i++ )); do
        digit=${number:i:1}
        sum=$(( sum + digit ))
        if [[ -z $expression ]]; then
            expression=$digit
        else
            expression+=" + $digit"
        fi
    done
    echo "$expression = $sum"
    number=$sum
done

if (( ${#number} == 1 )); then
    echo "Final answer: $number"
fi
