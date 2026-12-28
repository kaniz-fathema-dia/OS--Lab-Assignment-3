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

if (( $# != 9 )); then
    echo "Usage: bash scripts/q18.sh n1 n2 n3 n4 n5 n6 n7 n8 n9" >&2
    echo "Error: exactly nine integer arguments in row-major order are required." >&2
    exit 1
fi

declare -a matrix=()
for arg in "$@"; do
    if [[ ! $arg =~ ^-?[0-9]+$ ]]; then
        echo "Error: '$arg' is not an integer." >&2
        exit 1
    fi
    matrix+=("$(normalize_int "$arg")")
done

echo "Q18: 3x3 Matrix Row, Column, and Diagonal Sums"
echo "Matrix (row-major): ${matrix[*]}"
echo "As a grid:"
for (( row = 0; row < 3; row++ )); do
    echo "${matrix[row * 3]} ${matrix[row * 3 + 1]} ${matrix[row * 3 + 2]}"
done

declare -a row_sums=()
declare -a column_sums=()

for (( row = 0; row < 3; row++ )); do
    row_sum=0
    for (( column = 0; column < 3; column++ )); do
        row_sum=$(( row_sum + matrix[row * 3 + column] ))
    done
    row_sums+=("$row_sum")
done

for (( column = 0; column < 3; column++ )); do
    column_sum=0
    for (( row = 0; row < 3; row++ )); do
        column_sum=$(( column_sum + matrix[row * 3 + column] ))
    done
    column_sums+=("$column_sum")
done

main_diagonal=$(( matrix[0] + matrix[4] + matrix[8] ))
secondary_diagonal=$(( matrix[2] + matrix[4] + matrix[6] ))

echo "Row sums           : ${row_sums[*]}"
echo "Column sums        : ${column_sums[*]}"
echo "Main diagonal sum  : $main_diagonal"
echo "Other diagonal sum : $secondary_diagonal"
