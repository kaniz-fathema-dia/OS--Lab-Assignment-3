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

read_year() {
    local prompt=$1
    local __var=$2
    local raw year

    while true; do
        if ! read_input "$prompt" raw; then
            return 1
        fi
        if [[ ! $raw =~ ^[0-9]+$ ]]; then
            echo "Invalid input: '$raw' is not a valid year (positive integer expected)." >&2
            continue
        fi
        year=$(normalize_int "$raw")
        if (( year < 1 )); then
            echo "Invalid input: a year must be at least 1." >&2
            continue
        fi
        printf -v "$__var" '%s' "$year"
        return 0
    done
}

is_leap_year() {
    local year=$1
    (( year % 400 == 0 || (year % 4 == 0 && year % 100 != 0) ))
}

echo "Q5: Leap Years in an Inclusive Range"

if ! read_year "Enter the starting year: " start; then
    exit 1
fi
if ! read_year "Enter the ending year: " end; then
    exit 1
fi

if (( start > end )); then
    echo "Error: the starting year ($start) must not be greater than the ending year ($end)." >&2
    exit 1
fi

echo "Range: $start to $end (inclusive)"

declare -a leap_years=()
for (( year = start; year <= end; year++ )); do
    if is_leap_year "$year"; then
        leap_years+=("$year")
    fi
done

if (( ${#leap_years[@]} == 0 )); then
    echo "No leap years found in this range."
else
    echo "Leap years: ${leap_years[*]}"
fi
