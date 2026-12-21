// current idea is recursing will make a map that is way to big, will be slow to pathfind for sure.
// generalize to find the quickest paths for each room from each side to other (or if not possible)
// can then use that data to solve the recursed version for each room and get new numbers
// recurse 8 times
//
// i just realized after recurese the rooms have way more that one opening per side so this strategy is cooked
// ^ apparently this just might not matter due to allignment reasons?
//
// current imp is not very efficient with memory allocations

const std = @import("std");

const Allocator = std.mem.Allocator;

const InputErr = error{Invalid};

const Room = struct {
    name: u8,
    paths: RoomPaths,
    next_paths: RoomPaths,
    room_text: [][]u8,
    recurse_text: [][]u8,

    const Self = @This();

    pub fn init(allocator: Allocator, name: u8, size: usize) !Room {
        var rt = try allocator.alloc([]u8, size);
        var lines_rt: usize = 0;
        errdefer {
            for (rt[0..lines_rt]) |line| {
                allocator.free(line);
            }
            allocator.free(rt);
        }
        var ret = try allocator.alloc([]u8, size);
        var lines_ret: usize = 0;
        errdefer {
            for (ret[0..lines_ret]) |line| {
                allocator.free(line);
            }
            allocator.free(ret);
        }

        for (rt) |*slice| {
            slice.* = try allocator.alloc(u8, size);
            lines_rt += 1;
        }
        for (ret) |*slice| {
            slice.* = try allocator.alloc(u8, size);
            lines_ret += 1;
        }

        return .{ .name = name, .paths = .{}, .next_paths = .{}, .room_text = rt, .recurse_text = ret };
    }

    pub fn deinit(self: *const Self, allocator: Allocator) void {
        for (self.recurse_text) |*slice| {
            allocator.free(slice.*);
        }
        allocator.free(self.recurse_text);

        for (self.room_text) |*slice| {
            allocator.free(slice.*);
        }
        allocator.free(self.room_text);
    }
};

const RoomPaths = struct {
    lt: ?u64 = null,
    lr: ?u64 = null,
    lb: ?u64 = null,
    tr: ?u64 = null,
    tb: ?u64 = null,
    rb: ?u64 = null,
};

fn parse(allocator: Allocator, input: []const u8) ![]Room {
    var rooms: std.ArrayList(Room) = .empty;
    errdefer {
        for (rooms.items) |room| {
            room.deinit(allocator);
        }
        rooms.deinit(allocator);
    }

    const Pstate = enum {
        title,
        recurse,
        room,
        transition,
    };
    var parse_state: Pstate = .title;
    const size = try getsize(input);

    var curr_room: Room = undefined;
    var curr_room_initialized: bool = false;
    errdefer if (curr_room_initialized) curr_room.deinit(allocator);
    var linecount: usize = 0;

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r"); // Strip trailing '\r' if handling Windows (CRLF) line endings
        if (line.len == 0) {
            if (linecount != 0) return InputErr.Invalid;
            var eint: usize = @backingInt(parse_state);
            eint = @mod(eint + 1, 4);
            parse_state = @fromBackingInt(@intCast(eint));
            if (parse_state == .transition) {
                try rooms.append(allocator, curr_room);
                curr_room_initialized = false;
            }
            continue;
        }

        switch (parse_state) {
            .title => {
                if (line.len == 9 and std.mem.eql(u8, line[0..4], "Room")) {
                    curr_room = try .init(allocator, line[6], size);
                    curr_room_initialized = true;
                } else return InputErr.Invalid;
            },
            .recurse => {
                if (line.len != size) return InputErr.Invalid;
                @memcpy(curr_room.recurse_text[linecount], line);
                linecount = @mod(linecount + 1, size);
            },
            .room => {
                if (line.len != size) return InputErr.Invalid;
                @memcpy(curr_room.room_text[linecount], line);
                linecount = @mod(linecount + 1, size);
            },
            .transition => {
                return InputErr.Invalid;
            },
        }
    }
    if (curr_room_initialized) {
        try rooms.append(allocator, curr_room);
        curr_room_initialized = false;
    }
    return try rooms.toOwnedSlice(allocator);
}

pub fn getsize(input: []const u8) !usize {
    var first_line: bool = true;

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r"); // Strip trailing '\r' if handling Windows (CRLF) line endings
        if (line.len == 0) continue;
        if (first_line) {
            first_line = false;
            continue;
        }
        return line.len;
    }
    return InputErr.Invalid;
}

fn findallpaths(allocator: Allocator, room: *Room) !void {
    const size = room.room_text[0].len;
    const mid: i32 = @intCast(@divFloor(size, 2));

    const left: [2]i32 = .{ mid, 0 };
    const right: [2]i32 = .{ mid, @intCast(size - 1) };
    const top: [2]i32 = .{ 0, mid };
    const bot: [2]i32 = .{ @intCast(size - 1), mid };

    room.paths.lt = try pathfind(allocator, room.room_text, left, top);
    clearpath(room.room_text);
    room.paths.lr = try pathfind(allocator, room.room_text, left, right);
    clearpath(room.room_text);
    room.paths.lb = try pathfind(allocator, room.room_text, left, bot);
    clearpath(room.room_text);
    room.paths.tr = try pathfind(allocator, room.room_text, top, right);
    clearpath(room.room_text);
    room.paths.tb = try pathfind(allocator, room.room_text, top, bot);
    clearpath(room.room_text);
    room.paths.rb = try pathfind(allocator, room.room_text, right, bot);
    clearpath(room.room_text);
}

fn pathfind(allocator: Allocator, map: [][]u8, start: [2]i32, end: [2]i32) !?u64 {
    var heads: std.Deque([3]i32) = .empty;
    defer heads.deinit(allocator);

    const max = map[0].len - 1;
    const min = 0;

    try heads.pushBack(allocator, .{ start[0], start[1], 0 }); // third is dist traveled
    map[@intCast(start[0])][@intCast(start[1])] = 'O';

    while (heads.popFront()) |curr| {
        for ([_]i32{ curr[0] + 1, curr[0] - 1, curr[0], curr[0] }, [_]i32{ curr[1], curr[1], curr[1] + 1, curr[1] - 1 }) |i, j| {
            if (i > max or i < min or j > max or j < min) continue;
            if (i == end[0] and j == end[1]) return @intCast(curr[2] + 1);
            if (map[@intCast(i)][@intCast(j)] == '.') {
                map[@intCast(i)][@intCast(j)] = 'O';
                try heads.pushBack(allocator, .{ i, j, curr[2] + 1 });
            }
        }
    }
    return null;
}

fn clearpath(map: [][]u8) void {
    for (map) |slice| {
        for (slice) |*char| {
            if (char.* == 'O') char.* = '.';
        }
    }
}

fn getroomPtr(rooms: []Room, name: u8) *Room {
    for (rooms) |*room| {
        if (room.name == name) return room;
    }
}

const Node = struct {
    dist: u32 = std.math.maxInt(u32),
    connect_left: ?NodeConnection = null,
    connect_right: ?NodeConnection = null,
    connect_top: ?NodeConnection = null,
    connect_bot: ?NodeConnection = null,
};

const NodeConnection = struct {
    node: *Node,
    cost: u32,
};

fn find_node_paths(allocator: Allocator, rooms: []Room, room: *Room) !void {
    const size = room.room_text[0].len;
    const mid: usize = @intCast(@divFloor(size, 2));

    const left: [2]usize = .{ mid, 0 };
    const right: [2]usize = .{ mid, @intCast(size - 1) };
    const top: [2]usize = .{ 0, mid };
    const bot: [2]usize = .{ @intCast(size - 1), mid };

    const leftNode: *Node = undefined;
    const rightNode: *Node = undefined;
    const topNode: *Node = undefined;
    const botNode: *Node = undefined;

    const nodes: []Node = try allocator.alloc(Node, size * size * 4);
    nodes = @splat(.{});
    defer nodes.deinit(allocator);

    for (room.recurse_text, 0..) |slice, i| {
        for (slice, 0..) |room_name, j| {
            const list_loc: usize = (i * size + j) * 4;
            const recurse_room = getroomPtr(rooms, room_name);
            for (0..4) |_| try nodes.append(.{});
            const currLeftNode = &nodes[list_loc];
            const currRightNode = &nodes[list_loc + 1];
            const currTopNode = &nodes[list_loc + 2];
            const currBotNode = &nodes[list_loc + 3];

            if (recurse_room.paths.lt) |cost| {
                currLeftNode.connect_bot.? = .{ .node = currTopNode, .cost = cost };
                currTopNode.connect_bot.? = .{ .node = currLeftNode, .cost = cost };
            }
            if (recurse_room.paths.lr) |cost| {
                currLeftNode.connect_bot.? = .{ .node = currRightNode, .cost = cost };
                currRightNode.connect_bot.? = .{ .node = currLeftNode, .cost = cost };
            }
            if (recurse_room.paths.lb) |cost| {
                currLeftNode.connect_bot.? = .{ .node = currBotNode, .cost = cost };
                currBotNode.connect_bot.? = .{ .node = currLeftNode, .cost = cost };
            }
            if (recurse_room.paths.tr) |cost| {
                currTopNode.connect_bot.? = .{ .node = currRightNode, .cost = cost };
                currRightNode.connect_bot.? = .{ .node = currTopNode, .cost = cost };
            }
            if (recurse_room.paths.tb) |cost| {
                currTopNode.connect_bot.? = .{ .node = currBotNode, .cost = cost };
                currBotNode.connect_bot.? = .{ .node = currTopNode, .cost = cost };
            }
            if (recurse_room.paths.rb) |cost| {
                currRightNode.connect_bot.? = .{ .node = currBotNode, .cost = cost };
                currBotNode.connect_bot.? = .{ .node = currRightNode, .cost = cost };
            }
        }
    }

    room.next_paths.lt = try pathfind_nodes(allocator, room.recurse_text, nodes, left, top);
    room.next_paths.lr = try pathfind_nodes(allocator, room.recurse_text, nodes, left, right); //we are redooing a lot of work here for no reason pls fixy
    room.next_paths.lb = try pathfind_nodes(allocator, room.recurse_text, nodes, left, bot);
    cleardistMat(distMat);
    room.next_paths.tr = try pathfind_nodes(allocator, room.recurse_text, nodes, top, right);
    room.next_paths.tb = try pathfind_nodes(allocator, room.recurse_text, nodes, top, bot);
    cleardistMat(distMat);
    room.next_paths.rb = try pathfind_nodes(allocator, room.recurse_text, nodes, right, bot);
}

fn cleardistMat(distMat: [][]Node) void {
    for (distMat) |line| {
        for (line) |*node| {
            node.connected_l = std.math.maxInt(u32);
        }
    }
}

// working on this, need to refactor a bit with a node type methinks (instead of matrix based just pointers between nodes) if node holds 4 distances (from each side) you could walk the nodes once from each side
fn pathfind_nodes(allocator: Allocator, nodes: [][]Node, start: [2]i32, end: [2]i32) !?u64 {
    var heads: std.Deque([3]i32) = .empty;
    defer heads.deinit(allocator);

    const max = nodes[0].len - 1;
    const min = 0;

    try heads.pushBack(allocator, .{ start[0], start[1], 0 }); // third is dist traveled
    nodes[@intCast(start[0])][@intCast(start[1])] = 'O';

    while (heads.popFront()) |curr| {
        for ([_]i32{ curr[0] + 1, curr[0] - 1, curr[0], curr[0] }, [_]i32{ curr[1], curr[1], curr[1] + 1, curr[1] - 1 }) |i, j| {
            if (i > max or i < min or j > max or j < min) continue;
            if (i == end[0] and j == end[1]) return @intCast(curr[2] + 1);
            if (distMat[@intCast(i)][@intCast(j)] > curr[2] + 1) {
                distMat[@intCast(i)][@intCast(j)] = curr[2] + 1;
                try heads.pushBack(allocator, .{ i, j, curr[2] + 1 });
            }
        }
    }

    if (distMat[@intCast(end[0])][@intCast(end[1])] == std.math.maxInt(u32)) {
        return null;
    } else return distMat[@intCast(end[0])][@intCast(end[1])];
}

pub fn solve(allocator: Allocator, input: []const u8) !u64 {
    const rooms = try parse(allocator, input);
    defer {
        for (rooms) |room| {
            room.deinit(allocator);
        }
        allocator.free(rooms);
    }

    for (rooms) |*room| {
        try findallpaths(allocator, room);
        std.debug.print("{any}\n", .{room.paths});
    }

    return 0;
}

test "day12 Ex" {
    try test_day_string(0,
        \\Room "T":
        \\
        \\92tt9
        \\2929t
        \\TTt2T
        \\ttt29
        \\99t9t
        \\
        \\##.##
        \\##..#
        \\..#..
        \\#...#
        \\##.##
        \\
        \\
        \\Room "t":
        \\
        \\t9tt9
        \\9t2tt
        \\t9t9t
        \\tt22t
        \\9tt29
        \\
        \\##.##
        \\##..#
        \\..#..
        \\#..##
        \\##.##
        \\
        \\
        \\Room "9":
        \\
        \\92229
        \\ttt9t
        \\t2ttt
        \\t9t29
        \\9tt9t
        \\
        \\##.##
        \\###.#
        \\..#..
        \\#.###
        \\##.##
        \\
        \\
        \\Room "2":
        \\
        \\92299
        \\222t2
        \\222t2
        \\9t222
        \\29229
        \\
        \\##.##
        \\#..##
        \\..#..
        \\##..#
        \\##.##
    );
}

// test "day12 real" {
//     try test_day_path(0, "Input/day12.txt");
// }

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
