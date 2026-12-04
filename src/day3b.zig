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

pub fn solve(allocator: std.mem.Allocator, list_of_lines: []const []const u8) !u64 {
    var point_list: std.ArrayList(Point) = .empty; //prealloc 1516?
    defer point_list.deinit(allocator);

    for (list_of_lines, 0..) |line, i| {
        for (line, 0..) |c, j| {
            if (c == '#') {
                try point_list.append(allocator, Point{ .x = @intCast(i), .y = @intCast(j) });
            }
        }
    }

    if (list_of_lines.len == 0) return 0; //need this to prevent panic next line if no lines were loaded
    const max_x: i64 = @intCast(list_of_lines[0].len - 1);
    const max_y: i64 = @intCast(list_of_lines.len - 1);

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

            if (list_of_lines[@intCast(p3.x)][@intCast(p3.y)] == '#' and list_of_lines[@intCast(p4.x)][@intCast(p4.y)] == '#') square_count += 1;
        }
    }

    return square_count;
}

test "day3 Ex 1" {
    try test_day_string(1,
        \\....#..
        \\.......
        \\#......
        \\.......
        \\......#
        \\.......
        \\..#....
    );
}
test "day3 Ex 2" {
    try test_day_string(5,
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    );
}

test "day3 real" {
    try test_day_path(1907, "Input/day3.txt");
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
