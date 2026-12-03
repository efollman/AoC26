#!/usr/bin/env bash

set -e

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$script_dir"
output_file="$script_dir/run_times_9800X3D_linux.txt"
: > "$output_file"

zig build -Doptimize=fast

for i in {1..3}; do
    total_us=0
    for run in {1..10}; do
        start=${EPOCHREALTIME//.}
        ./zig-out/bin/AoC26 "$i" > /dev/null
        end=${EPOCHREALTIME//.}

        elapsed_us=$((end - start))
        total_us=$((total_us + elapsed_us))
    done

    average_us=$(((total_us + 5) / 10))
    elapsed_ms=$((average_us / 1000))
    elapsed_us=$((average_us % 1000))

    line=$(printf 'day %d: %d.%03d ms' "$i" "$elapsed_ms" "$elapsed_us")
    printf '%s\n' "$line" | tee -a "$output_file"
done
