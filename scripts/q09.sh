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

echo "Q9: Character Categories in a Line"

if ! read_input "Enter a full line of text: " line; then
    exit 1
fi

if [[ -z $line ]]; then
    echo "Error: the input line is empty. Please enter at least one character." >&2
    exit 1
fi

vowels=0
consonants=0
digits=0
spaces=0
others=0

for (( i = 0; i < ${#line}; i++ )); do
    character=${line:i:1}
    lower=${character,,}

    case $lower in
        a|e|i|o|u)
            vowels=$(( vowels + 1 ))
            ;;
        b|c|d|f|g|h|j|k|l|m|n|p|q|r|s|t|v|w|x|y|z)
            consonants=$(( consonants + 1 ))
            ;;
        0|1|2|3|4|5|6|7|8|9)
            digits=$(( digits + 1 ))
            ;;
        " ")
            spaces=$(( spaces + 1 ))
            ;;
        *)
            others=$(( others + 1 ))
            ;;
    esac
done

echo "Input line : $line"
echo "Vowels     : $vowels"
echo "Consonants : $consonants"
echo "Digits     : $digits"
echo "Spaces     : $spaces"
echo "Other      : $others"
