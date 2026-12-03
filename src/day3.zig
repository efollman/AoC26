const std = @import("std");
const my = @import("my_tools.zig");

const Point = struct {
    x: i64,
    y: i64,

    pub fn eql(self: Point, other: Point) bool {
        return self.x == other.x and self.y == other.y;
    }
};

//bit slower than id like
pub fn solve(allocator: std.mem.Allocator, io: std.Io, path: []const u8) !u64 {
    const lol = try my.easy_reader(allocator, io, 256, path);
    defer {
        for (lol) |l| {
            allocator.free(l);
        }
        allocator.free(lol);
    }

    var point_list: std.ArrayList(Point) = .empty;
    defer point_list.deinit(allocator);

    for (lol, 0..) |line, i| {
        for (line, 0..) |c, j| {
            if (c == '#') {
                try point_list.append(allocator, Point{ .x = @intCast(i), .y = @intCast(j) });
            }
        }
    }

    var square_count: u64 = 0;
    for (point_list.items) |p1| {
        for (point_list.items) |p2| {
            if (!(p2.x > p1.x and p2.y >= p1.y)) continue;
            for (point_list.items) |p3| {
                const xchange: i64 = p2.x - p1.x;
                const ychange: i64 = p2.y - p1.y;
                const e_p3: Point = .{ .x = p2.x - ychange, .y = p2.y + xchange };
                if (!p3.eql(e_p3)) continue;
                for (point_list.items) |p4| {
                    const e_p4: Point = .{ .x = e_p3.x - xchange, .y = e_p3.y - ychange };
                    if (p4.eql(e_p4)) {
                        square_count += 1;
                    }
                }
            }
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
