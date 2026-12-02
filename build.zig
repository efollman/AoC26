const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const day = b.option(u8, "day", "Advent of Code day (1-25)") orelse 1;

    if (day < 1 or day > 25) {
        @panic("day must be between 1 and 25");
    }

    const day_source = b.fmt("src/day{d}.zig", .{day});
    const day_module = b.createModule(.{
        .root_source_file = b.path(day_source),
        .target = target,
        .optimize = optimize,
    });

    const exe = b.addExecutable(.{
        .name = b.fmt("day{d}", .{day}),
        .root_module = day_module,
    });
    b.installArtifact(exe);

    const run_step = b.step("run", b.fmt("Run day {d}", .{day}));
    const run_cmd = b.addRunArtifact(exe);
    run_cmd.addPassthruArgs();
    run_step.dependOn(&run_cmd.step);

    const test_step = b.step("test", b.fmt("Test day {d}", .{day}));
    const tests = b.addTest(.{ .root_module = day_module });
    const run_tests = b.addRunArtifact(tests);
    test_step.dependOn(&run_tests.step);
}
