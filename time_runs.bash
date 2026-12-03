#!/usr/bin/env bash

zig build -Doptimize=fast

for i in {1..3}; do
    start=${EPOCHREALTIME//.}
    ./zig-out/bin/AoC26 $i
    end=${EPOCHREALTIME//.}

    # Divide microseconds by 1,000 to get milliseconds

    elapsed_us=$((end - start))
    elapsed_ms=$(( elapsed_us / 1000))
    elapsed_us=$((elapsed_us - (elapsed_ms*1000)))

    echo "${elapsed_ms}.${elapsed_us} ms"
    echo ""
done
