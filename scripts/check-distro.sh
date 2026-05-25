#!/bin/sh

ROOT=${1:-$(pwd)}
script_dir=$(dirname "$0")
manifest_dir=$(dirname "$script_dir")
MANIFEST="$manifest_dir/distro-required.files"

fail=0

while read -r line; do
    [ -z "$line" ] && continue
    case $line in
    \#*) continue ;;
    esac

    if [ -e "$ROOT/$line" ]; then
        printf 'OK: %s\n' "$line"
    else
        printf 'FAIL: %s\n' "$line"
        fail=1
    fi
done < "$MANIFEST"

if [ "$fail" -eq 0 ]; then
    printf 'Exist 0\n'
    exit 0
else
    printf 'Exist 1\n'
    exit 1
fi
