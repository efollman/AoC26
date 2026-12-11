// p1 Finsished p2 UNFINISHED

const std = @import("std");

const Allocator = std.mem.Allocator;
const PointMap = std.StringHashMap(*MapPoint);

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

    pub fn between(self: Self, other: Self) Self {
        return .{ //could overflow with big points
            .x = @divTrunc(self.x + other.x, 2),
            .y = @divTrunc(self.y + other.y, 2),
        };
    }

    pub fn translateBack(self: Self, other: Self) Self {
        return .{
            .x = self.x + other.x,
            .y = self.y + other.y,
        };
    }

    pub fn betweenMidOut(self: Self, other: Self) Self {
        return .{ //could overflow with big points
            .x = self.x + (other.x - self.x),
            .y = self.y + (other.y - self.y),
        };
    }
};

const MapPoint = struct {
    coords: ?Point2i32 = null,
    relations: std.ArrayList(Relation),
};

const Relation = union(enum) {
    translate: Translate,
    between: Between,
};

const Between = struct {
    middle: *MapPoint,
    A: *MapPoint,
    B: *MapPoint,

    const Self = @This();
    pub fn resolve(self: Self) bool {
        _ = self;
        //check how many points available solve if can
        // return true if can be solved or was already
        // add same for Translate, will need point funcs from before
    }
};

const Translate = struct {
    to: *MapPoint,
    from: *MapPoint,
};

// fn parse_instructions(allocator: Allocator, input: []const u8) !InstMap {
//     var instructions: InstMap = .init(allocator);
//     errdefer instructions.deinit();
//
//     // complicated state machine parsing but if avoids allocation which is nice
//     var lines = std.mem.splitScalar(u8, input, '\n');
//     while (lines.next()) |raw_line| {
//         const line = std.mem.trimEnd(u8, raw_line, "\r"); // Strip trailing '\r' if handling Windows (CRLF) line endings
//         var it = std.mem.tokenizeAny(u8, line, " ");
// if (line.len == 0) continue;
//
//         var tokeni: usize = 0;
//
//         var curr_instruction: *Instruction = undefined;
//
//         while (it.next()) |token| : (tokeni += 1) {
//             if (tokeni == 0) {
//                 if (!instructions.contains(token)) {
//                     const instruction = try allocator.create(Instruction);
//                     instruction.* = .{};
//                     try instructions.put(token, instruction);
//                 }
//                 curr_instruction = instructions.get(token).?;
//                 curr_instruction.type = .unknown;
//             }
//
//             if (tokeni == 2) {
//                 if (std.mem.eql(u8, token, "at")) {
//                     curr_instruction.type = .point;
//                 } else if (std.mem.eql(u8, token, "between")) {
//                     curr_instruction.type = .between;
//                 } else {
//                     curr_instruction.type = .translate;
//                 }
//             }
//
//             if (tokeni >= 2) {
//                 switch (curr_instruction.type) {
//                     .point => if (tokeni == 3) {
//                         curr_instruction.coords = try parse_coords(token);
//                     },
//                     .translate => {
//                         if (tokeni == 2) curr_instruction.offset = try parse_coords(token);
//                         if (tokeni == 4) {
//                             if (!instructions.contains(token)) {
//                                 const instruction = try allocator.create(Instruction);
//                                 instruction.* = .{};
//                                 try instructions.put(token, instruction);
//                             }
//                             var refA = instructions.get(token).?;
//                             refA.caller = curr_instruction;
//                             curr_instruction.refA = refA;
//                         }
//                     },
//                     .between => {
//                         if (tokeni == 3) {
//                             if (!instructions.contains(token)) {
//                                 const instruction = try allocator.create(Instruction);
//                                 instruction.* = .{};
//                                 try instructions.put(token, instruction);
//                             }
//                             var refA = instructions.get(token).?;
//                             refA.caller = curr_instruction;
//                             curr_instruction.refA = refA;
//                         }
//                         if (tokeni == 5) {
//                             if (!instructions.contains(token)) {
//                                 const instruction = try allocator.create(Instruction);
//                                 instruction.* = .{};
//                                 try instructions.put(token, instruction);
//                             }
//                             var refB = instructions.get(token).?;
//                             refB.caller = curr_instruction;
//                             curr_instruction.refB = refB;
//                         }
//                     },
//                     .unknown => unreachable,
//                 }
//             }
//         }
//
//         if (tokeni == 0) continue;
//
//         switch (curr_instruction.type) {
//             .point => if (tokeni != 4) return InputErr.Invalid,
//             .translate => if (tokeni != 5) return InputErr.Invalid,
//             .between => if (tokeni != 6) return InputErr.Invalid,
//             .unknown => unreachable,
//         }
//     }
//     return instructions;
// }

fn parse_coords(input: []const u8) !Point2i32 {
    var it = std.mem.tokenizeAny(u8, input, ",");
    var x: i32 = 0;
    var y: i32 = 0;
    var tokeni: usize = 0;
    while (it.next()) |token| : (tokeni += 1) {
        switch (tokeni) {
            0 => x = try std.fmt.parseInt(i32, token, 10),
            1 => y = try std.fmt.parseInt(i32, token, 10),
            else => return InputErr.Invalid,
        }
    }
    return .{ .x = x, .y = y };
}

// fn resolve(instruction: *Instruction) !Point2i32 {
//     instruction.visited = true;
//
//     std.debug.print("{any}\n", .{instruction.type});
//
//     switch (instruction.type) {
//         .point => {},
//         .unknown => instruction.coords = try resolve(instruction.caller.?),
//         .translate => {
//             if (instruction.refA.?.visited == true) {
//                 const p = try resolve(instruction.caller.?);
//                 instruction.coords = p.translateBack(instruction.offset.?);
//             } else if (instruction.caller.?.visited == true) {
//                 const p = try resolve(instruction.refA.?);
//                 instruction.coords = p.translate(instruction.offset.?);
//             }
//         },
//         .between => {
//             if (instruction.refA.?.visited == true) {
//                 const p1 = try resolve(instruction.caller.?);
//                 const p2 = try resolve(instruction.refB.?);
//                 instruction.coords = p1.betweenMidOut(p2);
//             } else if (instruction.refB.?.visited == true) {
//                 const p1 = try resolve(instruction.caller.?);
//                 const p2 = try resolve(instruction.refA.?);
//                 instruction.coords = p1.betweenMidOut(p2);
//             } else if (instruction.caller.?.visited == true) {
//                 const p1 = try resolve(instruction.refA.?);
//                 const p2 = try resolve(instruction.refB.?);
//                 instruction.coords = p1.between(p2);
//             }
//         },
//     }
//
//     if (instruction.coords == null) std.debug.print("is it circular, please dont be fucking circular", .{});
//     return instruction.coords.?;
// }

pub fn solve(allocator: Allocator, input: []const u8) !Point2i32 {
    _ = allocator;
    _ = input;
    // var instructions = try parse_instructions(allocator, input);
    // defer {
    //     var it = instructions.valueIterator();
    //     while (it.next()) |instruction| {
    //         allocator.destroy(instruction.*);
    //     }
    //     instructions.deinit();
    // }

    //     var it = instructions.iterator();
    //     while (it.next()) |entry| {
    //         const key = entry.key_ptr;
    //         const value = entry.value_ptr.*;
    //
    //         if (value.type == .unknown) std.debug.print("{s}\n", .{key.*});
    //     }

    //     const shovelptr = instructions.get("X") orelse return InputErr.Invalid;
    //
    //     const point = try resolve(shovelptr);
    //
    //     std.debug.print("{d},{d}", .{ point.x, point.y });

    return .{ .x = 0, .y = 0 };
}

// test "day7 Ex" {
//     try test_day_string(.{ .x = 10185, .y = 13797 },
//         \\A is at 10606,13707
//         \\B is +17,-161 from A
//         \\C is -91,+60 from D
//         \\E is at 10379,13888
//         \\G is +0,-0 from H
//         \\SHOVEL is between F and C
//         \\F is at 9960,13817
//         \\D is between E and B
//     );
// }

test "day7 real" {
    try test_day_path(.{ .x = 0, .y = 0 }, "Input/day7.txt");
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
