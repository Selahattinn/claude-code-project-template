#!/bin/bash

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

# Only process .go files
if [[ ! "$FILE_PATH" =~ \.go$ ]]; then
  exit 0
fi

PACKAGE_DIR=$(dirname "$FILE_PATH")
OUTPUT=$(go vet "$PACKAGE_DIR/..." 2>&1)

if [ $? -ne 0 ]; then
  echo "$OUTPUT" >&2
  exit 2
fi

exit 0
