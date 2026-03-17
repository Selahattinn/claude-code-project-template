#!/bin/bash

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')

# Only trigger on .go files
if [[ ! "$FILE_PATH" =~ \.go$ ]]; then
  exit 0
fi

# Skip generated files
if [[ "$FILE_PATH" =~ /mocks/ ]] || [[ "$FILE_PATH" =~ wire_gen\.go$ ]] || [[ "$FILE_PATH" =~ _gen\.go$ ]]; then
  exit 0
fi

OUTPUT=$(go generate ./... 2>&1)

if [ $? -ne 0 ]; then
  echo "{\"systemMessage\": \"go generate failed:\n$OUTPUT\"}"
else
  echo "{\"systemMessage\": \"go generate completed\"}"
fi

exit 0
