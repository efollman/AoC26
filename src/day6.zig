const std = @import("std");

const InputErr = error{
    InvalidInput,
    TooManyNeighbors,
    TooManyCorners,
};

const Light = struct {
    rx: i32 = -1,
    ry: i32 = -1,
    len: u32 = 0,
    neighbors: [4]u32 = .{ 0, 0, 0, 0 },
};

const Lights = std.AutoHashMap(u32, Light);

fn parse_lights(allocator: std.mem.Allocator, input: []const u8) !Lights {
    var lights: Lights = .init(allocator);
    errdefer lights.deinit();

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r"); // Strip trailing '\r' if handling Windows (CRLF) line endings

        var it = std.mem.tokenizeAny(u8, line, "-,"); // very convenient itterator I like it

        const first_token = it.next();
        if (first_token == null) return InputErr.InvalidInput;
        const id = try std.fmt.parseInt(u32, first_token.?, 10);

        var light: Light = .{};
        while (it.next()) |token| {
            const neighbor = try std.fmt.parseInt(u32, token, 10);
            if (light.len == 4) return InputErr.TooManyNeighbors;
            light.neighbors[light.len] = neighbor;
            light.len += 1;
        }

        try lights.put(id, light);

        for (light.neighbors[0..light.len]) |neighbor_id| {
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
        outer: for (light.neighbors[0..light.len]) |neighbor_id| {
            if (!lights.contains(neighbor_id)) try lights.put(neighbor_id, Light{});

            var neighbor = lights.getPtr(neighbor_id).?; //line above gaurantees it exists

            for (neighbor.neighbors[0..neighbor.len]) |neighbor_2| {
                if (neighbor_2 == id) continue :outer;
            }

            if (neighbor.len == 4) return InputErr.TooManyNeighbors;
            neighbor.neighbors[neighbor.len] = id;
            neighbor.len += 1;
        }
    }
}

fn coord_mapper(allocator: std.mem.Allocator, lights: *Lights) ![2]i32 {
    var corner_id: u32 = 0;

    var it = lights.iterator();
    while (it.next()) |entry| {
        const id = entry.key_ptr.*;
        const light = entry.value_ptr;
        if (light.len <= 2) {
            corner_id = id;
            break;
        }
    }

    var corner_light = lights.getPtr(corner_id).?;
    corner_light.rx = 0;
    corner_light.ry = 0;

    //gotta pick a direction somehow
    var corner_neighbor_1 = lights.getPtr(corner_light.neighbors[0]).?;
    corner_neighbor_1.rx = 1;
    corner_neighbor_1.ry = 0;
    var corner_neighbor_2 = lights.getPtr(corner_light.neighbors[1]).?;
    corner_neighbor_2.rx = 0;
    corner_neighbor_2.ry = 1;

    var light_queue: std.Deque(u32) = .empty;
    defer light_queue.deinit(allocator);
    try light_queue.pushBackSlice(allocator, corner_light.neighbors[0..2]);

    var global_max_x: i32 = 0;
    var global_max_y: i32 = 0;

    while (light_queue.len > 0) {
        const light_id = light_queue.popFront().?;
        const light = lights.getPtr(light_id).?;

        for (light.neighbors[0..light.len]) |neighbor_id| {
            var neighbor = lights.getPtr(neighbor_id).?;
            if (neighbor.rx == -1 and neighbor.ry == -1) {
                try light_queue.pushBack(allocator, neighbor_id);
                var max_x: i32 = 0;
                var max_y: i32 = 0;
                for (neighbor.neighbors[0..neighbor.len]) |nn_id| {
                    const nn = lights.getPtr(nn_id).?;
                    max_x = @max(max_x, nn.rx);
                    max_y = @max(max_y, nn.ry);
                }
                if (neighbor.len < 4) {
                    if (max_x == 0) max_y += 1;
                    if (max_y == 0) max_x += 1;
                }

                neighbor.rx = max_x;
                neighbor.ry = max_y;

                global_max_x = @max(global_max_x, max_x);
                global_max_y = @max(global_max_y, max_y);
            }
        }
    }

    return .{ global_max_x, global_max_y };
}

// technically we would need p2 if things lined up the right way but i dont wanna
pub fn solve(allocator: std.mem.Allocator, input: []const u8, p1: [2]i32, p2: [2]i32, target: u32) ![2]i32 {
    var lights: Lights = try parse_lights(allocator, input);
    defer lights.deinit();

    try link_lights(&lights);

    const maxes = try coord_mapper(allocator, &lights);
    const maxx = maxes[0];
    const maxy = maxes[1];

    const light1 = lights.getPtr(1).?;
    const light2 = lights.getPtr(2).?;

    var light1x = light1.rx;
    var light1y = light1.ry;
    var light2x = light2.rx;
    var light2y = light2.ry;

    var diffx: i32 = light1x - light2x;
    var diffy: i32 = light1y - light2y;

    const indiffx: i32 = p1[0] - p2[0];
    const indiffy: i32 = p1[1] - p2[1];

    var swapxy = false;
    if (@abs(diffx) == @abs(indiffx)) {
        std.debug.assert(@abs(diffy) == @abs(indiffy));
    } else {
        swapxy = true;
        std.mem.swap(i32, &diffx, &diffy);
        std.mem.swap(i32, &light1x, &light1y);
        std.mem.swap(i32, &light2x, &light2y);
        std.debug.assert(@abs(diffx) == @abs(indiffx));
        std.debug.assert(@abs(diffy) == @abs(indiffy));
    }

    var flipx = false;
    var flipy = false;

    if (diffx + indiffx == 0) flipx = true;
    if (diffy + indiffy == 0) flipy = true;

    if (flipx) light1x = maxx - light1x;
    if (flipy) light1y = maxy - light1y;

    const translatex = p1[0] - light1x;
    const translatey = p1[1] - light1y;

    const goal = lights.getPtr(target).?;
    var goalx = goal.rx;
    var goaly = goal.ry;

    if (swapxy) std.mem.swap(i32, &goalx, &goaly);

    if (flipx) goalx = maxx - goalx;
    if (flipy) goaly = maxy - goaly;

    goalx += translatex;
    goaly += translatey;

    return .{ goalx, goaly };
}

test "day6 Ex" {
    try test_day_string(.{ 12, 22 },
        \\7-8
        \\6-9,8
        \\1-4,6
        \\5-7,6,2
        \\9-2,4
        \\3-1
        \\8-3
    , .{ 11, 20 }, .{ 10, 22 }, 7);
}

test "day6 real" {
    try test_day_path(.{ 43, 36 }, "Input/day6.txt", .{ 47, 30 }, .{ 29, 59 }, 2026);
}

fn test_day_string(expected: [2]i32, text: []const u8, p1: [2]i32, p2: [2]i32, target: u32) !void {
    const result = try solve(std.testing.allocator, text, p1, p2, target);
    try std.testing.expectEqual(expected, result);
}

fn test_day_path(expected: [2]i32, path: []const u8, p1: [2]i32, p2: [2]i32, target: u32) !void {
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
