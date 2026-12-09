//part one seems more complicated than it is, im guessing part two is going to be some sort of crazy optimization problem (fill all traces type thing?)

const std = @import("std");

const Allocator = std.mem.Allocator;

const InputErr = error{Invalid};

const Trace = packed struct {
    trace: bool = false,
    connects_right: bool = false,
    connects_left: bool = false,
    connects_up: bool = false,
    connects_down: bool = false,
};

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
    var traceMat: std.ArrayList([]u8) = .empty;
    errdefer {
        for (traceMat.items) |item| {
            allocator.free(item);
        }
        traceMat.deinit(allocator);
    }

    var x_size = 0;

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r"); // Strip trailing '\r' if handling Windows (CRLF) line endings
        if (line.len == 0) continue;
        if (x_size == 0) {
            x_size = line.len;
        } else if (line.len != x_size) return InputErr.Invalid;

        var trace_line: std.ArrayList(Trace) = .empty;
        defer trace_line.deinit(allocator);

        // try traceMat.append(allocator, try allocator.dupe(u8, line));
    }
    return try traceMat.toOwnedSlice(allocator);
}

fn trace_props(char: u8) !Trace {
    if (char == '#') {
        try trace_line.append(allocator, .{});
    } else if (char == '.') {
        try trace_line.append(allocator, .{ .trace = false, .connects_right = true, .connects_left = true, .connects_down = true, .connects_up = true });
    } else if (char == '|') {
        try trace_line.append(allocator, .{ .trace = true, .connects_up = true, .connects_down = true });
    } else if (char == '-') {
        try trace_line.append(allocator, .{ .trace = true, .connects_left = true, .connects_right = true });
    } else if (char == 'F') {
        try trace_line.append(allocator, .{ .trace = true, .connects_down = true, .connects_right = true });
    } else if (char == '7') {
        try trace_line.append(allocator, .{ .trace = true, .connects_left = true, .connects_down = true });
    } else if (char == 'L') {
        try trace_line.append(allocator, .{ .trace = true, .connects_up = true, .connects_right = true });
    } else if (char == 'J') {
        try trace_line.append(allocator, .{ .trace = true, .connects_left = true, .connects_up = true });
    } else return InputErr.Invalid;
}
//
// fn deduce_traces(traceMat: [][]u8) !void {}
//
// fn deduce_current_trace(traceMat: [][]u8, pos: Point2i32) u8 {
//     const x_size = traceMat[0].len;
//     const y_size = traceMat.len;
//
//     var connect_ltrb: [4]ConnectType = @splat(.obstructed);
//
//     // left
//     if (pos.x > 0) {
//         const left = char[pos.y][pos.x-1];
//         if (left == '.') {
//             connect_ltrb[0] = .possible;
//         } else if (left == 'F' or left == 'L' or left == '-'){}
//
//
//     }
// }
//
// pub fn solve(allocator: std.mem.Allocator, input: []const u8) !u64 {
//     var traceMat = try parse_input(allocator, input);
//
//     return 0;
// }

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
