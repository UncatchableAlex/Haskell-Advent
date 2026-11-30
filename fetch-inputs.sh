#!/usr/bin/env bash
# usage: ./fetch.sh <year> <day> <session-token>
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "usage: $0 <year>  <token>" >&2
  exit 1
fi

year=$1
token=$2

dir="src/Y${year}/inputs"
mkdir -p "$dir"

for day in {1..25}; do
  out="${dir}/day${day}.txt"

  curl -fsS \
    --cookie "session=${token}" \
    -A "personal AoC input fetcher (https://github.com/uncatchablealex/haskell-advent)" \
    "https://adventofcode.com/${year}/day/${day}/input" \
    -o "${out}.tmp"

  mv "${out}.tmp" "$out"
  echo "saved $out"
done
