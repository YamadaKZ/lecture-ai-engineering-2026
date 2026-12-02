#!/usr/bin/env bash
set +x
set -euo pipefail

read -r -s -p 'Gemini API キー: ' gemini_api_key
printf '\n' >&2
if [[ -z "$gemini_api_key" ]]; then
  printf 'Gemini API キーを入力してください。\n' >&2
  exit 1
fi

request_body_file=$(mktemp)
trap 'rm -f -- "$request_body_file"' EXIT
printf '%s\n' '{"contents":[{"role":"user","parts":[{"text":"桃太郎の話を3行で教えて"}]}]}' > "$request_body_file"

# Git Bash から Windows の curl へ本文の UTF-8 をそのまま渡す。
(
  cd -- "$(dirname -- "$request_body_file")"
  printf 'x-goog-api-key: %s\n' "$gemini_api_key" |
    curl --disable --silent --show-error --fail-with-body --max-time 30 \
      --header @- \
      --header 'Content-Type: application/json' \
      --data-binary "@$(basename -- "$request_body_file")" \
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent'
)
