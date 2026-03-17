#!/bin/bash

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

# Only process .go files
if [[ ! "$FILE_PATH" =~ \.go$ ]]; then
  exit 0
fi

# Run goimports (formats + fixes imports), fall back to gofmt
GOIMPORTS="$HOME/go/bin/goimports"

if [ -f "$GOIMPORTS" ]; then
  "$GOIMPORTS" -w "$FILE_PATH"
else
  gofmt -w "$FILE_PATH"
fi

exit 0
