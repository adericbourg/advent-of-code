#!/usr/bin/env bash
# Download an Advent of Code puzzle input to <year>/day<NN>/input.txt.
# Session cookie: $AOC_SESSION, or the file ~/.config/aoc/session.
set -euo pipefail

usage() { echo "usage: $0 [day 1-25] [year]   (default: today's puzzle)" >&2; exit 1; }

# Puzzles unlock at midnight US Eastern, so "today" is computed there.
read -r year_now month_now day_now <<< "$(TZ=America/New_York date '+%Y %m %d')"
if [[ -z ${1:-} && $month_now != 12 ]]; then
  echo "error: no puzzle today (not December); give a day" >&2; exit 1
fi
day=${1:-$day_now}
year=${2:-$year_now}
[[ $day =~ ^[0-9]+$ ]] && (( 10#$day >= 1 && 10#$day <= 25 )) || usage
[[ $year =~ ^[0-9]{4}$ ]] || usage
day=$((10#$day))

session=${AOC_SESSION:-}
if [[ -z $session && -r ~/.config/aoc/session ]]; then
  session=$(tr -d '[:space:]' < ~/.config/aoc/session)
fi
[[ -n $session ]] || { echo "error: set AOC_SESSION or write the cookie to ~/.config/aoc/session" >&2; exit 1; }

dir=$(dirname "$0")/$year/day$(printf %02d "$day")
out=$dir/input.txt
# Inputs never change; don't hit the server again.
[[ -e $out ]] && { echo "$out already exists, skipping"; exit 0; }

mkdir -p "$dir"
tmp=$(mktemp "$dir/.input.XXXXXX")
trap 'rm -f "$tmp"' EXIT
curl --fail -sS -A "fetch-input.sh (personal Advent of Code repo)" \
  -b "session=$session" -o "$tmp" \
  "https://adventofcode.com/$year/day/$day/input"
mv "$tmp" "$out"
echo "saved $out"
