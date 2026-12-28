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

echo "Q10: Reverse Letters of Each Word"

if ! read_input "Enter a sentence: " sentence; then
    exit 1
fi

if [[ -z ${sentence//[[:space:]]/} ]]; then
    echo "Error: the sentence is empty. Please enter at least one word." >&2
    exit 1
fi

result=""
length=${#sentence}
index=0

while (( index < length )); do
    character=${sentence:index:1}
    if [[ $character =~ [[:space:]] ]]; then
        result+=$character
        index=$(( index + 1 ))
    else
        word=""
        while (( index < length )); do
            character=${sentence:index:1}
            if [[ $character =~ [[:space:]] ]]; then
                break
            fi
            word+=$character
            index=$(( index + 1 ))
        done
        for (( i = ${#word} - 1; i >= 0; i-- )); do
            result+=${word:i:1}
        done
    fi
done

echo "Original : $sentence"
echo "Reversed : $result"
