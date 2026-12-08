const std = @import("std");

const InputErr = error{
    InvalidInput,
};

const LIGHT_NEIGHBORS_MAX = 4;

pub const Point2i32 = struct {
    x: i32 = -1,
    y: i32 = -1,

    const Self = @This();

    pub fn translate(self: *Self, other: Self) void {
        self.x += other.x;
        self.y += other.y;
    }

    pub fn difference(self: *const Self, other: Self) Self {
        return Self{ .x = self.x - other.x, .y = self.y - other.y };
    }

    pub fn keepMax(self: *Self, other: Self) void {
        self.x = @max(self.x, other.x);
        self.y = @max(self.y, other.y);
    }

    pub fn swap(self: *Self) void {
        std.mem.swap(i32, &self.x, &self.y);
    }

    pub fn flipx(self: *Self, max: Self) void {
        self.x = max.x - self.x;
    }

    pub fn flipy(self: *Self, max: Self) void {
        self.y = max.y - self.y;
    }
};

const Light = struct {
    neighbor_ids_array: [LIGHT_NEIGHBORS_MAX]u32 = .{ 0, 0, 0, 0 },
    len: u32 = 0,
    coords: Point2i32 = .{},

    const Self = @This();

    pub fn append(self: *Self, id: u32) error{Overflow}!void {
        if (self.len >= LIGHT_NEIGHBORS_MAX) return error.Overflow;
        self.neighbor_ids_array[self.len] = id;
        self.len += 1;
    }

    pub fn contains(self: *const Self, id: u32) bool {
        for (self.neighbor_ids()) |n_id| {
            if (id == n_id) return true;
        }
        return false;
    }

    pub fn neighbor_ids(self: *const Self) []const u32 {
        return self.neighbor_ids_array[0..self.len];
    }

    pub fn isCorner(self: *const Self) bool {
        return (self.len == 2);
    }

    pub fn isEdge(self: *const Self) bool {
        return (self.len == 3);
    }

    pub fn isEdgeorCorner(self: *const Self) bool {
        return (self.len < 4);
    }
};

const Lights = std.AutoHashMap(u32, Light);

fn parse_lights(allocator: std.mem.Allocator, input: []const u8) !Lights {
    var lights: Lights = .init(allocator);
    errdefer lights.deinit();

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r"); // Strip trailing '\r' if handling Windows (CRLF) line endings
        if (line.len == 0) continue;

        var it = std.mem.tokenizeAny(u8, line, "-,"); // very convenient itterator I like it

        const first_token = it.next();
        if (first_token == null) return InputErr.InvalidInput;
        const id = try std.fmt.parseInt(u32, first_token.?, 10);

        var light: Light = .{};
        while (it.next()) |token| {
            const neighbor = try std.fmt.parseInt(u32, token, 10);
            try light.append(neighbor);
        }

        try lights.put(id, light);

        for (light.neighbor_ids()) |neighbor_id| {
            if (!lights.contains(neighbor_id)) try lights.put(neighbor_id, Light{});
        }
    }

    return lights;
}

// could maybe do this at parse time to avoid itterating through whole thing again
fn link_lights(lights: *Lights) !void {
    var it = lights.iterator();
    while (it.next()) |entry| {
        const id = entry.key_ptr.*;
        const light = entry.value_ptr;
        for (light.neighbor_ids()) |neighbor_id| {
            if (!lights.contains(neighbor_id)) try lights.put(neighbor_id, Light{});

            var neighbor = lights.getPtr(neighbor_id).?; //line above gaurantees it exists

            if (neighbor.contains(id)) continue;

            try neighbor.append(id);
        }
    }
}

fn coord_mapper(allocator: std.mem.Allocator, lights: *Lights) !Point2i32 {
    var corner_light: *Light = undefined;

    var it = lights.iterator();
    while (it.next()) |entry| {
        const light = entry.value_ptr;
        if (light.isCorner()) {
            corner_light = light;
            break;
        }
    }

    corner_light.coords = .{ .x = 0, .y = 0 };

    //gotta pick a direction somehow
    var corner_neighbor_1 = lights.getPtr(corner_light.neighbor_ids()[0]).?;
    corner_neighbor_1.coords = .{ .x = 1, .y = 0 };
    var corner_neighbor_2 = lights.getPtr(corner_light.neighbor_ids()[1]).?;
    corner_neighbor_2.coords = .{ .x = 0, .y = 1 };

    var light_queue: std.Deque(u32) = .empty;
    defer light_queue.deinit(allocator);
    try light_queue.pushBackSlice(allocator, corner_light.neighbor_ids());

    var global_max: Point2i32 = .{ .x = 0, .y = 0 };

    while (light_queue.popFront()) |light_id| {
        const light = lights.getPtr(light_id).?;
        for (light.neighbor_ids()) |neighbor_id| {
            var neighbor = lights.getPtr(neighbor_id).?;
            if (std.meta.eql(neighbor.coords, Point2i32{ .x = -1, .y = -1 })) {
                try light_queue.pushBack(allocator, neighbor_id);

                var max: Point2i32 = .{ .x = 0, .y = 0 };

                for (neighbor.neighbor_ids()) |nn_id| {
                    const nn = lights.getPtr(nn_id).?;
                    max.keepMax(nn.coords);
                }

                if (neighbor.isEdgeorCorner()) {
                    if (max.x == 0) max.y += 1;
                    if (max.y == 0) max.x += 1;
                }

                neighbor.coords = max;

                global_max.keepMax(max);
            }
        }
    }

    return global_max;
}

// technically we would need p3 if things lined up the right way but i dont wanna
pub fn solve(allocator: std.mem.Allocator, input: []const u8, p1: Point2i32, p2: Point2i32, target: u32) !Point2i32 {
    var lights: Lights = try parse_lights(allocator, input);
    defer lights.deinit();

    try link_lights(&lights);

    const maxes = try coord_mapper(allocator, &lights);

    var light1p = lights.getPtr(1).?.*.coords;
    var light2p = lights.getPtr(2).?.*.coords;

    var diff: Point2i32 = light1p.difference(light2p);

    const indiff: Point2i32 = p1.difference(p2);

    var swapxy = false;
    if (@abs(diff.x) == @abs(indiff.x)) {
        std.debug.assert(@abs(diff.y) == @abs(indiff.y));
    } else {
        swapxy = true;
        diff.swap();
        light1p.swap();
        light2p.swap();
        std.debug.assert(@abs(diff.x) == @abs(indiff.x));
        std.debug.assert(@abs(diff.y) == @abs(indiff.y));
    }

    var flipx = false;
    var flipy = false;

    if (diff.x + indiff.x == 0) flipx = true;
    if (diff.y + indiff.y == 0) flipy = true;

    if (flipx) light1p.flipx(maxes);
    if (flipy) light1p.flipy(maxes);

    const translate_ammount: Point2i32 = p1.difference(light1p);

    var goal = lights.getPtr(target).?.*.coords;

    if (swapxy) goal.swap();

    if (flipx) goal.flipx(maxes);
    if (flipy) goal.flipy(maxes);

    goal.translate(translate_ammount);

    return goal;
}

test "day6 Ex" {
    try test_day_string(.{ .x = 12, .y = 22 },
        \\7-8
        \\6-9,8
        \\1-4,6
        \\5-7,6,2
        \\9-2,4
        \\3-1
        \\8-3
    , .{ .x = 11, .y = 20 }, .{ .x = 10, .y = 22 }, 7);
}

test "day6 real" {
    try test_day_path(.{ .x = 43, .y = 36 }, "Input/day6.txt", .{ .x = 47, .y = 30 }, .{ .x = 29, .y = 59 }, 2026);
}

fn test_day_string(expected: Point2i32, text: []const u8, p1: Point2i32, p2: Point2i32, target: u32) !void {
    const result = try solve(std.testing.allocator, text, p1, p2, target);
    try std.testing.expectEqual(expected, result);
}

fn test_day_path(expected: Point2i32, path: []const u8, p1: Point2i32, p2: Point2i32, target: u32) !void {
    const allocator = std.testing.allocator;
    const input = try std.Io.Dir.cwd().readFileAlloc(
        std.testing.io,
        path,
        allocator,
        .unlimited,
    );
    defer allocator.free(input);
    const result = try solve(allocator, input, p1, p2, target);
    try std.testing.expectEqual(expected, result);
}
