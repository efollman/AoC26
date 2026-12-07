const std = @import("std");

const Allocator = std.mem.Allocator;
const InstMap = std.StringHashMap(Instruction);

const InputErr = error{
    Invalid,
};

const MapErr = error{
    ReferenceMissing,
};

pub const Point2i32 = struct {
    x: i32 = -1,
    y: i32 = -1,

    const Self = @This();

    pub fn translate(self: Self, other: Self) Self {
        return .{
            .x = self.x + other.x,
            .y = self.y + other.y,
        };
    }

    fn between(self: Self, other: Self) Self {
        return .{ //could overflow with big points
            .x = @divTrunc(self.x + other.x,2),
            .y = @divTrunc(self.y + other.y,2),
        };
    }

};


const Instruction = struct {
    coords: ?Point2i32 = null,
    type: InstructionType,
    offset: ?Point2i32 = null,
    refA: ?*Instruction = null,
    refB: ?*Instruction = null,
};

const InstructionType = enum {
    point,
    translate,
    between,
};

fn parse_instructions(allocator: Allocator, input: []const u8) !InstMap {
    var instructions: InstMap = .init(allocator);
    errdefer instructions.deinit();

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r"); // Strip trailing '\r' if handling Windows (CRLF) line endings
        var it = std.mem.tokenizeAny(u8, line, " ");

        const first_token = it.next() orelse continue;

        try instructions.put(first_token,.{.type = .point});

    }

    return instructions;
}

fn link_instructions(map: *InstMap, input: []const u8) !void {

    // complicated state machine parsing but if avoids allocation which is nice
    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r"); // Strip trailing '\r' if handling Windows (CRLF) line endings
        var it = std.mem.tokenizeAny(u8, line, " ");

        var tokeni: usize = 0;

        var curr_instruction: *Instruction = undefined;

        while(it.next()) |token| : (tokeni += 1) {
            if (tokeni == 0) curr_instruction = map.getPtr(token).?;

            if (tokeni == 2) {
                if (std.mem.eql(u8,token,"at")) {
                    curr_instruction.type = .point;
                } else if (std.mem.eql(u8,token,"between")) {
                    curr_instruction.type = .between;
                } else {
                    curr_instruction.type = .translate;
                }
            }

            if (tokeni >= 2) {
                switch (curr_instruction.type) {
                    .point => if (tokeni == 3) {curr_instruction.coords = try parse_coords(token);},
                    .translate => {
                        if (tokeni == 2) curr_instruction.offset = try parse_coords(token);
                        if (tokeni == 4) curr_instruction.refA = map.getPtr(token);
                    },
                    .between => {
                        if (tokeni == 3) curr_instruction.refA = map.getPtr(token);
                        if (tokeni == 5) curr_instruction.refB = map.getPtr(token);
                    },
                }
            }
        }

        if (tokeni == 0) continue;

        switch (curr_instruction.type) {
            .point => if (tokeni != 4) return InputErr.Invalid,
            .translate => if (tokeni != 5) return InputErr.Invalid,
            .between => if (tokeni != 6) return InputErr.Invalid,
        }
    }
}

fn parse_coords(input: []const u8) !Point2i32 {
    var it = std.mem.tokenizeAny(u8, input, ",");
    var x: i32 = 0;
    var y: i32 = 0;
    var tokeni: usize = 0;
    while(it.next()) |token| : (tokeni += 1) {
        switch (tokeni) {
            0 => x = try std.fmt.parseInt(i32, token, 10),
            1 => y = try std.fmt.parseInt(i32, token, 10),
            else => return InputErr.Invalid
        }
    }
    return .{.x = x, .y = y};
}

fn resolve(map: *InstMap, instruction: *Instruction) !Point2i32 {
    if (instruction.coords) |coords| return coords;

    switch (instruction.type) {
        .point => unreachable,
        .translate => {
            const p = try resolve(map,instruction.refA orelse return MapErr.ReferenceMissing);
            instruction.coords = p.translate(instruction.offset.?);
            return instruction.coords.?;
        },
        .between => {
            const p1 = try resolve(map,instruction.refA orelse return MapErr.ReferenceMissing);
            const p2 = try resolve(map,instruction.refB orelse return MapErr.ReferenceMissing);
            instruction.coords = p1.between(p2);
            return instruction.coords.?;
        },
    }

    unreachable;
}



pub fn solve(allocator: Allocator, input: []const u8) !Point2i32 {

    var instructions = try parse_instructions(allocator, input);
    defer instructions.deinit();

    try link_instructions(&instructions,input);

    const shovelptr = instructions.getPtr("SHOVEL") orelse return InputErr.Invalid;

    const point = try resolve(&instructions,shovelptr);

    return point;
}

test "day7 Ex" {
    try test_day_string(.{.x = 10185, .y = 13797},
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

test "day7 real" {
    try test_day_path(.{.x = 10364,.y = 15127}, "Input/day7.txt");
}

fn test_day_string(expected: Point2i32, text: []const u8) !void {
    const result = try solve(std.testing.allocator, text);
    try std.testing.expectEqual(expected, result);
}

fn test_day_path(expected: Point2i32, path: []const u8) !void {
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
