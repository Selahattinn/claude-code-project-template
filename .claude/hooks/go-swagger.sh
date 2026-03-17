#!/bin/bash

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

# Only process .go files
if [[ ! "$FILE_PATH" =~ \.go$ ]]; then
  exit 0
fi

# Only regenerate docs when handler files change
if [[ ! "$FILE_PATH" =~ handler ]]; then
  exit 0
fi

SWAG="$HOME/go/bin/swag"

if [ ! -f "$SWAG" ]; then
  echo "{\"systemMessage\": \"swag not installed — skipping swagger generation\"}"
  exit 0
fi

OUTPUT=$("$SWAG" init -g cmd/server/main.go -o docs --parseInternal 2>&1)

if [ $? -ne 0 ]; then
  echo "{\"systemMessage\": \"swag init failed:\n$OUTPUT\"}"
else
  echo "{\"systemMessage\": \"swagger docs regenerated OK\"}"
fi

exit 0
