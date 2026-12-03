const std = @import("std");

const Point = struct {
    x: i64,
    y: i64,

    pub fn eql(self: Point, other: Point) bool {
        return self.x == other.x and self.y == other.y;
    }
    pub fn is_valid(self: Point, max_x: i64, max_y: i64) bool {
        return (self.x <= max_x and self.x >= 0) and (self.y <= max_y and self.y >= 0);
    }
};

pub fn solve(allocator: std.mem.Allocator, io: std.Io, path: []const u8) !u64 {
    var line_list: std.ArrayList([]u8) = .empty;
    defer {
        for (line_list.items) |slice| {
            allocator.free(slice);
        }
        line_list.deinit(allocator);
    }

    var row_num: usize = 0;

    var point_list: std.ArrayList(Point) = .empty;
    defer point_list.deinit(allocator);

    const file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    // Buffer must be at least as large as the longest line + delimiter
    var file_buffer: [256]u8 = undefined;
    var reader = file.reader(io, &file_buffer);
    while (try reader.interface.takeDelimiter('\n')) |raw_line| {
        // Strip '\r' if reading Windows CRLF line endings
        const line = std.mem.trimEnd(u8, raw_line, "\r");
        for (line, 0..) |c, j| {
            if (c == '#') {
                try point_list.append(allocator, Point{ .x = @intCast(row_num), .y = @intCast(j) });
            }
        }

        row_num += 1;
        try line_list.append(allocator, try allocator.dupe(u8, line));
    }

    if (line_list.items.len == 0) return 0; //need this to prevent panic next line if no lines were loaded
    const max_x: i64 = @intCast(line_list.items[0].len - 1);
    const max_y: i64 = @intCast(line_list.items.len - 1);

    var square_count: u64 = 0;
    for (point_list.items, 0..) |p1, i| {
        //using i here as p2 for the rotations we are checking are always after in point list
        for (point_list.items[i + 1 ..]) |p2| {
            if (!(p2.x > p1.x and p2.y >= p1.y)) continue; //skip squares not in 90 deg rotation we are testing for

            const xchange: i64 = p2.x - p1.x;
            const ychange: i64 = p2.y - p1.y;

            const p3: Point = .{ .x = p2.x - ychange, .y = p2.y + xchange };
            if (!p3.is_valid(max_x, max_y)) continue;
            const p4: Point = .{ .x = p3.x - xchange, .y = p3.y - ychange };
            if (!p4.is_valid(max_x, max_y)) continue;

            if (line_list.items[@intCast(p3.x)][@intCast(p3.y)] == '#' and line_list.items[@intCast(p4.x)][@intCast(p4.y)] == '#') square_count += 1;
        }
    }

    return square_count;
}

test "day3 Ex 1" {
    const result = try solve(std.testing.allocator, std.testing.io, "Input/eg/day3-1.txt");
    try std.testing.expectEqual(@as(u64, 1), result);
}
test "day3 Ex 2" {
    const result = try solve(std.testing.allocator, std.testing.io, "Input/eg/day3-2.txt");
    try std.testing.expectEqual(@as(u64, 5), result);
}

test "day3 real" {
    const result = try solve(std.testing.allocator, std.testing.io, "Input/real/day3.txt");
    try std.testing.expectEqual(@as(u64, 1907), result);
}
