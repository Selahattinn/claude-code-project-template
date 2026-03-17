#!/bin/bash

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

# Only process .go files
if [[ ! "$FILE_PATH" =~ \.go$ ]]; then
  exit 0
fi

OUTPUT=$(go build ./... 2>&1)

if [ $? -ne 0 ]; then
  echo "{\"systemMessage\": \"go build failed:\n$OUTPUT\"}"
else
  echo "{\"systemMessage\": \"go build OK\"}"
fi

exit 0
