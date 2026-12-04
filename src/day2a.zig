const std = @import("std");

const Color = enum {
    red,
    orange,
    yellow,
    green,
    blue,
    violet,
};

pub fn solve(input: []const u8) u64 {
    var distance: u64 = 0;
    var curr_color: Color = .red;

    for (input) |char| {
        const color: Color = switch (char) {
            'r' => .red,
            'o' => .orange,
            'y' => .yellow,
            'g' => .green,
            'b' => .blue,
            'v' => .violet,
            else => continue,
        };
        var diff: u64 = @as(u64, @backingInt(color)) + 6 - @as(u64, @backingInt(curr_color));
        if (diff > 6) diff -= 6;
        distance += diff;
        curr_color = color;
    }

    return distance;
}

test "day2 Ex 1" {
    try test_day_string(16, "obbvb");
}
test "day2 Ex 2" {
    try test_day_string(11, "roygbv");
}
test "day2 Ex 3" {
    try test_day_string(30, "vbgyor");
}
test "day2 Ex 4" {
    try test_day_string(35, "vvvvvv");
}

test "day2 real" {
    try test_day_path(3268, "Input/day2.txt");
}

fn test_day_string(expected: u64, text: []const u8) !void {
    const result = solve(text);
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
    const result = solve(input);
    try std.testing.expectEqual(expected, result);
}
