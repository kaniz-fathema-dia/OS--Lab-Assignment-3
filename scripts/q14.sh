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

echo "Q14: Word Frequency Using an Associative Array"

declare -a words=()

if (( $# > 0 )); then
    words=("$@")
else
    if ! read_input "Enter words separated by spaces: " line; then
        exit 1
    fi
    if [[ -z ${line//[[:space:]]/} ]]; then
        echo "Error: no words were entered." >&2
        exit 1
    fi
    read -r -a words <<< "$line"
fi

if (( ${#words[@]} == 0 )); then
    echo "Error: no words were entered." >&2
    exit 1
fi

declare -A counts=()
declare -a order=()

for word in "${words[@]}"; do
    if [[ -z ${counts["$word"]:-} ]]; then
        counts["$word"]=1
        order+=("$word")
    else
        counts["$word"]=$(( counts["$word"] + 1 ))
    fi
done

echo "Input words: ${words[*]}"
echo "Word frequencies (first-seen order):"
for word in "${order[@]}"; do
    echo "$word: ${counts["$word"]}"
done
