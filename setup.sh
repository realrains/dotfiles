#!/bin/bash
set -u

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
scripts=()
for script in "$SCRIPT_DIR"/*/setup.sh; do
    [ -f "$script" ] || continue
    scripts+=("$script")
done

if [ "${#scripts[@]}" -eq 0 ]; then
    echo "No setup scripts found." >&2
    exit 1
fi

echo "Select setups by number (space-separated), or enter 'all':"
for ((i=0; i<${#scripts[@]}; i++)); do
    printf '  %d) %s\n' "$((i + 1))" "$(basename "$(dirname "${scripts[$i]}")")"
done
printf '> '
IFS= read -r selection || exit 1
if [ "$selection" = all ]; then
    selection=$(seq 1 "${#scripts[@]}")
fi

selected=()
for number in $selection; do
    case "$number" in
        *[!0-9]*|'') echo "Invalid selection: $number" >&2; exit 1 ;;
    esac
    number=$((10#$number))
    if [ "$number" -lt 1 ] || [ "$number" -gt "${#scripts[@]}" ]; then
        echo "Invalid selection: $number" >&2
        exit 1
    fi
    selected+=("${scripts[$((number - 1))]}")
done

if [ "${#selected[@]}" -eq 0 ]; then
    echo "No setups selected."
    exit 0
fi

failed=0
for script in "${selected[@]}"; do
    echo "Setting up $(basename "$(dirname "$script")")..."
    if ! sh "$script"; then
        echo "Setup failed: $(basename "$(dirname "$script")")" >&2
        failed=1
    fi
done
exit "$failed"
