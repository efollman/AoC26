// current idea is recursing will make a map that is way to big, will be slow to pathfind for sure.
// generalize to find the quickest paths for each room from each side to other (or if not possible)
// can then use that data to solve the recursed version for each room and get new numbers
// recurse 8 times

const std = @import("std");

const Allocator = std.mem.Allocator;

const InputErr = error{Invalid};

const Room = struct {
    lt: u64,
    lr: u64,
    lb: u64,
    tr: u64,
    tb: u64,
    rb: u64,
};

pub fn solve(allocator: Allocator, input: []const u8) !u64 {
    _ = allocator;

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r"); // Strip trailing '\r' if handling Windows (CRLF) line endings
        if (line.len == 0) continue;
    }

    return 0;
}

test "day12 Ex" {
    try test_day_string(0, "");
}

test "day12 real" {
    try test_day_path(0, "Input/day12.txt");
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
