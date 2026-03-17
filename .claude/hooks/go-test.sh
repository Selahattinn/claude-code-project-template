#!/bin/bash

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

# Only process .go files, skip generated mocks
if [[ ! "$FILE_PATH" =~ \.go$ ]] || [[ "$FILE_PATH" =~ /mocks/ ]]; then
  exit 0
fi

PACKAGE_DIR=$(dirname "$FILE_PATH")
OUTPUT=$(go test "$PACKAGE_DIR/..." -count=1 -timeout 30s 2>&1)
EXIT_CODE=$?

if [ $EXIT_CODE -ne 0 ]; then
  echo "{\"systemMessage\": \"tests failed:\n$OUTPUT\"}"
else
  PASS_COUNT=$(echo "$OUTPUT" | grep -c "^ok")
  echo "{\"systemMessage\": \"tests passed ($PASS_COUNT packages)\"}"
fi

exit 0
