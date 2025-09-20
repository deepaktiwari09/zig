//! Tutorial: Zig Build System
//!
//! This tutorial covers:
//! - Understanding build.zig files
//! - Project structure and organization
//! - Building executables and libraries
//! - Managing dependencies
//! - Cross-compilation
//! - Custom build steps
//! - Testing integration
//! - Installation and packaging
//!
//! Note: This is a demonstration file. Real build configuration
//! goes in build.zig files at the project root.

const std = @import("std");
const print = std.debug.print;

pub fn main() !void {
    print("=== Zig Build System Tutorial ===\n\n");

    print("This tutorial explains Zig's build system.\n");
    print("The actual build configuration is done in build.zig files.\n\n");

    demonstrateBuildConcepts();
    demonstrateProjectStructure();
    showBuildExamples();
}

// ================================
// BUILD SYSTEM CONCEPTS
// ================================

fn demonstrateBuildConcepts() void {
    print("1. Build System Concepts:\n\n");

    print("Zig's build system is written in Zig itself!\n");
    print("Key components:\n");
    print("  - build.zig: Main build configuration file\n");
    print("  - std.Build: The build system API\n");
    print("  - Build steps: Individual build operations\n");
    print("  - Targets: What you're building (exe, lib, test)\n");
    print("  - Dependencies: External libraries and packages\n\n");

    print("Common build commands:\n");
    print("  zig build          # Build default target\n");
    print("  zig build run      # Build and run\n");
    print("  zig build test     # Run tests\n");
    print("  zig build install  # Install to prefix\n");
    print("  zig build -h       # Show help\n\n");
}

fn demonstrateProjectStructure() void {
    print("2. Recommended Project Structure:\n\n");

    print("my_project/\n");
    print("├── build.zig          # Build configuration\n");
    print("├── build.zig.zon      # Package dependencies (Zig 0.11+)\n");
    print("├── src/\n");
    print("│   ├── main.zig       # Main executable source\n");
    print("│   ├── lib.zig        # Library root (if building a library)\n");
    print("│   └── utils/         # Utility modules\n");
    print("│       ├── parser.zig\n");
    print("│       └── network.zig\n");
    print("├── tests/             # Additional test files\n");
    print("│   ├── integration.zig\n");
    print("│   └── benchmark.zig\n");
    print("├── examples/          # Usage examples\n");
    print("│   └── simple.zig\n");
    print("├── docs/              # Documentation\n");
    print("├── assets/            # Static assets\n");
    print("└── README.md\n\n");
}

fn showBuildExamples() void {
    print("3. Build Configuration Examples:\n\n");

    print("See the example build.zig configurations below.\n");
    print("These would be placed in the project root as 'build.zig'.\n\n");

    // The actual examples are shown as comments since we can't
    // execute build.zig code in a regular Zig file
    showBasicBuildExample();
    showAdvancedBuildExample();
    showLibraryBuildExample();
}

fn showBasicBuildExample() void {
    print("=== Basic build.zig Example ===\n");
    print(
        \\const std = @import("std");
        \\
        \\pub fn build(b: *std.Build) void {
        \\    // Standard target options
        \\    const target = b.standardTargetOptions(.{});
        \\    const optimize = b.standardOptimizeOption(.{});
        \\
        \\    // Create executable
        \\    const exe = b.addExecutable(.{
        \\        .name = "my_program",
        \\        .root_source_file = .{ .path = "src/main.zig" },
        \\        .target = target,
        \\        .optimize = optimize,
        \\    });
        \\
        \\    // Install the executable
        \\    b.installArtifact(exe);
        \\
        \\    // Add run step
        \\    const run_cmd = b.addRunArtifact(exe);
        \\    run_cmd.step.dependOn(b.getInstallStep());
        \\
        \\    // Allow passing arguments
        \\    if (b.args) |args| {
        \\        run_cmd.addArgs(args);
        \\    }
        \\
        \\    const run_step = b.step("run", "Run the app");
        \\    run_step.dependOn(&run_cmd.step);
        \\
        \\    // Tests
        \\    const unit_tests = b.addTest(.{
        \\        .root_source_file = .{ .path = "src/main.zig" },
        \\        .target = target,
        \\        .optimize = optimize,
        \\    });
        \\
        \\    const run_unit_tests = b.addRunArtifact(unit_tests);
        \\    const test_step = b.step("test", "Run unit tests");
        \\    test_step.dependOn(&run_unit_tests.step);
        \\}
        \\
    );
    print("\n");
}

fn showAdvancedBuildExample() void {
    print("=== Advanced build.zig Example ===\n");
    print(
        \\const std = @import("std");
        \\
        \\pub fn build(b: *std.Build) void {
        \\    const target = b.standardTargetOptions(.{});
        \\    const optimize = b.standardOptimizeOption(.{});
        \\
        \\    // Build options
        \\    const options = b.addOptions();
        \\    options.addOption(bool, "enable_logging", b.option(bool, "logging", "Enable logging") orelse false);
        \\    options.addOption([]const u8, "version", "1.0.0");
        \\
        \\    // Main executable
        \\    const exe = b.addExecutable(.{
        \\        .name = "advanced_app",
        \\        .root_source_file = .{ .path = "src/main.zig" },
        \\        .target = target,
        \\        .optimize = optimize,
        \\    });
        \\
        \\    // Add build options
        \\    exe.addOptions("config", options);
        \\
        \\    // Link system libraries
        \\    exe.linkLibC();
        \\    exe.linkSystemLibrary("sqlite3");
        \\
        \\    // Add include paths
        \\    exe.addIncludePath(.{ .path = "include" });
        \\
        \\    b.installArtifact(exe);
        \\
        \\    // Library target
        \\    const lib = b.addStaticLibrary(.{
        \\        .name = "mylib",
        \\        .root_source_file = .{ .path = "src/lib.zig" },
        \\        .target = target,
        \\        .optimize = optimize,
        \\    });
        \\
        \\    b.installArtifact(lib);
        \\
        \\    // Custom build step
        \\    const gen_step = b.addSystemCommand(&[_][]const u8{
        \\        "python3", "scripts/generate.py"
        \\    });
        \\    exe.step.dependOn(&gen_step.step);
        \\
        \\    // Multiple test suites
        \\    const unit_tests = b.addTest(.{
        \\        .root_source_file = .{ .path = "src/main.zig" },
        \\        .target = target,
        \\        .optimize = optimize,
        \\    });
        \\
        \\    const integration_tests = b.addTest(.{
        \\        .root_source_file = .{ .path = "tests/integration.zig" },
        \\        .target = target,
        \\        .optimize = optimize,
        \\    });
        \\
        \\    const test_step = b.step("test", "Run all tests");
        \\    test_step.dependOn(&b.addRunArtifact(unit_tests).step);
        \\    test_step.dependOn(&b.addRunArtifact(integration_tests).step);
        \\
        \\    // Cross-compilation targets
        \\    const cross_targets = [_]std.zig.CrossTarget{
        \\        .{ .cpu_arch = .x86_64, .os_tag = .linux },
        \\        .{ .cpu_arch = .x86_64, .os_tag = .windows },
        \\        .{ .cpu_arch = .aarch64, .os_tag = .macos },
        \\    };
        \\
        \\    for (cross_targets) |cross_target| {
        \\        const cross_exe = b.addExecutable(.{
        \\            .name = b.fmt("myapp-{s}-{s}", .{ @tagName(cross_target.cpu_arch.?), @tagName(cross_target.os_tag.?) }),
        \\            .root_source_file = .{ .path = "src/main.zig" },
        \\            .target = cross_target,
        \\            .optimize = optimize,
        \\        });
        \\
        \\        const install_cross = b.addInstallArtifact(cross_exe, .{});
        \\        b.step(b.fmt("cross-{s}-{s}", .{ @tagName(cross_target.cpu_arch.?), @tagName(cross_target.os_tag.?) }),
        \\               "Build for specific target").dependOn(&install_cross.step);
        \\    }
        \\}
        \\
    );
    print("\n");
}

fn showLibraryBuildExample() void {
    print("=== Library build.zig Example ===\n");
    print(
        \\const std = @import("std");
        \\
        \\pub fn build(b: *std.Build) void {
        \\    const target = b.standardTargetOptions(.{});
        \\    const optimize = b.standardOptimizeOption(.{});
        \\
        \\    // Static library
        \\    const lib = b.addStaticLibrary(.{
        \\        .name = "mylib",
        \\        .root_source_file = .{ .path = "src/lib.zig" },
        \\        .target = target,
        \\        .optimize = optimize,
        \\    });
        \\
        \\    b.installArtifact(lib);
        \\
        \\    // Dynamic library
        \\    const dylib = b.addSharedLibrary(.{
        \\        .name = "mylib",
        \\        .root_source_file = .{ .path = "src/lib.zig" },
        \\        .target = target,
        \\        .optimize = optimize,
        \\        .version = .{ .major = 1, .minor = 0, .patch = 0 },
        \\    });
        \\
        \\    b.installArtifact(dylib);
        \\
        \\    // Example executable that uses the library
        \\    const example = b.addExecutable(.{
        \\        .name = "example",
        \\        .root_source_file = .{ .path = "examples/simple.zig" },
        \\        .target = target,
        \\        .optimize = optimize,
        \\    });
        \\
        \\    example.linkLibrary(lib);
        \\    b.installArtifact(example);
        \\
        \\    // Package module (for use as dependency)
        \\    _ = b.addModule("mylib", .{
        \\        .source_file = .{ .path = "src/lib.zig" },
        \\    });
        \\
        \\    // Documentation generation
        \\    const docs = b.addTest(.{
        \\        .root_source_file = .{ .path = "src/lib.zig" },
        \\        .target = target,
        \\        .optimize = optimize,
        \\    });
        \\
        \\    const docs_step = b.step("docs", "Generate documentation");
        \\    docs_step.dependOn(&docs.step);
        \\}
        \\
    );
    print("\n");
}

// ================================
// DEPENDENCY MANAGEMENT
// ================================

/// Demonstrates dependency management concepts
fn demonstrateDependencies() void {
    print("4. Dependency Management:\n\n");

    print("Zig 0.11+ uses build.zig.zon for dependencies:\n\n");

    print("=== build.zig.zon Example ===\n");
    print(
        \\.{
        \\    .name = "my_project",
        \\    .version = "0.1.0",
        \\    .dependencies = .{
        \\        .zig_args = .{
        \\            .url = "https://github.com/ikskuh/zig-args/archive/main.tar.gz",
        \\            .hash = "1220d6c6a4b9d4c2e8a91b0f4b5e6c7d8e9f0a1b2c3d4e5f6a7b8c9d0e1f2a3b4",
        \\        },
        \\        .json = .{
        \\            .url = "https://github.com/getty-zig/json/archive/main.tar.gz",
        \\            .hash = "1220e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f6a7b8c9d0",
        \\        },
        \\    },
        \\}
        \\
    );

    print("\nUsing dependencies in build.zig:\n");
    print(
        \\const args_dep = b.dependency("zig_args", .{});
        \\const json_dep = b.dependency("json", .{});
        \\
        \\exe.addModule("args", args_dep.module("args"));
        \\exe.addModule("json", json_dep.module("json"));
        \\
    );

    print("\nUsing in source code:\n");
    print(
        \\const args = @import("args");
        \\const json = @import("json");
        \\
    );
    print("\n");
}

// ================================
// BUILD OPTIONS AND CONFIGURATION
// ================================

/// Demonstrates build options and configuration
fn demonstrateBuildOptions() void {
    print("5. Build Options and Configuration:\n\n");

    print("Build options allow runtime configuration:\n\n");

    print("In build.zig:\n");
    print(
        \\const options = b.addOptions();
        \\options.addOption(bool, "enable_debug", b.option(bool, "debug", "Enable debug mode") orelse false);
        \\options.addOption(u32, "max_connections", b.option(u32, "connections", "Max connections") orelse 100);
        \\options.addOption([]const u8, "config_path", b.option([]const u8, "config", "Config path") orelse "/etc/myapp");
        \\
        \\exe.addOptions("config", options);
        \\
    );

    print("\nIn source code:\n");
    print(
        \\const config = @import("config");
        \\
        \\pub fn main() void {
        \\    if (config.enable_debug) {
        \\        std.debug.print("Debug mode enabled\n", .{});
        \\    }
        \\
        \\    const max_conn = config.max_connections;
        \\    const cfg_path = config.config_path;
        \\}
        \\
    );

    print("\nBuilding with options:\n");
    print("  zig build -Ddebug=true -Dconnections=200 -Dconfig=/home/user/config\n\n");
}

// ================================
// CROSS-COMPILATION
// ================================

/// Demonstrates cross-compilation
fn demonstrateCrossCompilation() void {
    print("6. Cross-Compilation:\n\n");

    print("Zig makes cross-compilation easy:\n\n");

    print("Common targets:\n");
    print("  zig build -Dtarget=x86_64-linux\n");
    print("  zig build -Dtarget=x86_64-windows\n");
    print("  zig build -Dtarget=x86_64-macos\n");
    print("  zig build -Dtarget=aarch64-linux\n");
    print("  zig build -Dtarget=wasm32-wasi\n\n");

    print("Optimization modes:\n");
    print("  zig build -Doptimize=Debug     # No optimization, safety checks\n");
    print("  zig build -Doptimize=ReleaseSafe # Optimized, with safety\n");
    print("  zig build -Doptimize=ReleaseFast # Optimized, fast\n");
    print("  zig build -Doptimize=ReleaseSmall # Optimized for size\n\n");

    print("Example cross-compilation in build.zig:\n");
    print(
        \\// Build for multiple targets
        \\const targets = [_]std.zig.CrossTarget{
        \\    .{}, // Native
        \\    .{ .cpu_arch = .x86_64, .os_tag = .linux },
        \\    .{ .cpu_arch = .x86_64, .os_tag = .windows },
        \\    .{ .cpu_arch = .aarch64, .os_tag = .linux },
        \\};
        \\
        \\for (targets) |target| {
        \\    const exe = b.addExecutable(.{
        \\        .name = "myapp",
        \\        .root_source_file = .{ .path = "src/main.zig" },
        \\        .target = target,
        \\        .optimize = optimize,
        \\    });
        \\
        \\    const target_output = b.addInstallArtifact(exe, .{
        \\        .dest_dir = .{
        \\            .override = .{
        \\                .custom = b.fmt("bin/{s}-{s}", .{
        \\                    @tagName(target.cpu_arch orelse builtin.cpu.arch),
        \\                    @tagName(target.os_tag orelse builtin.os.tag)
        \\                })
        \\            }
        \\        },
        \\    });
        \\
        \\    b.getInstallStep().dependOn(&target_output.step);
        \\}
        \\
    );
    print("\n");
}

// ================================
// TESTING INTEGRATION
// ================================

/// Demonstrates testing integration
fn demonstrateTestingIntegration() void {
    print("7. Testing Integration:\n\n");

    print("Zig build system integrates testing seamlessly:\n\n");

    print("Basic test setup in build.zig:\n");
    print(
        \\const unit_tests = b.addTest(.{
        \\    .root_source_file = .{ .path = "src/main.zig" },
        \\    .target = target,
        \\    .optimize = optimize,
        \\});
        \\
        \\const run_unit_tests = b.addRunArtifact(unit_tests);
        \\
        \\const test_step = b.step("test", "Run unit tests");
        \\test_step.dependOn(&run_unit_tests.step);
        \\
    );

    print("\nMultiple test suites:\n");
    print(
        \\// Unit tests
        \\const unit_tests = b.addTest(.{
        \\    .name = "unit",
        \\    .root_source_file = .{ .path = "src/lib.zig" },
        \\    .target = target,
        \\    .optimize = optimize,
        \\});
        \\
        \\// Integration tests
        \\const integration_tests = b.addTest(.{
        \\    .name = "integration",
        \\    .root_source_file = .{ .path = "tests/integration.zig" },
        \\    .target = target,
        \\    .optimize = optimize,
        \\});
        \\
        \\// Benchmark tests
        \\const benchmark_tests = b.addTest(.{
        \\    .name = "benchmark",
        \\    .root_source_file = .{ .path = "tests/benchmark.zig" },
        \\    .target = target,
        \\    .optimize = .ReleaseFast,
        \\});
        \\
        \\// Test steps
        \\const test_step = b.step("test", "Run unit tests");
        \\test_step.dependOn(&b.addRunArtifact(unit_tests).step);
        \\
        \\const test_integration = b.step("test-integration", "Run integration tests");
        \\test_integration.dependOn(&b.addRunArtifact(integration_tests).step);
        \\
        \\const test_bench = b.step("benchmark", "Run benchmarks");
        \\test_bench.dependOn(&b.addRunArtifact(benchmark_tests).step);
        \\
        \\const test_all = b.step("test-all", "Run all tests");
        \\test_all.dependOn(&b.addRunArtifact(unit_tests).step);
        \\test_all.dependOn(&b.addRunArtifact(integration_tests).step);
        \\test_all.dependOn(&b.addRunArtifact(benchmark_tests).step);
        \\
    );

    print("\nRunning tests:\n");
    print("  zig build test              # Run unit tests\n");
    print("  zig build test-integration  # Run integration tests\n");
    print("  zig build benchmark         # Run benchmarks\n");
    print("  zig build test-all          # Run all tests\n\n");
}

// ================================
// CUSTOM BUILD STEPS
// ================================

/// Demonstrates custom build steps
fn demonstrateCustomBuildSteps() void {
    print("8. Custom Build Steps:\n\n");

    print("You can add custom build steps for code generation,\n");
    print("asset processing, or other build-time tasks:\n\n");

    print("Example custom build steps:\n");
    print(
        \\// Code generation step
        \\const codegen_step = b.addSystemCommand(&[_][]const u8{
        \\    "python3", "scripts/generate_bindings.py",
        \\    "--input", "api/spec.yaml",
        \\    "--output", "src/generated/api.zig",
        \\});
        \\
        \\// Asset compilation step
        \\const asset_step = b.addSystemCommand(&[_][]const u8{
        \\    "xxd", "-i", "assets/icon.png",
        \\});
        \\asset_step.setCwd("src/generated/");
        \\
        \\// Make executable depend on generated code
        \\exe.step.dependOn(&codegen_step.step);
        \\exe.step.dependOn(&asset_step.step);
        \\
        \\// Custom write file step
        \\const version_file = b.addWriteFiles();
        \\_ = version_file.add("version.txt", b.fmt("Version: {s}\nBuild: {d}", .{ "1.0.0", std.time.timestamp() }));
        \\exe.step.dependOn(&version_file.step);
        \\
        \\// Custom install step
        \\const install_config = b.addInstallFile(.{ .path = "config/default.toml" }, "etc/myapp/config.toml");
        \\b.getInstallStep().dependOn(&install_config.step);
        \\
    );

    print("\nAdvanced custom step:\n");
    print(
        \\const CustomStep = struct {
        \\    step: std.Build.Step,
        \\    builder: *std.Build,
        \\
        \\    pub fn create(b: *std.Build) *CustomStep {
        \\        const self = b.allocator.create(CustomStep) catch unreachable;
        \\        self.* = CustomStep{
        \\            .step = std.Build.Step.init(.{
        \\                .id = .custom,
        \\                .name = "custom-process",
        \\                .owner = b,
        \\                .makeFn = make,
        \\            }),
        \\            .builder = b,
        \\        };
        \\        return self;
        \\    }
        \\
        \\    fn make(step: *std.Build.Step, prog_node: *std.Progress.Node) !void {
        \\        _ = prog_node;
        \\        const self = @fieldParentPtr(CustomStep, "step", step);
        \\
        \\        // Custom build logic here
        \\        std.debug.print("Running custom build step\n", .{});
        \\    }
        \\};
        \\
        \\// Use the custom step
        \\const custom_step = CustomStep.create(b);
        \\exe.step.dependOn(&custom_step.step);
        \\
    );
    print("\n");
}

// ================================
// BUILD SYSTEM BEST PRACTICES
// ================================

/// Demonstrates build system best practices
fn demonstrateBestPractices() void {
    print("9. Build System Best Practices:\n\n");

    print("1. Structure your build.zig clearly:\n");
    print("   - Use descriptive variable names\n");
    print("   - Group related configuration together\n");
    print("   - Add comments for complex build logic\n\n");

    print("2. Use proper dependency management:\n");
    print("   - Pin dependency versions in build.zig.zon\n");
    print("   - Minimize external dependencies\n");
    print("   - Test with different dependency versions\n\n");

    print("3. Optimize build performance:\n");
    print("   - Use incremental compilation\n");
    print("   - Cache expensive operations\n");
    print("   - Parallelize independent build steps\n\n");

    print("4. Cross-platform considerations:\n");
    print("   - Test on multiple platforms\n");
    print("   - Use platform-specific conditionals when needed\n");
    print("   - Handle different library locations\n\n");

    print("5. Testing integration:\n");
    print("   - Separate unit, integration, and benchmark tests\n");
    print("   - Run tests in CI/CD pipelines\n");
    print("   - Test cross-compilation targets\n\n");

    print("6. Documentation and examples:\n");
    print("   - Document build options and steps\n");
    print("   - Provide usage examples\n");
    print("   - Keep README up to date\n\n");
}

//! Key Build System Takeaways:
//!
//! 1. build.zig files configure the build process in Zig code
//! 2. Use std.Build API for creating executables, libraries, and tests
//! 3. Dependency management through build.zig.zon (Zig 0.11+)
//! 4. Cross-compilation is built-in and easy to use
//! 5. Custom build steps allow complex build processes
//! 6. Testing is deeply integrated into the build system
//! 7. Build options enable compile-time configuration
//! 8. The build system is type-safe and refactorable
//!
//! Common Build Commands:
//! - zig build                    # Build default target
//! - zig build run                # Build and run
//! - zig build test               # Run tests
//! - zig build install            # Install artifacts
//! - zig build -Dtarget=TARGET    # Cross-compile
//! - zig build -Doptimize=MODE    # Set optimization
//! - zig build --help             # Show available options
//!
//! Project Organization:
//! - Keep build.zig clean and well-organized
//! - Use src/ for source code, tests/ for tests
//! - Document build options and custom steps
//! - Test your build process on different platforms
//! - Use semantic versioning for releases
//!
//! The Zig build system is powerful, type-safe, and eliminates many
//! common build system problems through its integrated design.
