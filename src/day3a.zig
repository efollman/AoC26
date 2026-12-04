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

pub fn solve(allocator: std.mem.Allocator, input: []const u8) !u64 {
    var point_list: std.ArrayList(Point) = .empty; //prealloc 1516?
    defer point_list.deinit(allocator);
    var list_of_lines: std.ArrayList([]const u8) = .empty;
    defer list_of_lines.deinit(allocator);

    var lines = std.mem.splitScalar(u8, input, '\n');

    var line_n: usize = 0;
    while (lines.next()) |raw_line| : (line_n += 1) {
        // Strip trailing '\r' if handling Windows (CRLF) line endings
        const line = std.mem.trimEnd(u8, raw_line, "\r");
        try list_of_lines.append(allocator, line);
        for (line, 0..) |c, j| {
            if (c == '#') {
                try point_list.append(allocator, Point{ .x = @intCast(line_n), .y = @intCast(j) });
            }
        }
    }

    if (list_of_lines.items.len == 0) return 0; //need this to prevent panic next line if no lines were loaded
    const max_x: i64 = @intCast(list_of_lines.items[0].len - 1);
    const max_y: i64 = @intCast(list_of_lines.items.len - 1);

    var square_count: u64 = 0;
    for (point_list.items, 0..) |p1, i| {
        for (point_list.items[i + 1 ..]) |p2| {
            if (!(p2.x == p1.x and p2.y >= p1.y)) continue;

            const side_length: i64 = p2.y - p1.y;

            const p3: Point = .{ .x = p2.x + side_length, .y = p2.y };
            if (!p3.is_valid(max_x, max_y)) continue;
            const p4: Point = .{ .x = p3.x, .y = p1.y };
            if (!p4.is_valid(max_x, max_y)) continue;

            if (list_of_lines.items[@intCast(p3.x)][@intCast(p3.y)] == '#' and list_of_lines.items[@intCast(p4.x)][@intCast(p4.y)] == '#') square_count += 1;
        }
    }

    return square_count;
}

test "day3 Ex 1" {
    try test_day_string(1,
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    );
}
test "day3 Ex 2" {
    try test_day_string(2,
        \\#...#..
        \\.......
        \\..#...#
        \\.......
        \\#...#..
        \\.......
        \\..#...#
    );
}
test "day3 Ex 3" {
    try test_day_string(2,
        \\.##..
        \\.##.#
        \\.....
        \\#.##.
        \\..##.
    );
}
test "day3 Ex 4" {
    try test_day_string(30,
        \\#####
        \\#####
        \\#####
        \\#####
        \\#####
    );
}

test "day3 real" {
    try test_day_path(371, "Input/day3.txt");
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
