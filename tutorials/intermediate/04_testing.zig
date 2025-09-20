//! Tutorial 12: Testing in Zig
//!
//! This tutorial covers:
//! - Zig's built-in testing framework
//! - Writing unit tests with test blocks
//! - Test organization and naming conventions
//! - Assertions and test utilities
//! - Testing error conditions
//! - Property-based testing concepts
//! - Test coverage and best practices
//! - Integration testing patterns

const std = @import("std");
const testing = std.testing;
const expect = testing.expect;
const expectEqual = testing.expectEqual;
const expectError = testing.expectError;
const expectEqualStrings = testing.expectEqualStrings;

pub fn main() !void {
    std.debug.print("=== Zig Testing Tutorial ===\n\n");
    std.debug.print("Run tests with: zig test 04_testing.zig\n");
    std.debug.print("This file demonstrates testing patterns and best practices.\n\n");

    // Show some examples that can be tested
    demonstrateTestableCode();
}

fn demonstrateTestableCode() void {
    std.debug.print("1. Basic Functions to Test:\n");

    const result = add(5, 3);
    std.debug.print("add(5, 3) = {d}\n", .{result});

    const factorial_result = factorial(5);
    std.debug.print("factorial(5) = {d}\n", .{factorial_result});

    const is_even = isEven(42);
    std.debug.print("isEven(42) = {}\n", .{is_even});
}

// ================================
// FUNCTIONS TO TEST
// ================================

/// Simple addition function
pub fn add(a: i32, b: i32) i32 {
    return a + b;
}

/// Factorial calculation
pub fn factorial(n: u32) u64 {
    if (n <= 1) return 1;
    return n * factorial(n - 1);
}

/// Check if number is even
pub fn isEven(n: i32) bool {
    return n % 2 == 0;
}

/// Safe division that can return an error
pub fn safeDivide(a: f32, b: f32) !f32 {
    if (b == 0.0) return error.DivisionByZero;
    return a / b;
}

/// String utilities
pub fn countWords(text: []const u8) u32 {
    var count: u32 = 0;
    var in_word = false;

    for (text) |char| {
        if (char == ' ' or char == '\t' or char == '\n') {
            in_word = false;
        } else if (!in_word) {
            in_word = true;
            count += 1;
        }
    }

    return count;
}

/// Convert string to uppercase (in-place)
pub fn toUppercase(buffer: []u8) void {
    for (buffer) |*char| {
        if (char.* >= 'a' and char.* <= 'z') {
            char.* = char.* - ('a' - 'A');
        }
    }
}

/// A simple stack data structure for testing
pub fn Stack(comptime T: type) type {
    return struct {
        items: std.ArrayList(T),

        const Self = @This();

        pub fn init(allocator: std.mem.Allocator) Self {
            return Self{
                .items = std.ArrayList(T).init(allocator),
            };
        }

        pub fn deinit(self: *Self) void {
            self.items.deinit();
        }

        pub fn push(self: *Self, item: T) !void {
            try self.items.append(item);
        }

        pub fn pop(self: *Self) ?T {
            return self.items.popOrNull();
        }

        pub fn peek(self: *const Self) ?T {
            if (self.items.items.len == 0) return null;
            return self.items.items[self.items.items.len - 1];
        }

        pub fn isEmpty(self: *const Self) bool {
            return self.items.items.len == 0;
        }

        pub fn size(self: *const Self) usize {
            return self.items.items.len;
        }
    };
}

// ================================
// BASIC UNIT TESTS
// ================================

test "basic arithmetic tests" {
    // Test addition
    try expectEqual(@as(i32, 8), add(5, 3));
    try expectEqual(@as(i32, 0), add(-5, 5));
    try expectEqual(@as(i32, -8), add(-3, -5));

    // Test with edge cases
    try expectEqual(@as(i32, std.math.maxInt(i32)), add(std.math.maxInt(i32) - 1, 1));
}

test "factorial tests" {
    try expectEqual(@as(u64, 1), factorial(0));
    try expectEqual(@as(u64, 1), factorial(1));
    try expectEqual(@as(u64, 2), factorial(2));
    try expectEqual(@as(u64, 6), factorial(3));
    try expectEqual(@as(u64, 24), factorial(4));
    try expectEqual(@as(u64, 120), factorial(5));

    // Test larger factorial
    try expectEqual(@as(u64, 3628800), factorial(10));
}

test "even number detection" {
    // Test even numbers
    try expect(isEven(0));
    try expect(isEven(2));
    try expect(isEven(42));
    try expect(isEven(-4));

    // Test odd numbers
    try expect(!isEven(1));
    try expect(!isEven(3));
    try expect(!isEven(41));
    try expect(!isEven(-3));
}

// ================================
// ERROR TESTING
// ================================

test "safe division success cases" {
    try expectEqual(@as(f32, 2.0), try safeDivide(10.0, 5.0));
    try expectEqual(@as(f32, -2.0), try safeDivide(-10.0, 5.0));
    try expectEqual(@as(f32, 0.5), try safeDivide(1.0, 2.0));
}

test "safe division error cases" {
    try expectError(error.DivisionByZero, safeDivide(10.0, 0.0));
    try expectError(error.DivisionByZero, safeDivide(-5.0, 0.0));
    try expectError(error.DivisionByZero, safeDivide(0.0, 0.0));
}

// ================================
// STRING TESTING
// ================================

test "word counting" {
    try expectEqual(@as(u32, 0), countWords(""));
    try expectEqual(@as(u32, 1), countWords("hello"));
    try expectEqual(@as(u32, 2), countWords("hello world"));
    try expectEqual(@as(u32, 3), countWords("one two three"));
    try expectEqual(@as(u32, 4), countWords("  spaced   out  words  "));
    try expectEqual(@as(u32, 1), countWords("\t\ntabbed\n\t"));
}

test "uppercase conversion" {
    var buffer1 = [_]u8{'h', 'e', 'l', 'l', 'o'};
    toUppercase(&buffer1);
    try expectEqualStrings("HELLO", &buffer1);

    var buffer2 = [_]u8{'M', 'i', 'X', 'e', 'D', 'c', 'A', 's', 'E'};
    toUppercase(&buffer2);
    try expectEqualStrings("MIXEDCASE", &buffer2);

    var buffer3 = [_]u8{'1', '2', '3', '!', '@', '#'};
    toUppercase(&buffer3);
    try expectEqualStrings("123!@#", &buffer3); // Should remain unchanged
}

// ================================
// DATA STRUCTURE TESTING
// ================================

test "stack basic operations" {
    var stack = Stack(i32).init(testing.allocator);
    defer stack.deinit();

    // Test empty stack
    try expect(stack.isEmpty());
    try expectEqual(@as(usize, 0), stack.size());
    try expectEqual(@as(?i32, null), stack.peek());
    try expectEqual(@as(?i32, null), stack.pop());

    // Test push and peek
    try stack.push(42);
    try expect(!stack.isEmpty());
    try expectEqual(@as(usize, 1), stack.size());
    try expectEqual(@as(?i32, 42), stack.peek());

    // Test multiple pushes
    try stack.push(100);
    try stack.push(200);
    try expectEqual(@as(usize, 3), stack.size());
    try expectEqual(@as(?i32, 200), stack.peek());

    // Test pop operations
    try expectEqual(@as(?i32, 200), stack.pop());
    try expectEqual(@as(?i32, 100), stack.pop());
    try expectEqual(@as(?i32, 42), stack.pop());
    try expectEqual(@as(?i32, null), stack.pop());

    try expect(stack.isEmpty());
}

test "stack with strings" {
    var stack = Stack([]const u8).init(testing.allocator);
    defer stack.deinit();

    try stack.push("first");
    try stack.push("second");
    try stack.push("third");

    try expectEqualStrings("third", stack.peek().?);
    try expectEqualStrings("third", stack.pop().?);
    try expectEqualStrings("second", stack.pop().?);
    try expectEqualStrings("first", stack.pop().?);
}

// ================================
// PROPERTY-BASED TESTING CONCEPTS
// ================================

test "addition properties" {
    // Commutative property: a + b = b + a
    const a = 5;
    const b = 3;
    try expectEqual(add(a, b), add(b, a));

    // Associative property: (a + b) + c = a + (b + c)
    const c = 7;
    try expectEqual(add(add(a, b), c), add(a, add(b, c)));

    // Identity property: a + 0 = a
    try expectEqual(a, add(a, 0));
    try expectEqual(a, add(0, a));
}

test "factorial properties" {
    // factorial(n) should always be positive for n >= 0
    for (0..10) |i| {
        const result = factorial(@intCast(i));
        try expect(result > 0);
    }

    // factorial(n) should be greater than factorial(n-1) for n > 1
    for (2..10) |i| {
        const n = @as(u32, @intCast(i));
        try expect(factorial(n) > factorial(n - 1));
    }

    // factorial(n) should equal n * factorial(n-1)
    for (2..8) |i| {
        const n = @as(u32, @intCast(i));
        try expectEqual(n * factorial(n - 1), factorial(n));
    }
}

// ================================
// PARAMETERIZED TESTS
// ================================

test "isEven with multiple test cases" {
    const TestCase = struct {
        input: i32,
        expected: bool,
    };

    const test_cases = [_]TestCase{
        .{ .input = 0, .expected = true },
        .{ .input = 1, .expected = false },
        .{ .input = 2, .expected = true },
        .{ .input = -2, .expected = true },
        .{ .input = -3, .expected = false },
        .{ .input = 100, .expected = true },
        .{ .input = 101, .expected = false },
    };

    for (test_cases) |test_case| {
        try expectEqual(test_case.expected, isEven(test_case.input));
    }
}

test "word counting with various inputs" {
    const TestCase = struct {
        input: []const u8,
        expected: u32,
    };

    const test_cases = [_]TestCase{
        .{ .input = "", .expected = 0 },
        .{ .input = " ", .expected = 0 },
        .{ .input = "a", .expected = 1 },
        .{ .input = "hello world", .expected = 2 },
        .{ .input = "  hello   world  ", .expected = 2 },
        .{ .input = "one\ttwo\nthree", .expected = 3 },
        .{ .input = "single", .expected = 1 },
    };

    for (test_cases) |test_case| {
        try expectEqual(test_case.expected, countWords(test_case.input));
    }
}

// ================================
// INTEGRATION TESTS
// ================================

test "stack integration with factorial" {
    var stack = Stack(u64).init(testing.allocator);
    defer stack.deinit();

    // Push factorials onto stack
    for (0..6) |i| {
        try stack.push(factorial(@intCast(i)));
    }

    // Verify they come off in reverse order
    try expectEqual(@as(?u64, 120), stack.pop()); // 5!
    try expectEqual(@as(?u64, 24), stack.pop());  // 4!
    try expectEqual(@as(?u64, 6), stack.pop());   // 3!
    try expectEqual(@as(?u64, 2), stack.pop());   // 2!
    try expectEqual(@as(?u64, 1), stack.pop());   // 1!
    try expectEqual(@as(?u64, 1), stack.pop());   // 0!
}

// ================================
// TESTING HELPERS AND UTILITIES
// ================================

/// Custom assertion for approximate equality of floating point numbers
fn expectApproxEqual(expected: f32, actual: f32, tolerance: f32) !void {
    const diff = @abs(expected - actual);
    if (diff > tolerance) {
        std.debug.print("Expected {d}, got {d}, difference {d} exceeds tolerance {d}\n",
                       .{ expected, actual, diff, tolerance });
        return error.TestExpectedApproxEqual;
    }
}

test "custom floating point assertion" {
    try expectApproxEqual(1.0, 1.0001, 0.001);
    try expectApproxEqual(3.14159, 3.14160, 0.0001);

    // This would fail:
    // try expectApproxEqual(1.0, 1.1, 0.05);
}

/// Helper to test that a function panics
fn expectPanic(comptime func: anytype, args: anytype) !void {
    _ = func;
    _ = args;
    // Note: In real code, you'd need more sophisticated panic testing
    // This is just a conceptual example
}

// ================================
// BENCHMARK TESTS
// ================================

test "factorial performance comparison" {
    const iterations = 1000;

    var timer = try std.time.Timer.start();

    // Measure recursive factorial
    const start_recursive = timer.lap();
    for (0..iterations) |_| {
        _ = factorial(10);
    }
    const recursive_time = timer.lap() - start_recursive;

    // Measure iterative factorial (if we had one)
    const start_iterative = timer.lap();
    for (0..iterations) |_| {
        _ = factorialIterative(10);
    }
    const iterative_time = timer.lap() - start_iterative;

    std.debug.print("Recursive: {d}ns, Iterative: {d}ns\n",
                   .{ recursive_time, iterative_time });

    // Just verify both produce same results
    try expectEqual(factorial(10), factorialIterative(10));
}

fn factorialIterative(n: u32) u64 {
    var result: u64 = 1;
    var i: u32 = 2;
    while (i <= n) : (i += 1) {
        result *= i;
    }
    return result;
}

// ================================
// TEST ORGANIZATION EXAMPLES
// ================================

// Group related tests with descriptive names
test "math operations: addition edge cases" {
    // Test overflow behavior (would need more careful handling in real code)
    try expectEqual(@as(i32, std.math.minInt(i32)), add(std.math.maxInt(i32), 1));
}

test "math operations: addition with zero" {
    try expectEqual(@as(i32, 5), add(5, 0));
    try expectEqual(@as(i32, 5), add(0, 5));
    try expectEqual(@as(i32, 0), add(0, 0));
}

test "data structures: stack memory management" {
    // Test that stack properly manages memory
    var stack = Stack(i32).init(testing.allocator);
    defer stack.deinit();

    // Push many items
    for (0..1000) |i| {
        try stack.push(@intCast(i));
    }

    // Verify size
    try expectEqual(@as(usize, 1000), stack.size());

    // Pop all items
    for (0..1000) |_| {
        _ = stack.pop();
    }

    try expect(stack.isEmpty());
}

// ================================
// MOCK AND STUB EXAMPLES
// ================================

const FileSystem = struct {
    readFile: *const fn([]const u8) []const u8,
    writeFile: *const fn([]const u8, []const u8) bool,

    pub fn processFile(self: FileSystem, filename: []const u8) []const u8 {
        const content = self.readFile(filename);
        return content; // Simple processing
    }
};

fn mockReadFile(filename: []const u8) []const u8 {
    _ = filename;
    return "mock file content";
}

fn mockWriteFile(filename: []const u8, content: []const u8) bool {
    _ = filename;
    _ = content;
    return true;
}

test "file system mocking" {
    const mock_fs = FileSystem{
        .readFile = mockReadFile,
        .writeFile = mockWriteFile,
    };

    const result = mock_fs.processFile("test.txt");
    try expectEqualStrings("mock file content", result);
}

//! Key Testing Takeaways:
//!
//! 1. Use `test "name" { }` blocks for unit tests
//! 2. Import std.testing for assertion functions
//! 3. Run tests with `zig test filename.zig`
//! 4. Test both success and error cases
//! 5. Use expectEqual, expect, expectError for assertions
//! 6. Write property-based tests to verify invariants
//! 7. Use parameterized tests for multiple inputs
//! 8. Test edge cases and boundary conditions
//! 9. Mock dependencies for isolated testing
//! 10. Group related tests with descriptive names
//!
//! Test Organization Tips:
//! - One test file per module/feature
//! - Use descriptive test names
//! - Test public interfaces thoroughly
//! - Include both positive and negative test cases
//! - Write integration tests for complex interactions
//!
//! Next: 05_modules.zig - Learn about organizing code into modules!
