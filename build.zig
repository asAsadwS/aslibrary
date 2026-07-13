const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const module = b.addModule("aslibrary", .{
        .target = target,
        .optimize = optimize,
        .root_source_file = b.path("src/aslibrary.zig"),
    });

    _ = module;
}
