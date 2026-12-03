const std = @import("std");

const Color = enum {
    red,
    orange,
    yellow,
    green,
    blue,
    violet,
};

pub fn solve(allocator: std.mem.Allocator, io: std.Io, path: []const u8) !u64 {
    var colors: std.ArrayList(Color) = .empty;
    defer colors.deinit(allocator);
    const file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    // Buffer must be at least as large as the longest line + delimiter
    var chunk_buffer: [64]u8 = undefined;
    var reader = file.reader(io, &.{});

    while (true) {
        var color: Color = undefined;
        const bytes_read = try reader.interface.readSliceShort(&chunk_buffer);
        if (bytes_read == 0) break;
        for (chunk_buffer[0..bytes_read]) |char| {
            color = switch (char) {
                'r' => .red,
                'o' => .orange,
                'y' => .yellow,
                'g' => .green,
                'b' => .blue,
                'v' => .violet,
                else => continue,
            };
            try colors.append(allocator, color);
        }
    }

    var distance: u64 = 0;
    var curr_color: Color = .red;
    while (colors.items.len > 0) {
        var rm_i: usize = undefined;
        var largest_diff: i8 = 0;

        for (colors.items, 0..) |color, i| {
            var diff: i8 = @as(i8, @backingInt(color)) - @as(i8, @backingInt(curr_color));
            if (diff <= 0) diff += 6;
            if (diff == 6) {
                largest_diff = 6;
                rm_i = i;
                break;
            } else if (diff > largest_diff) {
                largest_diff = diff;
                rm_i = i;
            }
        }

        curr_color = colors.swapRemove(rm_i);
        distance += @intCast(largest_diff);
    }

    return distance;
}

test "day2 Ex 1" {
    const result = try solve(std.testing.allocator, std.testing.io, "Input/eg/day2-1.txt");
    try std.testing.expectEqual(@as(u64, 32), result);
}
test "day2 Ex 2" {
    const result = try solve(std.testing.allocator, std.testing.io, "Input/eg/day2-2.txt");
    try std.testing.expectEqual(@as(u64, 33), result);
}
test "day2 Ex 3" {
    const result = try solve(std.testing.allocator, std.testing.io, "Input/eg/day2-3.txt");
    try std.testing.expectEqual(@as(u64, 55), result);
}
test "day2 Ex 4" {
    const result = try solve(std.testing.allocator, std.testing.io, "Input/eg/day2-4.txt");
    try std.testing.expectEqual(@as(u64, 103), result);
}

test "day2 real" {
    const result = try solve(std.testing.allocator, std.testing.io, "Input/real/day2.txt");
    try std.testing.expectEqual(@as(u64, 5575), result);
}
