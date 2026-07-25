const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const module = b.addModule("aslibrary", .{
        .target = target,
        .optimize = optimize,
        .root_source_file = b.path("src/aslibrary.zig"),
    });

    const unit_test_exe = b.addTest(.{
        .root_module = module,
    });

    b.installArtifact(unit_test_exe);

    const unit_test_run = b.addRunArtifact(unit_test_exe);

    const test_step = b.step("test", "Test this library");

    test_step.dependOn(&unit_test_run.step);
}
