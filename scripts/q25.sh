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

read_positive_integer() {
    local prompt=$1
    local __var=$2
    local raw number

    while true; do
        if ! read_input "$prompt" raw; then
            return 1
        fi
        raw=$(trim_string "$raw")
        if [[ ! $raw =~ ^-?[0-9]+$ ]]; then
            echo "Invalid input: '$raw' is not an integer. Please try again." >&2
            continue
        fi
        number=$(normalize_int "$raw")
        if (( number < 1 )); then
            echo "Invalid input: value must be a positive integer of at least 1." >&2
            continue
        fi
        printf -v "$__var" '%s' "$number"
        return 0
    done
}

echo "Q25: Multi-Day Student Attendance Report"

if ! read_positive_integer "Enter the number of students: " student_count; then
    exit 1
fi
if ! read_positive_integer "Enter the number of days: " day_count; then
    exit 1
fi

declare -a student_names=()
declare -a present_counts=()
declare -a attendance_records=()

for (( s = 0; s < student_count; s++ )); do
    echo
    echo "--- Student $(( s + 1 )) of $student_count ---"

    while true; do
        if ! read_input "Enter student name: " raw_name; then
            exit 1
        fi
        name=$(trim_string "$raw_name")
        if [[ -n $name ]]; then
            break
        fi
        echo "Invalid name: name cannot be empty. Please try again." >&2
    done

    record=""
    present=0

    for (( day = 1; day <= day_count; day++ )); do
        while true; do
            if ! read_input "Day $day attendance for $name (P=present, A=absent): " raw_mark; then
                exit 1
            fi
            mark=$(trim_string "$raw_mark")
            mark=${mark^^}
            case $mark in
                P)
                    record+="P"
                    present=$(( present + 1 ))
                    break
                    ;;
                A)
                    record+="A"
                    break
                    ;;
                *)
                    echo "Invalid attendance entry: '$raw_mark'. Please enter P for present or A for absent." >&2
                    ;;
            esac
        done
    done

    student_names+=("$name")
    present_counts+=("$present")
    attendance_records+=("$record")
done

declare -a below_threshold=()

echo
echo "================ ATTENDANCE REPORT ================"
echo "Days recorded: $day_count"
printf '%-22s %-9s %-6s %-12s %s\n' "Student" "Present" "Days" "Percentage" "P/A Record"

for (( s = 0; s < student_count; s++ )); do
    present=${present_counts[s]}
    percentage=$(( present * 100 / day_count ))
    printf '%-22s %-9s %-6s %-12s %s\n' \
        "${student_names[s]}" \
        "$present" \
        "$day_count" \
        "${percentage}%" \
        "${attendance_records[s]}"

    if (( present * 100 < 75 * day_count )); then
        below_threshold+=("${student_names[s]} ($present/$day_count = ${percentage}%)")
    fi
done

echo
if (( ${#below_threshold[@]} == 0 )); then
    echo "No students have attendance strictly below 75%."
else
    echo "Students with attendance strictly below 75%:"
    for entry in "${below_threshold[@]}"; do
        echo "  - $entry"
    done
fi
