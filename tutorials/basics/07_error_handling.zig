//! Tutorial 07: Error Handling in Zig
//!
//! This tutorial covers:
//! - Error sets and error types
//! - try, catch, and error propagation
//! - Error unions and optional types
//! - Custom error handling strategies
//! - Error return traces
//! - Defer and errdefer for cleanup
//! - Best practices for error handling

const std = @import("std");

pub fn main() !void {
    std.debug.print("=== Zig Error Handling Tutorial ===\n\n", .{});

    // ================================
    // 1. BASIC ERROR HANDLING
    // ================================
    std.debug.print("1. Basic Error Handling:\n", .{});

    // Simple error set
    const FileError = error{
        FileNotFound,
        PermissionDenied,
        DiskFull,
    };

    // Function that can return an error
    fn openFile(filename: []const u8) FileError![]const u8 {
        if (std.mem.eql(u8, filename, "nonexistent.txt")) {
            return FileError.FileNotFound;
        }
        if (std.mem.eql(u8, filename, "restricted.txt")) {
            return FileError.PermissionDenied;
        }
        return "File contents here";
    }

    // Using try to propagate errors
    std.debug.print("Trying to open valid file:\n", .{});
    const content1 = openFile("data.txt") catch |err| {
        std.debug.print("Error opening file: {}\n", .{err});
        "default content";
    };
    std.debug.print("Content: {s}\n", .{content1});

    // Handling specific errors
    std.debug.print("\nTrying to open nonexistent file:\n", .{});
    const content2 = openFile("nonexistent.txt") catch |err| switch (err) {
        FileError.FileNotFound => "File not found - using default",
        FileError.PermissionDenied => "Access denied - using fallback",
        FileError.DiskFull => "Disk full - cannot proceed",
    };
    std.debug.print("Content: {s}\n", .{content2});

    std.debug.print("\n", .{});

    // ================================
    // 2. ERROR PROPAGATION WITH TRY
    // ================================
    std.debug.print("2. Error Propagation:\n", .{});

    // Function that uses try to propagate errors
    fn processFile(filename: []const u8) !void {
        const content = try openFile(filename); // Propagates error if any
        std.debug.print("Processing file content: {s}\n", .{content});
    }

    // This will work fine
    processFile("valid.txt") catch |err| {
        std.debug.print("Error processing file: {}\n", .{err});
    };

    // This will propagate the error
    processFile("restricted.txt") catch |err| {
        std.debug.print("Error processing restricted file: {}\n", .{err});
    };

    std.debug.print("\n", .{});

    // ================================
    // 3. COMBINING ERROR SETS
    // ================================
    std.debug.print("3. Combining Error Sets:\n", .{});

    const NetworkError = error{
        ConnectionTimeout,
        HostUnreachable,
        InvalidResponse,
    };

    const DatabaseError = error{
        ConnectionFailed,
        QueryTimeout,
        InvalidSchema,
    };

    // Combined error set
    const AppError = FileError || NetworkError || DatabaseError;

    fn complexOperation(operation_type: u8) AppError![]const u8 {
        return switch (operation_type) {
            1 => FileError.FileNotFound,
            2 => NetworkError.ConnectionTimeout,
            3 => DatabaseError.QueryTimeout,
            else => "Operation successful",
        };
    }

    const operations = [_]u8{ 0, 1, 2, 3 };
    for (operations, 0..) |op, i| {
        std.debug.print("Operation {d}: ", .{i});
        const result = complexOperation(op) catch |err| {
            std.debug.print("Error - {}\n", .{err});
            continue;
        };
        std.debug.print("{s}\n", .{result});
    }

    std.debug.print("\n", .{});

    // ================================
    // 4. ANYERROR AND ERROR INFERENCE
    // ================================
    std.debug.print("4. AnyError and Inference:\n", .{});

    // Function that can return any error
    fn mightFail(should_fail: bool) anyerror!i32 {
        if (should_fail) {
            return error.SomethingWentWrong;
        }
        return 42;
    }

    // Error set inference
    fn inferredErrors() !void {
        // Zig infers that this function can return FileError
        _ = try openFile("test.txt");

        // Or any error from mightFail
        _ = try mightFail(false);
    }

    const result1 = mightFail(false) catch |err| {
        std.debug.print("Unexpected error: {}\n", .{err});
        0;
    };
    std.debug.print("Result when success: {d}\n", .{result1});

    const result2 = mightFail(true) catch |err| {
        std.debug.print("Expected error: {}\n", .{err});
        -1;
    };
    std.debug.print("Result when error: {d}\n", .{result2});

    std.debug.print("\n", .{});

    // ================================
    // 5. OPTIONAL TYPES AND NULL
    // ================================
    std.debug.print("5. Optional Types:\n", .{});

    fn findNumber(numbers: []const i32, target: i32) ?usize {
        for (numbers, 0..) |num, i| {
            if (num == target) return i;
        }
        return null;
    }

    const numbers = [_]i32{ 10, 20, 30, 40, 50 };

    if (findNumber(numbers[0..], 30)) |index| {
        std.debug.print("Found 30 at index {d}\n", .{index});
    } else {
        std.debug.print("30 not found\n", .{});
    }

    if (findNumber(numbers[0..], 99)) |index| {
        std.debug.print("Found 99 at index {d}\n", .{index});
    } else {
        std.debug.print("99 not found\n", .{});
    }

    // Optional with orelse
    const maybe_index = findNumber(numbers[0..], 25);
    const index = maybe_index orelse 999;
    std.debug.print("Index (or default): {d}\n", .{index});

    std.debug.print("\n", .{});

    // ================================
    // 6. DEFER AND ERRDEFER
    // ================================
    std.debug.print("6. Defer and ErrDefer:\n", .{});

    try demonstrateDefer();

    std.debug.print("\n", .{});

    // ================================
    // 7. CUSTOM ERROR HANDLING PATTERNS
    // ================================
    std.debug.print("7. Custom Error Patterns:\n", .{});

    try demonstrateCustomPatterns();

    std.debug.print("\n", .{});

    // ================================
    // 8. ERROR RETURN TRACES
    // ================================
    std.debug.print("8. Error Return Traces:\n", .{});

    try demonstrateErrorTraces();
}

fn demonstrateDefer() !void {
    std.debug.print("Demonstrating defer and errdefer:\n", .{});

    const AllocError = error{OutOfMemory};

    fn allocateResource(should_fail: bool) AllocError!*u32 {
        std.debug.print("  Allocating resource...\n", .{});

        if (should_fail) {
            return AllocError.OutOfMemory;
        }

        // Simulate allocation
        var value: u32 = 42;
        return &value;
    }

    fn freeResource(resource: *u32) void {
        std.debug.print("  Freeing resource (value: {d})...\n", .{resource.*});
    }

    fn useResourceCorrectly() !void {
        std.debug.print("Using resource correctly:\n", .{});

        const resource = try allocateResource(false);
        defer freeResource(resource); // Always executes

        std.debug.print("  Using resource: {d}\n", .{resource.*});
        // Resource is automatically freed when function exits
    }

    fn useResourceWithError() !void {
        std.debug.print("Using resource with error:\n", .{});

        const resource = try allocateResource(false);
        defer freeResource(resource); // Always executes
        errdefer std.debug.print("  Cleanup due to error!\n", .{}); // Only on error

        std.debug.print("  Using resource: {d}\n", .{resource.*});

        // Simulate an error
        return error.SomethingWentWrong;
    }

    fn useResourceFailedAllocation() !void {
        std.debug.print("Failed allocation example:\n", .{});

        const resource = allocateResource(true) catch |err| {
            std.debug.print("  Allocation failed: {}\n", .{err});
            return;
        };
        defer freeResource(resource);

        std.debug.print("  This won't be reached\n", .{});
    }

    // Demonstrate defer
    try useResourceCorrectly();

    // Demonstrate errdefer
    useResourceWithError() catch |err| {
        std.debug.print("Caught error: {}\n", .{err});
    };

    // Demonstrate early return
    try useResourceFailedAllocation();
}

fn demonstrateCustomPatterns() !void {
    std.debug.print("Custom error handling patterns:\n", .{});

    // Result type pattern
    fn Result(comptime T: type) type {
        return union(enum) {
            ok: T,
            err: anyerror,

            fn isOk(self: @This()) bool {
                return switch (self) {
                    .ok => true,
                    .err => false,
                };
            }

            fn unwrap(self: @This()) !T {
                return switch (self) {
                    .ok => |value| value,
                    .err => |e| e,
                };
            }

            fn unwrapOr(self: @This(), default: T) T {
                return switch (self) {
                    .ok => |value| value,
                    .err => default,
                };
            }
        };
    }

    fn safeParseInt(str: []const u8) Result(i32) {
        const value = std.fmt.parseInt(i32, str, 10) catch |err| {
            return Result(i32){ .err = err };
        };
        return Result(i32){ .ok = value };
    }

    const test_strings = [_][]const u8{ "123", "abc", "456", "-789" };

    for (test_strings) |str| {
        const result = safeParseInt(str);
        if (result.isOk()) {
            std.debug.print("  '{s}' -> {d}\n", .{ str, result.unwrap() catch unreachable });
        } else {
            std.debug.print("  '{s}' -> Error (using default: {d})\n", .{ str, result.unwrapOr(0) });
        }
    }

    // Retry pattern
    std.debug.print("\nRetry pattern:\n", .{});

    fn unreliableOperation(attempt: u32) !i32 {
        if (attempt < 3) {
            return error.TemporaryFailure;
        }
        return 42;
    }

    fn retryOperation(max_attempts: u32) !i32 {
        var attempt: u32 = 0;
        while (attempt < max_attempts) : (attempt += 1) {
            std.debug.print("  Attempt {d}... ", .{attempt + 1});

            const result = unreliableOperation(attempt) catch |err| {
                std.debug.print("failed ({})\n", .{err});
                if (attempt == max_attempts - 1) return err;
                continue;
            };

            std.debug.print("success!\n", .{});
            return result;
        }
        return error.MaxAttemptsExceeded;
    }

    const retry_result = retryOperation(5) catch |err| {
        std.debug.print("  Final error: {}\n", .{err});
        -1;
    };
    std.debug.print("  Final result: {d}\n", .{retry_result});
}

fn demonstrateErrorTraces() !void {
    std.debug.print("Error return traces:\n", .{});

    const ValidationError = error{
        InvalidInput,
        OutOfRange,
    };

    fn validateAndProcess(value: i32) ValidationError!i32 {
        if (value < 0) {
            std.debug.print("  Validation failed: negative value\n", .{});
            return ValidationError.InvalidInput;
        }
        if (value > 100) {
            std.debug.print("  Validation failed: value too large\n", .{});
            return ValidationError.OutOfRange;
        }
        return processValue(value);
    }

    fn processValue(value: i32) ValidationError!i32 {
        std.debug.print("  Processing value: {d}\n", .{value});
        return value * 2;
    }

    fn handleValue(value: i32) !void {
        std.debug.print("Handling value {d}:\n", .{value});
        const result = validateAndProcess(value) catch |err| {
            std.debug.print("  Error in handleValue: {}\n", .{err});
            return;
        };
        std.debug.print("  Result: {d}\n", .{result});
    }

    // Test different values
    const test_values = [_]i32{ 50, -10, 150 };
    for (test_values) |val| {
        handleValue(val) catch |err| {
            std.debug.print("Top-level error for {d}: {}\n", .{ val, err });
        };
        std.debug.print("\n", .{});
    }
}

// Advanced error handling examples
const AdvancedError = struct {
    // Error with context
    const ErrorWithContext = struct {
        err: anyerror,
        context: []const u8,
        line: u32,

        fn create(err: anyerror, context: []const u8, line: u32) ErrorWithContext {
            return ErrorWithContext{
                .err = err,
                .context = context,
                .line = line,
            };
        }

        fn print(self: ErrorWithContext) void {
            std.debug.print("Error: {} at line {d} - {s}\n", .{ self.err, self.line, self.context });
        }
    };

    // Chain of responsibility for error handling
    const ErrorHandler = struct {
        const HandlerFn = *const fn (anyerror) bool;

        handlers: std.ArrayList(HandlerFn),

        fn init(allocator: std.mem.Allocator) ErrorHandler {
            return ErrorHandler{
                .handlers = std.ArrayList(HandlerFn).init(allocator),
            };
        }

        fn deinit(self: *ErrorHandler) void {
            self.handlers.deinit();
        }

        fn addHandler(self: *ErrorHandler, handler: HandlerFn) !void {
            try self.handlers.append(handler);
        }

        fn handle(self: ErrorHandler, err: anyerror) bool {
            for (self.handlers.items) |handler| {
                if (handler(err)) return true;
            }
            return false;
        }
    };
};

//! Key Takeaways:
//!
//! 1. Errors are values, not exceptions - they must be handled explicitly
//! 2. Use 'try' to propagate errors, 'catch' to handle them
//! 3. Error sets define which errors a function can return
//! 4. '!' before return type means function can return any error
//! 5. Optional types (?T) represent values that might be null
//! 6. 'defer' always executes, 'errdefer' only on error paths
//! 7. Error unions (ErrorSet!Type) combine errors with values
//! 8. Use 'orelse' for default values with optionals
//! 9. Error handling is compile-time checked - no forgotten errors
//! 10. Stack traces help debug error propagation paths
//!
//! Next: 08_pointers_and_memory.zig - Learn about memory management!
