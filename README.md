# AoC 2026

The shared entry point dispatches to each day's solver in `src/dayN.zig`.
Day modules export a `solve` function and can contain their own tests.

```powershell
zig build run -Dday=1
zig build test -Dday=1
```

`-Dday` sets the default day for `run` and selects one day's tests. Without
`-Dday`, the executable defaults to day 1 and `zig build test` runs all tests.
To choose a day at runtime, pass it after `--`; an input path can optionally
follow:

```powershell
zig build run -- 1
zig build run -- 1 Input/eg/day1.txt
```

Add a day module, its dispatcher case in `src/main.zig`, and its import in
`src/all_tests.zig` to include it in the executable and all-day test run.
