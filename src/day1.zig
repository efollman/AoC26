const std = @import("std");

pub fn solve(allocator: std.mem.Allocator, input: []const u8) !u64 {
    var counts: std.AutoHashMap(u64, u64) = .init(allocator);
    defer counts.deinit(); // hash map still old format and holds on to allocator

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r"); // Strip trailing '\r' if handling Windows (CRLF) line endings

        if (line.len == 0) continue;

        const num = try std.fmt.parseInt(u64, line, 10);

        if (counts.getPtr(num)) |count_ptr| {
            count_ptr.* += 1;
        } else {
            try counts.put(num, 1);
        }
    }

    var smallest_num: [3]u64 = @splat(0);
    var smallest_count: [3]u64 = @splat(std.math.maxInt(u64));

    var it = counts.iterator();
    while (it.next()) |entry| {
        var holder_num: u64 = entry.key_ptr.*;
        var holder_count: u64 = entry.value_ptr.*;

        for (0..3) |i| {
            if (holder_count <= smallest_count[i]) {
                std.mem.swap(u64, &smallest_count[i], &holder_count);
                std.mem.swap(u64, &smallest_num[i], &holder_num);
            }
        }
    }

    return smallest_num[0] * smallest_num[1] * smallest_num[2];
}

test "day1 Ex" {
    try test_day_string(193050,
        \\57
        \\57
        \\55
        \\57
        \\76
        \\78
        \\57
        \\45
        \\43
        \\78
        \\43
        \\76
        \\43
        \\78
        \\57
        \\45
        \\57
        \\76
        \\43
        \\43
        \\76
    );
}

// test "day1 real" {
//     try test_day_path(36672000, "Input/day1.txt");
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
