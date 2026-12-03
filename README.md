# AoC 2026
`zig build test` runs all tests. The executable defaults to day 1; to choose a
day at runtime, pass it after `--`. An input path can optionally follow:

```powershell
zig build run -- 1
zig build run -- 1 Input/eg/day1.txt
```

Add a day module, its dispatcher case in `src/main.zig`, and its import in
`src/all_tests.zig` to include it in the executable and all-day test run.
