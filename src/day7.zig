// p1 Finsished p2 UNFINISHED

const std = @import("std");

const Allocator = std.mem.Allocator;
const PointMap = std.StringHashMapUnmanaged(usize);

const InputErr = error{
    Invalid,
};

pub const RelType = enum {
    unknown,
    point,
    translate,
    between,
};

pub const Point2f32 = struct {
    x: f32 = -1,
    y: f32 = -1,
};

const Relation = struct {
    type: RelType = .unknown,
    a: usize,
    b: usize,
    c: usize,
    coord: Point2f32,
};

const ParseReturn = struct {
    points: PointMap,
    relations: []Relation,
    pointi: usize,

    pub fn deinit(self: *ParseReturn, allocator: Allocator) void {
        self.points.deinit(allocator);
        allocator.free(self.relations);
    }
};

fn parse(allocator: Allocator, input: []const u8) !ParseReturn {
    var points: PointMap = .empty;
    errdefer points.deinit(allocator);

    var relations: std.ArrayList(Relation) = .empty;
    errdefer relations.deinit(allocator);

    var pointi: usize = 0;

    // complicated state machine parsing but if avoids allocation which is nice
    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r"); // Strip trailing '\r' if handling Windows (CRLF) line endings
        var it = std.mem.tokenizeAny(u8, line, " ");
        if (line.len == 0) continue;

        var tokeni: usize = 0;
        var curr_rel: Relation = undefined;

        while (it.next()) |token| : (tokeni += 1) {
            if (tokeni == 0) {
                if (!points.contains(token)) {
                    try points.put(allocator, token, pointi);
                    pointi += 1;
                }
                curr_rel.a = points.get(token).?;
                curr_rel.type = .unknown;
            }

            if (tokeni == 2) {
                if (std.mem.eql(u8, token, "at")) {
                    curr_rel.type = .point;
                } else if (std.mem.eql(u8, token, "between")) {
                    curr_rel.type = .between;
                } else {
                    curr_rel.type = .translate;
                }
            }

            if (tokeni >= 2) {
                switch (curr_rel.type) {
                    .point => {
                        if (tokeni == 3) curr_rel.coord = try parse_coords(token);
                    },
                    .translate => {
                        if (tokeni == 2) curr_rel.coord = try parse_coords(token);
                        if (tokeni == 4) {
                            if (!points.contains(token)) {
                                try points.put(allocator, token, pointi);
                                pointi += 1;
                            }
                            curr_rel.b = points.get(token).?;
                        }
                    },
                    .between => {
                        if (tokeni == 3) {
                            if (!points.contains(token)) {
                                try points.put(allocator, token, pointi);
                                pointi += 1;
                            }
                            curr_rel.b = points.get(token).?;
                        }
                        if (tokeni == 5) {
                            if (!points.contains(token)) {
                                try points.put(allocator, token, pointi);
                                pointi += 1;
                            }
                            curr_rel.c = points.get(token).?;
                        }
                    },
                    .unknown => unreachable,
                }
            }
        }

        if (tokeni == 0) continue;

        switch (curr_rel.type) {
            .point => if (tokeni != 4) return InputErr.Invalid,
            .translate => if (tokeni != 5) return InputErr.Invalid,
            .between => if (tokeni != 6) return InputErr.Invalid,
            .unknown => unreachable,
        }

        try relations.append(allocator, curr_rel);
    }

    return .{ .points = points, .relations = try relations.toOwnedSlice(allocator), .pointi = pointi };
}

fn parse_coords(input: []const u8) !Point2f32 {
    var it = std.mem.tokenizeAny(u8, input, ",");
    var x: f32 = 0;
    var y: f32 = 0;
    var tokeni: usize = 0;
    while (it.next()) |token| : (tokeni += 1) {
        switch (tokeni) {
            0 => x = try std.fmt.parseFloat(f32, token),
            1 => y = try std.fmt.parseFloat(f32, token),
            else => return InputErr.Invalid,
        }
    }
    return .{ .x = x, .y = y };
}

fn make_mat(allocator: Allocator, relations: []const Relation, width: usize) ![][]f32 {
    var mat: std.ArrayList([]f32) = .empty;
    errdefer {
        for (mat.items) |row| {
            allocator.free(row);
        }
        mat.deinit(allocator);
    }

    for (relations) |rel| {
        const row = try allocator.alloc(f32, width);
        errdefer allocator.free(row);
        const row2 = try allocator.alloc(f32, width);
        errdefer allocator.free(row2);

        @memset(row, 0.0);
        @memset(row2, 0.0);

        switch (rel.type) {
            .point => {
                row[rel.a * 2] = 1.0;
                row2[rel.a * 2 + 1] = 1.0;
                row[width - 1] = rel.coord.x;
                row2[width - 1] = rel.coord.y;
            },
            .translate => {
                row[rel.a * 2] = 1.0;
                row[rel.b * 2] = -1.0;
                row2[rel.a * 2 + 1] = 1.0;
                row2[rel.b * 2 + 1] = -1.0;
                row[width - 1] = rel.coord.x;
                row2[width - 1] = rel.coord.y;
            },
            .between => {
                row[rel.a * 2] = 2.0;
                row[rel.b * 2] = -1.0;
                row[rel.c * 2] = -1.0;
                row2[rel.a * 2 + 1] = 2.0;
                row2[rel.b * 2 + 1] = -1.0;
                row2[rel.c * 2 + 1] = -1.0;
            },
            .unknown => unreachable,
        }

        try mat.ensureUnusedCapacity(allocator, 2); // pattern avoids double free if only one append succeds without having to manually track
        mat.appendAssumeCapacity(row);
        mat.appendAssumeCapacity(row2);
    }

    return try mat.toOwnedSlice(allocator);
}

pub fn solve(allocator: Allocator, target: []const u8, input: []const u8) !Point2f32 {
    var parse_vals = try parse(allocator, input);
    defer parse_vals.deinit(allocator);

    const targeti = parse_vals.points.get(target) orelse return error{InvalidTarget}.InvalidTarget;

    const width: usize = (parse_vals.pointi * 2) + 1;

    const mat = try make_mat(allocator, parse_vals.relations, width);
    defer {
        for (mat) |row| {
            allocator.free(row);
        }
        allocator.free(mat);
    }

    rref(f32, mat, 0.001);

    var target_val: Point2f32 = .{ .x = 0, .y = 0 };

    var foundx: bool = false;
    var foundy: bool = false;

    for (mat) |row| {
        if (row[targeti * 2] == 1 and !foundx) {
            if (std.mem.allEqual(f32, row[0 .. targeti * 2], 0) and std.mem.allEqual(f32, row[targeti * 2 + 1 .. width - 1], 0)) {
                target_val.x = row[width - 1];
                foundx = true;
            }
        }
        if (row[targeti * 2 + 1] == 1 and !foundy) {
            if (std.mem.allEqual(f32, row[0 .. targeti * 2 + 1], 0) and std.mem.allEqual(f32, row[targeti * 2 + 2 .. width - 1], 0)) {
                target_val.y = row[width - 1];
                foundy = true;
            }
        }
        if (foundx and foundy) break;
    }

    return target_val;
}

fn printMat(mat: [][]f32) void {
    for (mat) |row| {
        std.debug.print("[ ", .{});
        for (row) |val| {
            std.debug.print("{d:<6} ", .{val});
        }
        std.debug.print("]\n", .{});
    }
}

//yoink (mostyl stole from internet, ive written RREF before did not feel like it again)
pub fn rref(comptime fT: type, matrix: [][]fT, comptime epsilon: fT) void {
    const rows = matrix.len;
    if (rows == 0) return;

    const cols = matrix[0].len;

    var lead: usize = 0;

    for (0..rows) |r| {
        if (lead >= cols) return;

        // Find the best pivot in the current column.
        var pivot_row: usize = r;

        while (lead < cols) {
            pivot_row = r;

            var max_val = @abs(matrix[r][lead]);

            for (r + 1..rows) |i| {
                const val = @abs(matrix[i][lead]);

                if (val > max_val) {
                    max_val = val;
                    pivot_row = i;
                }
            }

            if (max_val > epsilon) break;

            // No valid pivot in this column.
            lead += 1;
        }

        if (lead >= cols) return;

        // Swap pivot row into position.
        if (pivot_row != r) {
            std.mem.swap([]fT, &matrix[pivot_row], &matrix[r]);
        }

        // Normalize pivot row.
        const pivot = matrix[r][lead];

        for (0..cols) |c| {
            matrix[r][c] /= pivot;
        }

        matrix[r][lead] = 1;

        // Eliminate pivot column in every other row.
        for (0..rows) |other_r| {
            if (other_r == r) continue;

            const factor = matrix[other_r][lead];

            if (@abs(factor) <= epsilon) {
                matrix[other_r][lead] = 0;
                continue;
            }

            for (0..cols) |c| {
                matrix[other_r][c] -= factor * matrix[r][c];
            }

            matrix[other_r][lead] = 0;
        }

        lead += 1;
    }
}

test "day7 Ex" {
    try test_day_string(.{ .x = 10185, .y = 13797 }, "SHOVEL",
        \\A is at 10606,13707
        \\B is +17,-161 from A
        \\C is -91,+60 from D
        \\E is at 10379,13888
        \\G is +0,-0 from H
        \\SHOVEL is between F and C
        \\F is at 9960,13817
        \\D is between E and B
    );
}

test "mytest" {
    try test_day_string(.{ .x = 3, .y = 4 }, "A",
        \\M is at 6,7
        \\B is at 9,10
        \\M is between A and B
    );
}

test "day7 real" {
    try test_day_path(.{ .x = 17387, .y = 11625 }, "X", "Input/day7.txt");
}

fn test_day_string(expected: Point2f32, target: []const u8, text: []const u8) !void {
    const result = try solve(std.testing.allocator, target, text);
    try std.testing.expectEqual(expected, result);
}

fn test_day_path(expected: Point2f32, target: []const u8, path: []const u8) !void {
    const allocator = std.testing.allocator;
    const input = try std.Io.Dir.cwd().readFileAlloc(
        std.testing.io,
        path,
        allocator,
        .unlimited,
    );
    defer allocator.free(input);
    const result = try solve(allocator, target, input);
    try std.testing.expectEqual(expected, result);
}
