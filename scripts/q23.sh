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

declare -a questions=(
    "Which command prints the current working directory?"
    "Which symbol starts a comment in Bash?"
    "Which command is used to change file permissions?"
    "What is the main purpose of the grep command?"
    "Which loop repeats a block of commands as long as a condition is true?"
)

declare -a option_a=(
    "cd"
    "//"
    "chmod"
    "Sort lines of text"
    "for"
)
declare -a option_b=(
    "pwd"
    "<!-- -->"
    "chown"
    "Search text using patterns"
    "until"
)
declare -a option_c=(
    "ls"
    "#"
    "chgrp"
    "Count files in a directory"
    "while"
)
declare -a option_d=(
    "whoami"
    "--"
    "touch"
    "Rename files"
    "case"
)
declare -a answer_key=("B" "C" "A" "B" "C")

echo "Q23: Five-Question Multiple-Choice Quiz"
echo "There are 5 questions. Enter A, B, C, or D for each answer."

while true; do
    score=0

    for (( q = 0; q < ${#questions[@]}; q++ )); do
        echo "Question $(( q + 1 )) of ${#questions[@]}: ${questions[q]}"
        printf '  A. %s   B. %s   C. %s   D. %s\n' "${option_a[q]}" "${option_b[q]}" "${option_c[q]}" "${option_d[q]}"

        while true; do
            if ! read_input "Your answer (A/B/C/D): " raw_answer; then
                exit 1
            fi
            answer=$(trim_string "$raw_answer")
            answer=${answer^^}
            if [[ $answer =~ ^[ABCD]$ ]]; then
                break
            fi
            echo "Invalid answer: '$raw_answer'. Please enter A, B, C, or D." >&2
        done

        if [[ $answer == "${answer_key[q]}" ]]; then
            echo "Correct!"
            score=$(( score + 1 ))
        else
            echo "Incorrect. The correct answer is ${answer_key[q]}."
        fi
    done

    echo "Quiz complete. Final score: $score out of ${#questions[@]}"
    if (( score == ${#questions[@]} )); then
        echo "Excellent work!"
    elif (( score >= 3 )); then
        echo "Good job!"
    else
        echo "Keep practicing!"
    fi

    while true; do
        if ! read_input "Do you want to try again? (y/n): " raw_retry; then
            exit 1
        fi
        retry=$(trim_string "$raw_retry")
        retry=${retry,,}
        case $retry in
            y|yes)
                echo "Starting a new attempt..."
                break
                ;;
            n|no)
                echo "Thank you for playing. Goodbye."
                exit 0
                ;;
            *)
                echo "Invalid choice: '$raw_retry'. Please enter y or n." >&2
                ;;
        esac
    done
done
