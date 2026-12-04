const std = @import("std");

const Color = enum {
    orange,
    yellow,
    green,
    blue,
    violet,
    red,
};

pub fn solve(allocator: std.mem.Allocator, io: std.Io, path: []const u8) !u64 {
    _ = allocator;
    var color_counts: [6]u64 = @splat(0);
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
                'o' => .orange,
                'y' => .yellow,
                'g' => .green,
                'b' => .blue,
                'v' => .violet,
                'r' => .red,
                else => continue,
            };

            color_counts[@backingInt(color)] += 1;
        }
    }

    var distance: u64 = 0;
    var curr_color: Color = .red;

    var i: usize = color_counts.len;
    while (i > 0) {
        i -= 1;
        if (color_counts[i] != 0) {
            var diff: i8 = @as(i8, @intCast(i)) - @as(i8, @backingInt(curr_color));
            if (diff <= 0) diff += 6;
            curr_color = @fromBackingInt(@intCast(i));
            distance += ((color_counts[i] - 1) * 6) + @as(u64, @intCast(diff));
        }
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
