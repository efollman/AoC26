// UNFINISHED P1
//part one seems more complicated than it is, im guessing part two is going to be some sort of crazy optimization problem (fill all traces type thing?)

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

const Point2i32 = struct {
    x: i32 = -1,
    y: i32 = -1,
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

    var x_size = 0;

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

// fn trace_props(char: u8) !TraceProps {
//     if (char == '#') {
//         try trace_line.append(allocator, .{});
//     } else if (char == '.') {
//         try trace_line.append(allocator, .{ .trace = false, .connects_right = true, .connects_left = true, .connects_down = true, .connects_up = true });
//     } else if (char == '|') {
//         try trace_line.append(allocator, .{ .trace = true, .connects_up = true, .connects_down = true });
//     } else if (char == '-') {
//         try trace_line.append(allocator, .{ .trace = true, .connects_left = true, .connects_right = true });
//     } else if (char == 'F') {
//         try trace_line.append(allocator, .{ .trace = true, .connects_down = true, .connects_right = true });
//     } else if (char == '7') {
//         try trace_line.append(allocator, .{ .trace = true, .connects_left = true, .connects_down = true });
//     } else if (char == 'L') {
//         try trace_line.append(allocator, .{ .trace = true, .connects_up = true, .connects_right = true });
//     } else if (char == 'J') {
//         try trace_line.append(allocator, .{ .trace = true, .connects_left = true, .connects_up = true });
//     } else return InputErr.Invalid;
// }
//
fn deduce_traces(charMat: [][]u8) !void {}

fn deduce_current_trace(charMat: [][]u8, pos: Point2i32) u8 {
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
    if (pos.x < x_size) {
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
            connect_ltrb[0] = .possible;
        } else if (top == '7' or top == 'F' or top == '|') {
            connect_ltrb[0] = .trace;
        }
    }
    // bottom
    if (pos.y < y_size) {
        const bottom = charMat[pos.y + 1][pos.x];
        if (bottom == '.') {
            connect_ltrb[2] = .possible;
        } else if (bottom == 'L' or bottom == 'J' or bottom == '|') {
            connect_ltrb[2] = .trace;
        }
    }

    //return char based on connect_ltrb
}

pub fn solve(allocator: std.mem.Allocator, input: []const u8) !u64 {
    var charMat = try parse_input(allocator, input);

    return 0;
}

test "day9 Ex" {
    try test_day_string(0, "");
}

test "day9 real" {
    try test_day_path(0, "Input/day9.txt");
}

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
