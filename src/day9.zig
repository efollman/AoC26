// p1 finished p2 about as stinky as expected code is also messy and will likely be hard to adapt
// (bucket fill unknown and check for two traces availabe? (no even example is less defined) would still have to optimize loop? or is fill all expected?)

const std = @import("std");

const Allocator = std.mem.Allocator;

const InputErr = error{Invalid};

// const TraceProps = struct {
//     trace: bool = false,
//     connects_right: bool = false,
//     connects_left: bool = false,
//     connects_up: bool = false,
//     connects_down: bool = false,
// };

const Point2usize = struct {
    x: usize,
    y: usize,
};

const ConnectType = enum {
    obstructed,
    trace,
    possible,
};

fn parse_input(allocator: Allocator, input: []const u8) ![][]u8 {
    var charMat: std.ArrayList([]u8) = .empty;
    errdefer {
        for (charMat.items) |item| {
            allocator.free(item);
        }
        charMat.deinit(allocator);
    }

    var x_size: usize = 0;

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r"); // Strip trailing '\r' if handling Windows (CRLF) line endings
        if (line.len == 0) continue;
        if (x_size == 0) {
            x_size = line.len;
        } else if (line.len != x_size) return InputErr.Invalid;

        try charMat.append(allocator, try allocator.dupe(u8, line));
    }
    return try charMat.toOwnedSlice(allocator);
}

fn deduce_traces(charMat: [][]u8) void {
    var change: bool = true;

    while (change) {
        change = false;
        for (charMat, 0..) |*row, i| {
            for (row.*, 0..) |*c, j| {
                if (c.* == '.') {
                    if (deduce_current_trace(charMat, .{ .x = j, .y = i })) |char| {
                        c.* = char;
                        change = true;
                    }
                }
            }
        }
    }
}

fn deduce_current_trace(charMat: [][]u8, pos: Point2usize) ?u8 {
    const x_size = charMat[0].len;
    const y_size = charMat.len;

    var connect_ltrb: [4]ConnectType = @splat(.obstructed);

    // left
    if (pos.x > 0) {
        const left = charMat[pos.y][pos.x - 1];
        if (left == '.') {
            connect_ltrb[0] = .possible;
        } else if (left == 'F' or left == 'L' or left == '-') {
            connect_ltrb[0] = .trace;
        }
    }
    // right
    if (pos.x < x_size - 1) {
        const right = charMat[pos.y][pos.x + 1];
        if (right == '.') {
            connect_ltrb[2] = .possible;
        } else if (right == 'J' or right == '7' or right == '-') {
            connect_ltrb[2] = .trace;
        }
    }
    // top
    if (pos.y > 0) {
        const top = charMat[pos.y - 1][pos.x];
        if (top == '.') {
            connect_ltrb[1] = .possible;
        } else if (top == '7' or top == 'F' or top == '|') {
            connect_ltrb[1] = .trace;
        }
    }
    // bottom
    if (pos.y < y_size - 1) {
        const bottom = charMat[pos.y + 1][pos.x];
        if (bottom == '.') {
            connect_ltrb[3] = .possible;
        } else if (bottom == 'L' or bottom == 'J' or bottom == '|') {
            connect_ltrb[3] = .trace;
        }
    }

    var trace_sum: usize = 0;
    var possible_sum: usize = 0;

    for (connect_ltrb) |contype| {
        switch (contype) {
            .trace => trace_sum += 1,
            .possible => possible_sum += 1,
            else => {},
        }
    }


    if (trace_sum != 2 and trace_sum + possible_sum == 2) {
        for (&connect_ltrb) |*contype| {
            if (contype.* == .possible) contype.* = .trace;
        }
        trace_sum = 2;
    }



    if (trace_sum == 2) {
        if (connect_ltrb[0] == .trace and connect_ltrb[1] == .trace) return 'J';
        if (connect_ltrb[0] == .trace and connect_ltrb[2] == .trace) return '-';
        if (connect_ltrb[0] == .trace and connect_ltrb[3] == .trace) return '7';
        if (connect_ltrb[1] == .trace and connect_ltrb[2] == .trace) return 'L';
        if (connect_ltrb[1] == .trace and connect_ltrb[3] == .trace) return '|';
        if (connect_ltrb[2] == .trace and connect_ltrb[3] == .trace) return 'F';
    }

    return null;
    //return char based on connect_ltrb
}

fn calc_time(charMat: []const []const u8) u64 {
    var microseconds: u64 = 0;
    for (charMat, 0..) |row, i| {
        for (row, 0..) |c, j| {
            const basetime: u64 = switch (c) {
                '|' => 2,
                '-' => 3,
                'F' => 5,
                '7' => 7,
                'L' => 11,
                'J' => 13,
                else => 0,
            };

            microseconds += basetime * (1 + (i) * 1 + j * 1000);
        }
    }
    return microseconds;
}

pub fn solve(allocator: std.mem.Allocator, input: []const u8) !u64 {
    const charMat = try parse_input(allocator, input);
    defer {
        for (charMat) |item| {
            allocator.free(item);
        }
        allocator.free(charMat);
    }

    deduce_traces(charMat);

    // for (charMat) |line| {
    //     std.debug.print("{s}\n", .{line});
    // }
    // std.debug.print("\n", .{});

    const time: u64 = calc_time(charMat);

    return time;
}

test "day9 Ex" {
    try test_day_string(1853455,
        \\..........
        \\.|.F..|...
        \\..|....-..
        \\...L.F-..J
        \\L...#...-.
        \\.....-...|
        \\..7#L..|..
        \\|.........
        \\..||..-.-.
        \\..........
    );
}

// test "day9 real" {
//     try test_day_path(0, "Input/day9.txt");
// }

fn test_day_string(expected: u64, text: []const u8) !void {
    const result = try solve(std.testing.allocator, text);
    try std.testing.expectEqual(expected, result);
}

fn test_day_path(expected: u64, path: []const u8) !void {
    const allocator = std.testing.allocator;
    const input = try std.Io.Dir.cwd().readFileAlloc(
        std.testing.io,
        path,
        allocator,
        .unlimited,
    );
    defer allocator.free(input);
    const result = try solve(allocator, input);
    try std.testing.expectEqual(expected, result);
}
