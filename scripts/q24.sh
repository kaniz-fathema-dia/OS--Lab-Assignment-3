#!/usr/bin/env bash
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
PROJECT_DIR=$(cd -- "$SCRIPT_DIR/.." && pwd)
DEFAULT_BEST_FILE="$PROJECT_DIR/data/best_attempts.txt"
BEST_FILE="${BEST_FILE:-$DEFAULT_BEST_FILE}"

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

initialize_best_file() {
    local directory

    if [[ -d $BEST_FILE ]]; then
        echo "Warning: best-attempts path is a directory; records cannot be saved: $BEST_FILE" >&2
        return 1
    fi
    if [[ ! -e $BEST_FILE ]]; then
        directory=$(dirname -- "$BEST_FILE")
        if ! mkdir -p -- "$directory" 2>/dev/null || ! : > "$BEST_FILE" 2>/dev/null; then
            echo "Warning: cannot initialize best-attempts file: $BEST_FILE" >&2
            return 1
        fi
    fi
    return 0
}

best_record=""
load_best_record() {
    local line number

    best_record=""

    if [[ -d $BEST_FILE || ! -r $BEST_FILE ]]; then
        echo "No existing best record could be loaded from: $BEST_FILE"
        return 0
    fi

    line=""
    if ! IFS= read -r line < "$BEST_FILE" 2>/dev/null; then
        line=""
    fi
    line=$(trim_string "$line")

    if [[ -z $line ]]; then
        echo "No existing best record found (record file is empty)."
        return 0
    fi

    if [[ $line =~ ^[0-9]+$ ]]; then
        number=$(normalize_int "$line")
        if (( number >= 1 )); then
            best_record=$number
            echo "Current best record: $best_record attempt(s)."
            return 0
        fi
    fi

    echo "Warning: best-attempts file is malformed ('$line'); treating it as no record." >&2
    return 0
}

save_best_record() {
    local value=$1
    local directory temporary

    if [[ -d $BEST_FILE ]]; then
        echo "Warning: cannot save best record because the path is a directory: $BEST_FILE" >&2
        return 1
    fi

    directory=$(dirname -- "$BEST_FILE")
    if ! mkdir -p -- "$directory" 2>/dev/null; then
        echo "Warning: cannot create directory for best record: $directory" >&2
        return 1
    fi
    if [[ -e $BEST_FILE && ! -w $BEST_FILE ]]; then
        echo "Warning: best-attempts file is not writable: $BEST_FILE" >&2
        return 1
    fi
    if ! temporary=$(mktemp "$directory/.best.XXXXXX" 2>/dev/null); then
        echo "Warning: cannot create temporary file for best record in: $directory" >&2
        return 1
    fi
    if ! printf '%s\n' "$value" > "$temporary" 2>/dev/null; then
        rm -f -- "$temporary"
        echo "Warning: cannot write best record file: $BEST_FILE" >&2
        return 1
    fi
    if ! mv -f -- "$temporary" "$BEST_FILE" 2>/dev/null; then
        rm -f -- "$temporary"
        echo "Warning: cannot update best record file: $BEST_FILE" >&2
        return 1
    fi
    return 0
}

echo "Q24: Number Guessing Game (1-100)"
echo "Records file: $BEST_FILE"

initialize_best_file
load_best_record

if [[ -n ${GUESS_NUMBER+x} ]]; then
    if [[ ! $GUESS_NUMBER =~ ^[0-9]+$ ]]; then
        echo "Error: GUESS_NUMBER must be an integer from 1 to 100." >&2
        exit 1
    fi
    secret=$(normalize_int "$GUESS_NUMBER")
    if (( secret < 1 || secret > 100 )); then
        echo "Error: GUESS_NUMBER must be between 1 and 100." >&2
        exit 1
    fi
    echo "Test mode: secret number supplied by GUESS_NUMBER."
else
    secret=$(( RANDOM % 100 + 1 ))
fi

echo "You have 7 attempts to guess the secret number."

attempts=0
won=0
max_attempts=7

while (( attempts < max_attempts )); do
    if ! read_input "Attempt $(( attempts + 1 ))/$max_attempts - Enter your guess (1-100): " raw_guess; then
        exit 1
    fi
    raw_guess=$(trim_string "$raw_guess")

    if [[ ! $raw_guess =~ ^-?[0-9]+$ ]]; then
        echo "Invalid guess: '$raw_guess' is not a whole number. This does not count as an attempt." >&2
        continue
    fi
    guess=$(normalize_int "$raw_guess")
    if (( guess < 1 || guess > 100 )); then
        echo "Invalid guess: $guess is outside 1-100. This does not count as an attempt." >&2
        continue
    fi

    attempts=$(( attempts + 1 ))

    if (( guess == secret )); then
        won=1
        break
    elif (( guess < secret )); then
        echo "Too low: the secret number is higher than $guess."
    else
        echo "Too high: the secret number is lower than $guess."
    fi
done

if (( won == 1 )); then
    echo "Correct! The secret number was $secret. You won in $attempts attempt(s)."
    if [[ -n $best_record ]]; then
        if (( attempts < best_record )); then
            if save_best_record "$attempts"; then
                echo "New best record: $attempts attempt(s) (previous record was $best_record)."
                best_record=$attempts
            fi
        else
            echo "Best record remains $best_record attempt(s); your result of $attempts did not beat it."
        fi
    else
        if save_best_record "$attempts"; then
            echo "New best record: $attempts attempt(s)."
            best_record=$attempts
        fi
    fi
else
    echo "Out of attempts! The secret number was $secret."
    if [[ -n $best_record ]]; then
        echo "Best record remains $best_record attempt(s)."
    else
        echo "No best record has been set yet."
    fi
fi
