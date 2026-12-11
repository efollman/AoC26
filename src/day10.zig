// NOT STARTED A* is probalbly possible, though djkstras would be a lot simpler
// need to parse nodes with values first then pathfind

const std = @import("std");

const Allocator = std.mem.Allocator;

const InputErr = error{Invalid};

pub fn solve(allocator: Allocator, input: []const u8) !u64 {
    _ = allocator;

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r"); // Strip trailing '\r' if handling Windows (CRLF) line endings
        if (line.len == 0) continue;
    }

    return 0;
}

test "day10 Ex" {
    try test_day_string(0, "");
}

test "day10 real" {
    try test_day_path(0, "Input/day10.txt");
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
