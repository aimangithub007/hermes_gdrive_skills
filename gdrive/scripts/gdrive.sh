#!/bin/bash
# Wrapper script for Google Drive operations in Hermes.
# Usage: ./gdrive.sh <action> <args...>

HERMES_HOME="${HERMES_HOME:-$HOME/.hermes}"
GDRIVE_SCRIPT="$HERMES_HOME/skills/productivity/google-workspace/scripts/google_api.py"

if [ ! -f "$GDRIVE_SCRIPT" ]; then
    echo "ERROR: Google API script not found at $GDRIVE_SCRIPT"
    echo "Make sure the 'google-workspace' skill is installed."
    exit 1
fi

python3 "$GDRIVE_SCRIPT" drive "$@"
