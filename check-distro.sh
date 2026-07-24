#!/bin/sh

ROOT="${1:-$(pwd)}"
script_dir="$(dirname "$0")"
MANIFEST="$script_dir/distro-required.files"

fail=0
ok_count=0
fail_count=0

if [ ! -f "$MANIFEST" ]; then
    printf 'ERROR: manifest not found: %s\n' "$MANIFEST"
    exit 1
fi

while read -r line; do
    [ -z "$line" ] && continue
    case $line in
    \#*) continue ;;
    esac

    if [ -e "$ROOT/$line" ]; then
        printf 'OK: %s\n' "$line"
        ok_count=$((ok_count + 1))
    else
        printf 'FAIL: %s\n' "$line"
        fail=1
        fail_count=$((fail_count + 1))
    fi
done < "$MANIFEST"

if [ "$fail_count" -eq 0 ] && [ "$ok_count" -eq 0 ]; then
    printf 'ERROR: manifest is empty: %s\n' "$MANIFEST"
    exit 1
fi

printf 'Summary: %d OK, %d FAIL\n' "$ok_count" "$fail_count"

if [ "$fail" -eq 0 ]; then
    printf 'Exist 0\n'
    exit 0
else
    printf 'Exist 1\n'
    exit 1
fi