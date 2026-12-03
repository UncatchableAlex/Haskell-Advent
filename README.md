# Haskell Advent of Code

This is a repo dedicated to solving the annual
[Advent of Code](https://adventofcode.com) challenge entirely in Haskell!

## Downloading Your Inputs

The creator of AoC requests that we don't share our personalized inputs, so I
wrote a helpful bash script, [`fetch-inputs.sh`](/fetch-inputs.sh). To use it,
log into [AoC](https://adventofcode.com), open developer tools, copy the session
cookie and run the following from the project root:

```bash
./fetch-inputs.sh <SESSION-COOKIE> <YEAR>
```

Inputs are written to `src/Y<YEAR>/inputs/`.

If you are the paranoid type, make sure to clear the cookie from your TTY
history.

## Running these solutions

To run my solutions, run `cabal run` from the project root. I have a few cabal
dependencies, so consider checking out my [`advent.cabal`](/src/Y2026/diary.md)
file first to get a sense of what cabal will try to download to your machine.

By default, [`Main.hs`](/src/Main.hs) will only run the latest year's challenge.
Modify the selected year at the top of `Main.hs` if you would like to run a
different year.

As of 2026, I'm trying to write a short summary of my solution in a file called
[`diary.md`](/src/Y2026/diary.md) To see my personal insights, consider opening
that file too.

## Line endings

Inputs are expected to use Unix (`\n`) line endings. I haven't tested Windows
`\r\n` endings, so YMMV if you are on a Windows machine.
