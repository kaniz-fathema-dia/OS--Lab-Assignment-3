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

echo "Q13: Remove Duplicates Preserving First-Occurrence Order"

declare -a numbers=()

if (( $# > 0 )); then
    for arg in "$@"; do
        if [[ ! $arg =~ ^-?[0-9]+$ ]]; then
            echo "Error: '$arg' is not an integer." >&2
            exit 1
        fi
        numbers+=("$(normalize_int "$arg")")
    done
else
    if ! read_input "Enter numbers separated by spaces: " line; then
        exit 1
    fi
    if [[ -z ${line//[[:space:]]/} ]]; then
        echo "Error: no numbers were entered." >&2
        exit 1
    fi
    read -r -a tokens <<< "$line"
    for token in "${tokens[@]}"; do
        if [[ ! $token =~ ^-?[0-9]+$ ]]; then
            echo "Error: '$token' is not an integer." >&2
            exit 1
        fi
        numbers+=("$(normalize_int "$token")")
    done
fi

declare -A seen=()
declare -a unique=()
for number in "${numbers[@]}"; do
    if [[ -z ${seen["$number"]:-} ]]; then
        seen["$number"]=1
        unique+=("$number")
    fi
done

echo "Original numbers : ${numbers[*]}"
echo "Unique numbers   : ${unique[*]}"
