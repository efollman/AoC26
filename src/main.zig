const std = @import("std");

const timings = @import("timings.zig");

const day1 = @import("day1.zig");
const day2 = @import("day2.zig");
const day3 = @import("day3.zig");
const day4 = @import("day4.zig");
const day5 = @import("day5.zig");
const day6 = @import("day6.zig");
const day7 = @import("day7.zig");
const day8 = @import("day8.zig"); // p1
const day9 = @import("day9.zig"); //p1
const day10 = @import("day10.zig"); // p1
const day11 = @import("day11.zig"); // p1
const day12 = @import("day12.zig");

const Answer = union(enum) {
    normal: u64,
    string: []const u8,
    day6: day6.Point2i32,
    day7: day7.Point2f32,
    signed: i64,

    pub fn deinit(self: Answer, allocator: std.mem.Allocator) void {
        switch (self) {
            .string => |s| allocator.free(s),
            else => {},
        }
    }
};

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);
    const user_args = args[1..];

    const day = if (user_args.len > 0)
        try std.fmt.parseInt(u8, user_args[0], 10)
    else
        1;
    if (day < 1 or day > 25) return error.InvalidDay;

    const input_path = if (user_args.len > 1)
        user_args[1]
    else
        try std.fmt.allocPrint(arena, "Input/day{d}.txt", .{day});

    var my_arena: std.heap.ArenaAllocator = .init(init.gpa);
    defer my_arena.deinit();

    const allocator = my_arena.allocator();

    const input = try std.Io.Dir.cwd().readFileAlloc(
        init.io,
        input_path,
        arena,
        .unlimited, // Or pass a max byte limit like .limited(1024 * 1024)
    );
    defer arena.free(input);

    const warmup = try allocator.alloc(u8, 64 * 1024);
    allocator.free(warmup);

    const start = std.Io.Clock.Timestamp.now(init.io, .awake);

    const answer: Answer = switch (day) {
        1 => .{ .normal = try day1.solve(allocator, input) },
        2 => .{ .normal = day2.solve(input) },
        3 => .{ .normal = try day3.solve(allocator, input) },
        4 => .{ .normal = try day4.solve(allocator, input) },
        5 => .{ .normal = try day5.solve(allocator, input) },
        6 => .{ .day6 = try day6.solve(allocator, input, .{ .x = 47, .y = 30 }, .{ .x = 29, .y = 59 }, 2026) },
        7 => .{ .day7 = try day7.solve(allocator, "X", input) },
        8 => .{ .string = try day8.solve(allocator, input) },
        9 => .{ .normal = try day9.solve(allocator, input) },
        10 => .{ .normal = try day10.solve(allocator, input) },
        11 => .{ .signed = try day11.solve(allocator, input) },
        12 => .{ .normal = try day12.solve(allocator, input) },
        else => return error.DayNotImplemented,
    };
    defer answer.deinit(allocator);

    const end = std.Io.Clock.Timestamp.now(init.io, .awake);
    const elapsed = start.durationTo(end);

    // i ayye eyyed this idk, will check it over later
    // would like to bechmark average over n runs, would
    // probably have to switch allocator from arena and
    // would have to refactor main a bit to run solutions multiple times
    // try timings.recordBestTime(
    //     allocator,
    //     init.io,
    //     @intCast(elapsed.raw.nanoseconds),
    //     day,
    // );

    var stdout_buffer: [128]u8 = undefined;
    var stdout_file_writer: std.Io.File.Writer = .init(.stdout(), init.io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    try stdout_writer.print("Elapsed: {d} ns ({d:.3} ms)\n", .{
        elapsed.raw.nanoseconds,
        @as(f64, @floatFromInt(elapsed.raw.nanoseconds)) / @as(f64, @floatFromInt(std.time.ns_per_ms)),
    });

    switch (answer) {
        .normal => |value| {
            try stdout_writer.print("Day {d}: {d}\n", .{ day, value });
        },
        .signed => |value| {
            try stdout_writer.print("Day {d}: {d}\n", .{ day, value });
        },
        .day6 => |point| {
            try stdout_writer.print(
                "Day {d}: {d},{d}",
                .{ day, point.x, point.y },
            );
        },
        .day7 => |point| {
            try stdout_writer.print(
                "Day {d}: {d},{d}",
                .{ day, point.x, point.y },
            );
        },
        .string => |str| {
            try stdout_writer.print(
                "Day {d}: {s}",
                .{ day, str },
            );
        },
    }
    try stdout_writer.flush();
}
