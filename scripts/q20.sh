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

read_name() {
    local prompt=$1
    local __var=$2
    local raw

    while true; do
        if ! read_input "$prompt" raw; then
            return 1
        fi
        raw=$(trim_string "$raw")
        if [[ -z $raw ]]; then
            echo "Invalid name: the item name cannot be empty. Please try again." >&2
            continue
        fi
        if [[ $raw == *$'\t'* ]]; then
            echo "Invalid name: tab characters are not allowed." >&2
            continue
        fi
        printf -v "$__var" '%s' "$raw"
        return 0
    done
}

read_integer_range() {
    local prompt=$1
    local __var=$2
    local minimum=$3
    local raw number

    while true; do
        if ! read_input "$prompt" raw; then
            return 1
        fi
        raw=$(trim_string "$raw")
        if [[ ! $raw =~ ^-?[0-9]+$ ]]; then
            echo "Invalid input: '$raw' is not a whole number. Please try again." >&2
            continue
        fi
        number=$(normalize_int "$raw")
        if (( number < minimum )); then
            echo "Invalid input: value must be at least $minimum. Please try again." >&2
            continue
        fi
        printf -v "$__var" '%s' "$number"
        return 0
    done
}

print_menu() {
    cat <<'EOF'
===== Q20: Shopping Cart =====
1) Add item   2) Remove item   3) View cart   4) Print bill   5) Exit
EOF
}

declare -a item_names=()
declare -a item_prices=()
declare -a item_quantities=()

find_item() {
    local name=$1
    local i

    for (( i = 0; i < ${#item_names[@]}; i++ )); do
        if [[ ${item_names[i]} == "$name" ]]; then
            printf '%s\n' "$i"
            return 0
        fi
    done
    return 1
}

echo "Q20: Shopping Cart and Itemized Bill"

while true; do
    echo
    print_menu
    if ! read_input "Enter your choice (1-5): " raw_choice; then
        exit 1
    fi
    choice=$(trim_string "$raw_choice")

    case $choice in
        1)
            if ! read_name "Enter item name: " name; then
                exit 1
            fi
            if ! read_integer_range "Enter whole-number price (>= 0): " price 0; then
                exit 1
            fi
            if ! read_integer_range "Enter whole-number quantity (>= 1): " quantity 1; then
                exit 1
            fi

            if existing_index=$(find_item "$name"); then
                item_prices[existing_index]=$price
                item_quantities[existing_index]=$(( item_quantities[existing_index] + quantity ))
                echo "Item '$name' already exists: price updated to $price and quantity increased by $quantity."
            else
                item_names+=("$name")
                item_prices+=("$price")
                item_quantities+=("$quantity")
                echo "Added item '$name' (price $price, quantity $quantity)."
            fi
            ;;
        2)
            if (( ${#item_names[@]} == 0 )); then
                echo "The cart is empty; there is nothing to remove."
                continue
            fi
            if ! read_name "Enter the name of the item to remove: " name; then
                exit 1
            fi
            if existing_index=$(find_item "$name"); then
                count=${#item_names[@]}
                for (( i = existing_index; i < count - 1; i++ )); do
                    item_names[i]=${item_names[i + 1]}
                    item_prices[i]=${item_prices[i + 1]}
                    item_quantities[i]=${item_quantities[i + 1]}
                done
                unset "item_names[$(( count - 1 ))]"
                unset "item_prices[$(( count - 1 ))]"
                unset "item_quantities[$(( count - 1 ))]"
                echo "Removed item '$name' from the cart."
            else
                echo "Item '$name' was not found in the cart." >&2
            fi
            ;;
        3)
            if (( ${#item_names[@]} == 0 )); then
                echo "The cart is empty."
            else
                echo "Items currently in the cart:"
                printf '%-20s %10s %8s %12s\n' "Item" "Price" "Qty" "Line Total"
                for (( i = 0; i < ${#item_names[@]}; i++ )); do
                    line_total=$(( item_prices[i] * item_quantities[i] ))
                    printf '%-20s %10d %8d %12d\n' "${item_names[i]}" "${item_prices[i]}" "${item_quantities[i]}" "$line_total"
                done
            fi
            ;;
        4)
            if (( ${#item_names[@]} == 0 )); then
                echo "The cart is empty. Add items before printing a bill."
                continue
            fi

            echo "================ ITEMIZED BILL ================"
            printf '%-20s %10s %8s %12s\n' "Item" "Price" "Qty" "Line Total"

            subtotal=0
            for (( i = 0; i < ${#item_names[@]}; i++ )); do
                line_total=$(( item_prices[i] * item_quantities[i] ))
                subtotal=$(( subtotal + line_total ))
                printf '%-20s %10d %8d %12d\n' "${item_names[i]}" "${item_prices[i]}" "${item_quantities[i]}" "$line_total"
            done

            discount=0
            if (( subtotal > 1000 )); then
                discount=$(( subtotal * 10 / 100 ))
            fi
            final_total=$(( subtotal - discount ))

            echo "-----------------------------------------------"
            printf '%-20s %10s %8s %12d\n' "Subtotal" "" "" "$subtotal"
            if (( subtotal > 1000 )); then
                printf '%-20s %10s %8s %12d\n' "Discount (10%)" "" "" "$discount"
            else
                printf '%-20s %10s %8s %12d\n' "Discount (0%)" "" "" "$discount"
            fi
            printf '%-20s %10s %8s %12d\n' "Final Total" "" "" "$final_total"
            echo "Note: The 10% discount applies only when the subtotal is strictly greater than 1000."
            ;;
        5)
            echo "Exiting shopping cart. Goodbye."
            break
            ;;
        *)
            echo "Invalid menu choice: '$choice'. Please enter a number from 1 to 5." >&2
            ;;
    esac
done
