#!/usr/bin/env bash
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

echo "Q8: Palindrome Sentence Check"

if ! read_input "Enter a sentence: " sentence; then
    exit 1
fi

normalized=""
for (( i = 0; i < ${#sentence}; i++ )); do
    character=${sentence:i:1}
    if [[ $character != " " ]]; then
        normalized+="${character,,}"
    fi
done

if [[ -z $normalized ]]; then
    echo "Error: the sentence is empty after removing spaces; please enter some text." >&2
    exit 1
fi

reversed=""
for (( i = ${#normalized} - 1; i >= 0; i-- )); do
    reversed+="${normalized:i:1}"
done

echo "Original sentence : $sentence"
echo "Normalized        : $normalized"
echo "Reversed          : $reversed"

if [[ $normalized == "$reversed" ]]; then
    echo "Result: Palindrome (spaces and case ignored; punctuation is compared as-is)."
else
    echo "Result: Not a palindrome (spaces and case ignored; punctuation is compared as-is)."
fi
