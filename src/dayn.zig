const std = @import("std");

pub fn solve(allocator: std.mem.Allocator, io: std.Io, path: []const u8) !u64 {
    _ = allocator;
    const file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    // Buffer must be at least as large as the longest line + delimiter
    var file_buffer: [256]u8 = undefined;
    var reader = file.reader(io, &file_buffer);

    while (try reader.interface.takeDelimiter('\n')) |raw_line| {
        // Strip '\r' if reading Windows CRLF line endings
        const line = std.mem.trimEnd(u8, raw_line, "\r");
        // std.debug.print("{s}\n", .{ line });
        _ = line;
    }

    return 0;
}

test "dayn Ex" {
    const result = try solve(std.testing.allocator, std.testing.io, "Input/eg/day.txt");
    try std.testing.expectEqual(@as(u64, 0), result);
}

test "dayn real" {
    const result = try solve(std.testing.allocator, std.testing.io, "Input/real/day.txt");
    try std.testing.expectEqual(@as(u64, 0), result);
}
