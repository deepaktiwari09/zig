//! Tutorial 04: Functions in Zig
//!
//! This tutorial covers:
//! - Function definition and syntax
//! - Parameters and return types
//! - Function overloading and generics
//! - Local vs global functions
//! - Inline functions
//! - Function pointers
//! - Recursive functions
//! - Error returning functions

const std = @import("std");

pub fn main() !void {
    std.debug.print("=== Zig Functions Tutorial ===\n\n", .{});

    // ================================
    // 1. BASIC FUNCTION CALLS
    // ================================
    std.debug.print("1. Basic Function Calls:\n", .{});

    // Call a simple function
    greet();

    // Call function with parameters
    greetPerson("Alice");

    // Call function that returns a value
    const sum = add(5, 3);
    std.debug.print("5 + 3 = {d}\n", .{sum});

    // Call function with multiple return values
    const math_result = performMath(10, 4);
    std.debug.print("Math results: sum={d}, diff={d}, prod={d}\n",
                   .{math_result.sum, math_result.difference, math_result.product});

    std.debug.print("\n", .{});

    // ================================
    // 2. FUNCTIONS WITH DIFFERENT PARAMETER TYPES
    // ================================
    std.debug.print("2. Different Parameter Types:\n", .{});

    // Function with multiple parameter types
    displayPersonInfo("Bob", 25, 175.5, true);

    // Function with array parameter
    const numbers = [_]i32{1, 2, 3, 4, 5};
    const array_sum = sumArray(numbers[0..]);
    std.debug.print("Array sum: {d}\n", .{array_sum});

    // Function with optional parameter (simulated)
    printNumber(42);
    printNumber(null);

    std.debug.print("\n", .{});

    // ================================
    // 3. FUNCTIONS WITH ERROR HANDLING
    // ================================
    std.debug.print("3. Error Handling Functions:\n", .{});

    // Function that can return an error
    const divide_result = safeDivision(10, 2) catch |err| {
        std.debug.print("Error: {}\n", .{err});
        return;
    };
    std.debug.print("10 / 2 = {d}\n", .{divide_result});

    // Handle division by zero
    const divide_by_zero = safeDivision(10, 0) catch |err| {
        std.debug.print("Caught error: {}\n", .{err});
        0 // Default value
    };
    std.debug.print("10 / 0 = {d} (default)\n", .{divide_by_zero});

    // Using try for error propagation
    try demonstrateErrorPropagation();

    std.debug.print("\n", .{});

    // ================================
    // 4. GENERIC FUNCTIONS
    // ================================
    std.debug.print("4. Generic Functions:\n", .{});

    // Generic function with different types
    const max_int = maximum(i32, 10, 20);
    const max_float = maximum(f32, 3.14, 2.71);
    std.debug.print("Max integers: {d}\n", .{max_int});
    std.debug.print("Max floats: {d}\n", .{max_float});

    // Generic function with slices
    const int_array = [_]i32{5, 2, 8, 1, 9};
    const float_array = [_]f32{5.5, 2.2, 8.8, 1.1, 9.9};

    std.debug.print("Min integer: {d}\n", .{findMinimum(i32, int_array[0..]));
    std.debug.print("Min float: {d}\n", .{findMinimum(f32, float_array[0..]));

    std.debug.print("\n", .{});

    // ================================
    // 5. FUNCTION POINTERS
    // ================================
    std.debug.print("5. Function Pointers:\n", .{});

    // Function pointer type
    const MathOperation = fn(i32, i32) i32;

    // Array of function pointers
    const operations = [_]MathOperation{add, subtract, multiply};
    const operation_names = [_][]const u8{"add", "subtract", "multiply"};

    const x = 12;
    const y = 4;

    for (operations, operation_names) |op, name| {
        const result = op(x, y);
        std.debug.print("{d} {s} {d} = {d}\n", .{x, name, y, result});
    }

    // Higher-order function
    const doubled_numbers = applyToArray(int_array[0..], double);
    std.debug.print("Doubled: ");
    for (doubled_numbers) |num| {
        std.debug.print("{d} ", .{num});
    }
    std.debug.print("\n", .{});

    std.debug.print("\n", .{});

    // ================================
    // 6. RECURSIVE FUNCTIONS
    // ================================
    std.debug.print("6. Recursive Functions:\n", .{});

    // Factorial
    const fact_5 = factorial(5);
    std.debug.print("5! = {d}\n", .{fact_5});

    // Fibonacci
    std.debug.print("Fibonacci sequence: ");
    for (0..10) |i| {
        std.debug.print("{d} ", .{fibonacci(@intCast(i))});
    }
    std.debug.print("\n", .{});

    // Binary search
    const sorted_array = [_]i32{1, 3, 5, 7, 9, 11, 13, 15};
    const search_result = binarySearch(sorted_array[0..], 7);
    if (search_result) |index| {
        std.debug.print("Found 7 at index {d}\n", .{index});
    } else {
        std.debug.print("7 not found\n", .{});
    }

    std.debug.print("\n", .{});

    // ================================
    // 7. INLINE FUNCTIONS
    // ================================
    std.debug.print("7. Inline Functions:\n", .{});

    const fast_result = fastSquare(5);
    std.debug.print("Fast square of 5: {d}\n", .{fast_result});

    std.debug.print("\n", .{});

    // ================================
    // 8. COMPTIME FUNCTIONS
    // ================================
    std.debug.print("8. Comptime Functions:\n", .{});

    // This calculation happens at compile time
    const comptime_result = comptime comptimeFactorial(5);
    std.debug.print("Comptime 5!: {d}\n", .{comptime_result});

    // Generate array at compile time
    const comptime_array = comptime generateArray(5);
    std.debug.print("Comptime array: ");
    for (comptime_array) |val| {
        std.debug.print("{d} ", .{val});
    }
    std.debug.print("\n", .{});

    std.debug.print("\n", .{});

    // ================================
    // 9. VARIADIC-LIKE FUNCTIONS (using arrays)
    // ================================
    std.debug.print("9. Variadic-like Functions:\n", .{});

    const nums1 = [_]i32{1, 2, 3};
    const nums2 = [_]i32{4, 5, 6, 7, 8};

    std.debug.print("Sum of [1,2,3]: {d}\n", .{sumVariadic(nums1[0..])});
    std.debug.print("Sum of [4,5,6,7,8]: {d}\n", .{sumVariadic(nums2[0..])});

    std.debug.print("\n", .{});

    // ================================
    // 10. NESTED FUNCTIONS (Not directly supported, but closures)
    // ================================
    std.debug.print("10. Function Scope and Closures:\n", .{});

    demonstrateFunctionScope();
}

// ================================
// BASIC FUNCTIONS
// ================================

fn greet() void {
    std.debug.print("Hello from a function!\n", .{});
}

fn greetPerson(name: []const u8) void {
    std.debug.print("Hello, {s}!\n", .{name});
}

fn add(a: i32, b: i32) i32 {
    return a + b;
}

fn subtract(a: i32, b: i32) i32 {
    return a - b;
}

fn multiply(a: i32, b: i32) i32 {
    return a * b;
}

// Function returning a struct
const MathResult = struct {
    sum: i32,
    difference: i32,
    product: i32,
};

fn performMath(a: i32, b: i32) MathResult {
    return MathResult{
        .sum = a + b,
        .difference = a - b,
        .product = a * b,
    };
}

// ================================
// FUNCTIONS WITH DIFFERENT PARAMETERS
// ================================

fn displayPersonInfo(name: []const u8, age: u32, height: f32, is_student: bool) void {
    std.debug.print("Person: {s}, Age: {d}, Height: {d:.1}cm, Student: {}\n",
                   .{name, age, height, is_student});
}

fn sumArray(arr: []const i32) i32 {
    var total: i32 = 0;
    for (arr) |value| {
        total += value;
    }
    return total;
}

fn printNumber(maybe_num: ?i32) void {
    if (maybe_num) |num| {
        std.debug.print("Number: {d}\n", .{num});
    } else {
        std.debug.print("Number: null\n", .{});
    }
}

// ================================
// ERROR HANDLING FUNCTIONS
// ================================

const DivisionError = error{
    DivisionByZero,
};

fn safeDivision(a: f32, b: f32) DivisionError!f32 {
    if (b == 0) {
        return DivisionError.DivisionByZero;
    }
    return a / b;
}

fn demonstrateErrorPropagation() !void {
    std.debug.print("Testing error propagation:\n", .{});

    const result1 = try safeDivision(15, 3);
    std.debug.print("15 / 3 = {d}\n", .{result1});

    // This would propagate the error if uncommented:
    // const result2 = try safeDivision(15, 0);
}

// ================================
// GENERIC FUNCTIONS
// ================================

fn maximum(comptime T: type, a: T, b: T) T {
    return if (a > b) a else b;
}

fn findMinimum(comptime T: type, arr: []const T) T {
    if (arr.len == 0) @panic("Empty array");

    var min_val = arr[0];
    for (arr[1..]) |val| {
        if (val < min_val) {
            min_val = val;
        }
    }
    return min_val;
}

// ================================
// HIGHER-ORDER FUNCTIONS
// ================================

fn double(x: i32) i32 {
    return x * 2;
}

fn applyToArray(arr: []const i32, func: fn(i32) i32) [5]i32 {
    var result: [5]i32 = undefined;
    for (arr, 0..) |val, i| {
        if (i >= result.len) break;
        result[i] = func(val);
    }
    return result;
}

// ================================
// RECURSIVE FUNCTIONS
// ================================

fn factorial(n: u32) u64 {
    if (n <= 1) return 1;
    return n * factorial(n - 1);
}

fn fibonacci(n: u32) u64 {
    if (n <= 1) return n;
    return fibonacci(n - 1) + fibonacci(n - 2);
}

fn binarySearch(arr: []const i32, target: i32) ?usize {
    return binarySearchHelper(arr, target, 0, arr.len);
}

fn binarySearchHelper(arr: []const i32, target: i32, left: usize, right: usize) ?usize {
    if (left >= right) return null;

    const mid = left + (right - left) / 2;

    if (arr[mid] == target) {
        return mid;
    } else if (arr[mid] > target) {
        return binarySearchHelper(arr, target, left, mid);
    } else {
        return binarySearchHelper(arr, target, mid + 1, right);
    }
}

// ================================
// INLINE FUNCTIONS
// ================================

inline fn fastSquare(x: i32) i32 {
    return x * x;
}

// ================================
// COMPTIME FUNCTIONS
// ================================

fn comptimeFactorial(comptime n: u32) u64 {
    if (n <= 1) return 1;
    return n * comptimeFactorial(n - 1);
}

fn generateArray(comptime size: u32) [size]u32 {
    var arr: [size]u32 = undefined;
    for (0..size) |i| {
        arr[i] = @intCast(i * i);
    }
    return arr;
}

// ================================
// VARIADIC-LIKE FUNCTIONS
// ================================

fn sumVariadic(numbers: []const i32) i32 {
    var total: i32 = 0;
    for (numbers) |num| {
        total += num;
    }
    return total;
}

// ================================
// SCOPE DEMONSTRATION
// ================================

fn demonstrateFunctionScope() void {
    std.debug.print("Function scope demonstration:\n", .{});

    const outer_value = 100;

    const LocalStruct = struct {
        fn innerFunction(multiplier: i32) i32 {
            return outer_value * multiplier; // Can access outer scope
        }
    };

    const result = LocalStruct.innerFunction(2);
    std.debug.print("Outer value {d} * 2 = {d}\n", .{outer_value, result});
}

// ================================
// FUNCTION WITH DEFAULT-LIKE BEHAVIOR
// ================================

const Point = struct {
    x: f32,
    y: f32,

    // Method on struct
    fn distance(self: Point, other: Point) f32 {
        const dx = self.x - other.x;
        const dy = self.y - other.y;
        return @sqrt(dx * dx + dy * dy);
    }

    // Static method
    fn origin() Point {
        return Point{ .x = 0, .y = 0 };
    }
};

// Function that creates and uses methods
fn demonstrateMethodCalls() void {
    const p1 = Point{ .x = 0, .y = 0 };
    const p2 = Point{ .x = 3, .y = 4 };
    const origin = Point.origin();

    std.debug.print("Distance between points: {d}\n", .{p1.distance(p2)});
    std.debug.print("Origin: ({d}, {d})\n", .{origin.x, origin.y});
}

//! Key Takeaways:
//!
//! 1. Functions are defined with 'fn' keyword
//! 2. Parameters have explicit types, return type comes after parentheses
//! 3. Use 'pub' to make functions public (callable from other files)
//! 4. Error union types (!T) allow functions to return errors
//! 5. Generic functions use 'comptime' parameters for types
//! 6. Function pointers enable higher-order programming
//! 7. Recursive functions work naturally but watch stack limits
//! 8. Inline functions are expanded at call sites for performance
//! 9. Comptime functions execute at compile time
//! 10. Methods are functions that take 'self' as first parameter
//!
//! Next: 05_arrays_and_slices.zig - Learn about collections and data structures!
