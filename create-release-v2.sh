#!/bin/bash

# Usage: ./create_release.sh <DATE_OR_ITEM> <COMP1> <COMP2> ...

FOLDER_NAME="$1"
shift
COMPONENTS=("$@")

# --------------------------
# Input Control
# --------------------------

if [[ -z "$FOLDER_NAME" || ${#COMPONENTS[@]} -eq 0 ]]; then
    echo "ERROR: Missing parameters."
    echo "Usage: $0 <DATE_OR_ITEM> <COMP1> <COMP2> ..."
    exit 1
fi

# --------------------------
# Setup
# --------------------------

BASE_DIR="$(pwd)"

# Inherit permissions and ownership from the current working directory
OWNER=$(stat -c '%U' "$BASE_DIR")
GROUP=$(stat -c '%G' "$BASE_DIR")
PERMS=$(stat -c '%a' "$BASE_DIR")

# --------------------------
# Ensure Component Directories Exist
# --------------------------
# This restores the logic from v1 but applies it to your input components
for comp in "${COMPONENTS[@]}"; do
    if [[ ! -d "$BASE_DIR/$comp" ]]; then
        mkdir -p "$BASE_DIR/$comp"
        chown "$OWNER:$GROUP" "$BASE_DIR/$comp"
        chmod "$PERMS" "$BASE_DIR/$comp"
        echo "Created missing component folder: $comp"
    fi
done

# --------------------------
# Structure Creation (Releases)
# --------------------------

for comp in "${COMPONENTS[@]}"; do

    TARGET="$BASE_DIR/$comp/$FOLDER_NAME"

    if [[ -d "$TARGET" ]]; then
        echo "WARNING: The path $TARGET already exists. Skipping $comp."
        continue
    fi

    mkdir -p "$TARGET/CONF"
    mkdir -p "$TARGET/SORGENTE"

    # Apply permissions recursively to the new release folder
    chown -R "$OWNER:$GROUP" "$TARGET"
    chmod -R "$PERMS" "$TARGET"

    echo "Created release for $comp → $FOLDER_NAME"
done

echo "Operation completed."
