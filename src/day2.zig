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
    _ = allocator;
    const file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    // Buffer must be at least as large as the longest line + delimiter
    var file_buffer: [64]u8 = undefined;
    var reader = file.reader(io, &.{});

    var distance: u64 = 0;
    var curr_color: Color = .red;
    var next_color: Color = .red;
    while (true) {
        const bytes_read = try reader.interface.readSliceShort(&file_buffer);
        if (bytes_read == 0) break;
        for (file_buffer[0..bytes_read]) |char| {
            next_color = switch (char) {
                'r' => .red,
                'o' => .orange,
                'y' => .yellow,
                'g' => .green,
                'b' => .blue,
                'v' => .violet,
                else => continue,
            };
            var diff: i8 = @as(i8, @backingInt(next_color)) - @as(i8, @backingInt(curr_color));
            if (diff <= 0) diff += 6;
            distance += @intCast(diff);
            // std.debug.print("curr: {any} next: {any} : {d} {d}\n", .{ curr_color, next_color, diff, distance });
            curr_color = next_color;
        }
    }

    return distance;
}

test "day2-1 Ex" {
    const result = try solve(std.testing.allocator, std.testing.io, "Input/eg/day2-1.txt");
    try std.testing.expectEqual(@as(u64, 16), result);
}
test "day2-2 Ex" {
    const result = try solve(std.testing.allocator, std.testing.io, "Input/eg/day2-2.txt");
    try std.testing.expectEqual(@as(u64, 11), result);
}
test "day2-3 Ex" {
    const result = try solve(std.testing.allocator, std.testing.io, "Input/eg/day2-3.txt");
    try std.testing.expectEqual(@as(u64, 30), result);
}
test "day2-4 Ex" {
    const result = try solve(std.testing.allocator, std.testing.io, "Input/eg/day2-4.txt");
    try std.testing.expectEqual(@as(u64, 35), result);
}
test "day2 real" {
    const result = try solve(std.testing.allocator, std.testing.io, "Input/real/day2.txt");
    try std.testing.expectEqual(@as(u64, 0), result);
}
