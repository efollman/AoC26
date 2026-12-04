const std = @import("std");

const my = @import("my_tools.zig");

const day1 = @import("day1.zig");
const day2 = @import("day2.zig");
const day3 = @import("day3.zig");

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

    const warmup = try allocator.alloc(u8, 64 * 1024); //64k warmup to avoid slowdowns in timings (not cheating i promise fr fr)
    allocator.free(warmup);

    const input = try my.line_reader(allocator, init.io, 1024, input_path);
    const start = std.Io.Clock.Timestamp.now(init.io, .awake);

    const answer = switch (day) {
        1 => try day1.solve(allocator, input),
        2 => try day2.solve(input),
        3 => try day3.solve(allocator, input),
        else => return error.DayNotImplemented,
    };

    const end = std.Io.Clock.Timestamp.now(init.io, .awake);
    const elapsed = start.durationTo(end);

    var stdout_buffer: [128]u8 = undefined;
    var stdout_file_writer: std.Io.File.Writer = .init(.stdout(), init.io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    try stdout_writer.print("Elapsed: {d} ns ({d:.3} ms)\n", .{
        elapsed.raw.nanoseconds,
        @as(f64, @floatFromInt(elapsed.raw.nanoseconds)) / @as(f64, @floatFromInt(std.time.ns_per_ms)),
    });

    try stdout_writer.print("Day {d}: {d}\n", .{ day, answer });
    try stdout_writer.flush();
}
