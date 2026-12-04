const std = @import("std");

pub fn solve(allocator: std.mem.Allocator, input: []const []const u8) !u64 {
    _ = allocator;
    _ = input;
    return 0;
}

test "dayn Ex" {
    try test_day_string(0, "");
}

test "dayn real" {
    try test_day_path(0, "Input/dayn.txt");
}

const my = @import("my_tools.zig");

fn test_day_string(expected: u64, text: []const u8) !void {
    var allocator = std.testing.allocator;
    const input = try my.line_splitter(allocator, text);
    defer {
        for (input) |item| {
            allocator.free(item);
        }
        allocator.free(input);
    }
    const result = try solve(allocator, input);
    try std.testing.expectEqual(expected, result);
}

fn test_day_path(expected: u64, path: []const u8) !void {
    var allocator = std.testing.allocator;
    const input = try my.line_reader(allocator, std.testing.io, 1024, path);
    defer {
        for (input) |item| {
            allocator.free(item);
        }
        allocator.free(input);
    }
    const result = try solve(allocator, input);
    try std.testing.expectEqual(expected, result);
}
