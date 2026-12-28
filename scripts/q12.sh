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

caesar_transform() {
    local text=$1
    local shift=$2
    local alphabet="abcdefghijklmnopqrstuvwxyz"
    local result=""
    local i character position

    for (( i = 0; i < ${#text}; i++ )); do
        character=${text:i:1}
        if [[ $character =~ [a-z] ]]; then
            position=0
            while [[ ${alphabet:position:1} != "$character" ]]; do
                position=$(( position + 1 ))
            done
            position=$(( (position + shift) % 26 ))
            if (( position < 0 )); then
                position=$(( position + 26 ))
            fi
            result+=${alphabet:position:1}
        else
            result+=$character
        fi
    done
    printf '%s\n' "$result"
}

echo "Q12: Caesar Cipher Encryption and Decryption"

if ! read_input "Enter a lowercase message: " message; then
    exit 1
fi

if [[ -z $message ]]; then
    echo "Error: the message cannot be empty." >&2
    exit 1
fi

if [[ $message =~ [A-Z] ]]; then
    echo "Error: uppercase letters are not allowed; enter a lowercase message." >&2
    exit 1
fi

while true; do
    if ! read_input "Enter the integer shift key: " raw_key; then
        exit 1
    fi
    raw_key=$(trim_string "$raw_key")
    if [[ ! $raw_key =~ ^-?[0-9]+$ ]]; then
        echo "Invalid key: '$raw_key' is not an integer. Please try again." >&2
        continue
    fi
    key_number=$(normalize_int "$raw_key")
    key=$(( key_number % 26 ))
    if (( key < 0 )); then
        key=$(( key + 26 ))
    fi
    break
done

encrypted=$(caesar_transform "$message" "$key")
decrypted=$(caesar_transform "$encrypted" "$(( -key ))")

echo "Original message : $message"
echo "Key              : $key_number (mod 26 = $key)"
echo "Encrypted        : $encrypted"
echo "Decrypted        : $decrypted"
