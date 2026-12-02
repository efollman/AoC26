const std = @import("std");

const MostCommon = struct{
    nums: [3]u64 = .{0,0,0},
    counts: [3]u64 = .{0,0,0},
    };

pub fn solve(allocator: std.mem.Allocator ,io: std.Io, path: []const u8) ![3]u64 {
    _ = allocator;
    var counts = MostCommon{};
    counts.nums[1] += 1;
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

    return counts.nums;
}

test "day1 Ex" {
    const result = try solve(std.testing.allocator, std.testing.io, "Input/eg/day1.txt");
    std.debug.print("{any}\n",.{result});
    // try std.testing.expectEqual(@as(usize, 6), result);
}
//
test "day1 real" {
    const result = try solve(std.testing.allocator, std.testing.io, "Input/real/day1.txt");
    std.debug.print("{any}\n",.{result});
    // try std.testing.expectEqual(@as(usize, 6738), result);
}
