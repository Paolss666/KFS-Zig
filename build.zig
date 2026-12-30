const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.resolveTargetQuery(.{
        .cpu_arch = .x86,
        .os_tag = .freestanding,
        .abi = .none,
        .cpu_features_sub = std.Target.x86.featureSet(&.{ .mmx, .sse, .sse2, .avx, .avx2 }),
    });
    const optimize: std.builtin.OptimizeMode = .ReleaseSmall;

    const kernel = b.addExecutable(.{
        .name = "kfs",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .red_zone = false,
            .code_model = .kernel,
            .strip = false,
        }),
    });
    kernel.setLinkerScript(b.path("linker.ld"));
    kernel.entry = .{ .symbol_name = "_start" };

    const install = b.addInstallArtifact(kernel, .{ .dest_dir = .{ .override = .{ .custom = "../sysroot/boot" } } });
    b.getInstallStep().dependOn(&install.step);
}
