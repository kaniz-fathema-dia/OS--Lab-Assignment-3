#!/usr/bin/env bash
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

read_word() {
    local prompt=$1
    local __var=$2
    local raw

    while true; do
        if ! read_input "$prompt" raw; then
            return 1
        fi
        raw=$(trim_string "$raw")
        if [[ -z $raw ]]; then
            echo "Invalid input: the word cannot be empty. Please try again." >&2
            continue
        fi
        if [[ ! $raw =~ ^[^[:space:]]+$ ]]; then
            echo "Invalid input: '$raw' contains whitespace; enter a single word." >&2
            continue
        fi
        printf -v "$__var" '%s' "$raw"
        return 0
    done
}

echo "Q11: Anagram Check (frequency counting, no sort)"

if ! read_word "Enter the first word: " word1; then
    exit 1
fi
if ! read_word "Enter the second word: " word2; then
    exit 1
fi

declare -A frequency=()

for (( i = 0; i < ${#word1}; i++ )); do
    character=${word1:i:1}
    frequency["$character"]=$(( ${frequency["$character"]:-0} + 1 ))
done

for (( i = 0; i < ${#word2}; i++ )); do
    character=${word2:i:1}
    frequency["$character"]=$(( ${frequency["$character"]:-0} - 1 ))
done

is_anagram=true
for character in "${!frequency[@]}"; do
    if (( frequency["$character"] != 0 )); then
        is_anagram=false
        break
    fi
done

echo "Word 1: $word1"
echo "Word 2: $word2"
if [[ $is_anagram == true ]]; then
    echo "Result: The words are anagrams (exact, case-sensitive match)."
else
    echo "Result: The words are not anagrams (exact, case-sensitive match)."
fi
