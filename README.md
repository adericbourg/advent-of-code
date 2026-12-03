# Advent of Code

## Fetching a puzzle input

```sh
./fetch-input.sh [day] [year]
```

- `day`: 1–25. Defaults to today's puzzle; outside December it must be given.
- `year`: defaults to the current year.
- "Today" is in US Eastern time, when AoC unlocks puzzles (06:00 in Paris).

Saves to `<year>/day<NN>/input.txt` (git-ignored: AoC asks that inputs not be published). An existing file is never re-downloaded.

The script needs your adventofcode.com `session` cookie (browser devtools → Storage → Cookies). Provide it either way:

- `export AOC_SESSION=<cookie>`
- or save it to `~/.config/aoc/session`
