const std = @import("std");

const Color = enum {
    red,
    orange,
    yellow,
    green,
    blue,
    violet,
    mystery,
};

const InputErr = error{
    InvalidInput,
};

pub fn solve(allocator: std.mem.Allocator, input: []const []const u8) !u64 {
    var big_code: std.ArrayList(Color) = .empty; //could initcapacity to optimize further;
    defer big_code.deinit(allocator);

    for (input) |code| {
        for (code) |char| {
            try big_code.append(allocator, switch (char) {
                'r' => .red,
                'o' => .orange,
                'y' => .yellow,
                'g' => .green,
                'b' => .blue,
                'v' => .violet,
                '?' => .mystery,
                else => return InputErr.InvalidInput,
            });
        }
    }

    for (1..big_code.items.len + 1) |len| {
        if (isSolvable(big_code.items, len)) {
            return len;
        }
    }

    return 0;
}

fn isSolvable(code: []const Color, len: usize) bool {
    for (0..len) |i| {
        var candidate: Color = .mystery;
        var j: usize = i;
        while (j < code.len) : (j += len) {
            if (code[j] == .mystery) {
                continue;
            } else if (candidate == .mystery) {
                candidate = code[j];
            } else if (candidate != code[j]) {
                return false;
            }
        }
    }
    return true;
}

test "day4b Ex" {
    try test_day_string(16,
        \\rro??
        \\?g
        \\?g???
        \\??r?????
        \\??g?
        \\??
        \\yy?v?o
        \\???v
        \\b?g??
        \\?y??v?or
        \\????r?o
        \\??
        \\?????
        \\?r??v?r
    );
}

test "day4b real" {
    try test_day_path(1749, "Input/day4.txt");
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
