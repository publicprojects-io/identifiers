//! Build file for the azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi package: `zig build test` runs the unit tests and the README
//! examples. Other packages get the module with `b.dependency("azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi", ...).module("azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi")`.

const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // The library module, src/root.zig.
    const mod = b.addModule("azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });

    const test_step = b.step("test", "Run the unit tests and the README examples");

    // The unit tests in src/root.zig.
    const unit_tests = b.addTest(.{ .root_module = mod });
    test_step.dependOn(&b.addRunArtifact(unit_tests).step);

    // The README examples, which import the module as a user would.
    const readme_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/readme_test.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{.{ .name = "azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi", .module = mod }},
        }),
    });
    test_step.dependOn(&b.addRunArtifact(readme_tests).step);
}
