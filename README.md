# AoC 2026
`zig build test` runs all tests. The executable defaults to day 1; to choose a
day at runtime, pass it as an arg after `--`. An input path can optionally follow:

```bash
zig build run -- 1
zig build run -- 1 Input/eg/day1.txt
```
