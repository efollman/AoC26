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

pub fn solve(allocator: std.mem.Allocator, input: []const u8) !u64 {
    var curr_code: std.ArrayList(Color) = try .initCapacity(allocator, 10);
    defer curr_code.deinit(allocator);

    var count: u64 = 0;

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |raw_line| {
        // Strip trailing '\r' if handling Windows (CRLF) line endings
        const code = std.mem.trimEnd(u8, raw_line, "\r");
        for (code) |char| {
            try curr_code.append(allocator, switch (char) {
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

        for (1..curr_code.items.len + 1) |len| {
            if (isSolvable(curr_code.items, len)) {
                count += len;
                break;
            }
        }
        curr_code.clearRetainingCapacity();
    }

    return count;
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

test "day4a Ex" {
    try test_day_string(16,
        \\rgbrgbrgbr
        \\?rv
        \\o??v???y
        \\??bg?v??
        \\??b?????
        \\???
    );
}

test "day4a real" {
    try test_day_path(7862, "Input/day4.txt");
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
