//part one seems more complicated than it is, im guessing part two is going to be some sort of crazy optimization problem (fill all traces type thing?)

const std = @import("std");

pub fn solve(allocator: std.mem.Allocator, input: []const u8) !u64 {
    _ = allocator;

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r"); // Strip trailing '\r' if handling Windows (CRLF) line endings
        if (line.len == 0) continue;
    }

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
