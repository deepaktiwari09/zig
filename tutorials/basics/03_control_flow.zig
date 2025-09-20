//! Tutorial 03: Control Flow in Zig
//!
//! This tutorial covers:
//! - If statements and conditions
//! - While loops
//! - For loops
//! - Switch statements
//! - Break and continue
//! - Unreachable and return
//! - Conditional expressions

const std = @import("std");

pub fn main() !void {
    std.debug.print("=== Zig Control Flow Tutorial ===\n\n", .{});

    // ================================
    // 1. IF STATEMENTS
    // ================================
    std.debug.print("1. If Statements:\n", .{});

    const age = 25;
    const is_adult = true;

    // Basic if statement
    if (age >= 18) {
        std.debug.print("You are an adult!\n", .{});
    }

    // If-else
    if (age < 13) {
        std.debug.print("You are a child\n", .{});
    } else if (age < 18) {
        std.debug.print("You are a teenager\n", .{});
    } else {
        std.debug.print("You are an adult\n", .{});
    }

    // If with multiple conditions
    if (age >= 18 and is_adult) {
        std.debug.print("Confirmed adult status\n", .{});
    }

    // If with OR condition
    const is_weekend = true;
    const is_holiday = false;
    if (is_weekend or is_holiday) {
        std.debug.print("Time to relax!\n", .{});
    }

    std.debug.print("\n", .{});

    // ================================
    // 2. CONDITIONAL EXPRESSIONS
    // ================================
    std.debug.print("2. Conditional Expressions:\n", .{});

    // Ternary-like expression using if
    const status = if (age >= 18) "adult" else "minor";
    std.debug.print("Status: {s}\n", .{status});

    // More complex conditional expression
    const category = if (age < 13) "child" else if (age < 18) "teen" else "adult";
    std.debug.print("Category: {s}\n", .{category});

    // Conditional with computation
    const price = if (age >= 65) 50.0 else if (age < 18) 25.0 else 100.0;
    std.debug.print("Ticket price: ${d:.2}\n", .{price});

    std.debug.print("\n", .{});

    // ================================
    // 3. WHILE LOOPS
    // ================================
    std.debug.print("3. While Loops:\n", .{});

    // Basic while loop
    std.debug.print("Counting up: ");
    var i: i32 = 1;
    while (i <= 5) {
        std.debug.print("{d} ", .{i});
        i += 1;
    }
    std.debug.print("\n", .{});

    // While loop with condition
    std.debug.print("Counting down: ");
    var countdown = 5;
    while (countdown > 0) {
        std.debug.print("{d} ", .{countdown});
        countdown -= 1;
    }
    std.debug.print("Blast off!\n", .{});

    // While loop with break
    std.debug.print("Breaking early: ");
    var counter = 1;
    while (true) {
        std.debug.print("{d} ", .{counter});
        if (counter >= 3) break;
        counter += 1;
    }
    std.debug.print("\n", .{});

    // While loop with continue
    std.debug.print("Odd numbers only: ");
    var num = 1;
    while (num <= 10) {
        if (num % 2 == 0) {
            num += 1;
            continue;
        }
        std.debug.print("{d} ", .{num});
        num += 1;
    }
    std.debug.print("\n", .{});

    std.debug.print("\n", .{});

    // ================================
    // 4. FOR LOOPS
    // ================================
    std.debug.print("4. For Loops:\n", .{});

    // For loop with range
    std.debug.print("Range 0..5: ");
    for (0..5) |index| {
        std.debug.print("{d} ", .{index});
    }
    std.debug.print("\n", .{});

    // For loop with array
    const numbers = [_]i32{ 10, 20, 30, 40, 50 };
    std.debug.print("Array values: ");
    for (numbers) |value| {
        std.debug.print("{d} ", .{value});
    }
    std.debug.print("\n", .{});

    // For loop with index and value
    std.debug.print("Array with indices: ");
    for (numbers, 0..) |value, idx| {
        std.debug.print("[{d}]={d} ", .{ idx, value });
    }
    std.debug.print("\n", .{});

    // For loop with string
    const message = "Zig";
    std.debug.print("String characters: ");
    for (message) |char| {
        std.debug.print("{c} ", .{char});
    }
    std.debug.print("\n", .{});

    // For loop with break and continue
    std.debug.print("Skip even indices: ");
    for (numbers, 0..) |value, idx| {
        if (idx % 2 == 0) continue;
        if (value > 35) break;
        std.debug.print("{d} ", .{value});
    }
    std.debug.print("\n", .{});

    std.debug.print("\n", .{});

    // ================================
    // 5. SWITCH STATEMENTS
    // ================================
    std.debug.print("5. Switch Statements:\n", .{});

    const day = 3;

    // Basic switch
    const day_name = switch (day) {
        1 => "Monday",
        2 => "Tuesday",
        3 => "Wednesday",
        4 => "Thursday",
        5 => "Friday",
        6, 7 => "Weekend", // Multiple values
        else => "Invalid day",
    };
    std.debug.print("Day {d} is {s}\n", .{ day, day_name });

    // Switch with ranges
    const score = 85;
    const grade = switch (score) {
        90...100 => "A",
        80...89 => "B",
        70...79 => "C",
        60...69 => "D",
        else => "F",
    };
    std.debug.print("Score {d} gets grade {s}\n", .{ score, grade });

    // Switch with enum
    const Color = enum { red, green, blue, yellow };
    const current_color = Color.blue;

    const color_description = switch (current_color) {
        .red => "The color of fire",
        .green => "The color of grass",
        .blue => "The color of sky",
        .yellow => "The color of sun",
    };
    std.debug.print("Blue: {s}\n", .{color_description});

    // Switch with computation
    const operation = '+';
    const a = 10;
    const b = 5;

    const result = switch (operation) {
        '+' => a + b,
        '-' => a - b,
        '*' => a * b,
        '/' => if (b != 0) @divFloor(a, b) else 0,
        else => 0,
    };
    std.debug.print("{d} {c} {d} = {d}\n", .{ a, operation, b, result });

    std.debug.print("\n", .{});

    // ================================
    // 6. NESTED CONTROL FLOW
    // ================================
    std.debug.print("6. Nested Control Flow:\n", .{});

    std.debug.print("Multiplication table (partial):\n");
    for (1..4) |row| {
        for (1..4) |col| {
            const product = row * col;
            std.debug.print("{d}x{d}={d:2} ", .{ row, col, product });
        }
        std.debug.print("\n", .{});
    }

    std.debug.print("\n", .{});

    // ================================
    // 7. LABELED BREAKS AND CONTINUES
    // ================================
    std.debug.print("7. Labeled Breaks:\n", .{});

    std.debug.print("Finding first pair that sums to 10:\n");
    outer: for (1..6) |x| {
        for (1..6) |y| {
            if (x + y == 10) {
                std.debug.print("Found: {d} + {d} = 10\n", .{ x, y });
                break :outer; // Break out of both loops
            }
        }
    }

    std.debug.print("\n", .{});

    // ================================
    // 8. CONDITIONAL OPTIONALS
    // ================================
    std.debug.print("8. Optional Handling:\n", .{});

    var maybe_number: ?i32 = 42;

    // If with optional unwrapping
    if (maybe_number) |value| {
        std.debug.print("Value exists: {d}\n", .{value});
    } else {
        std.debug.print("No value\n", .{});
    }

    // Set to null and test again
    maybe_number = null;
    if (maybe_number) |value| {
        std.debug.print("Value exists: {d}\n", .{value});
    } else {
        std.debug.print("No value found\n", .{});
    }

    std.debug.print("\n", .{});

    // ================================
    // 9. ERROR HANDLING CONTROL FLOW
    // ================================
    std.debug.print("9. Error Handling:\n", .{});

    // Function that might fail
    const divide_result = safeDivide(10, 2);
    if (divide_result) |value| {
        std.debug.print("10 / 2 = {d}\n", .{value});
    } else |err| {
        std.debug.print("Error: {}\n", .{err});
    }

    // Test with division by zero
    const divide_by_zero = safeDivide(10, 0);
    if (divide_by_zero) |value| {
        std.debug.print("10 / 0 = {d}\n", .{value});
    } else |err| {
        std.debug.print("Error dividing by zero: {}\n", .{err});
    }

    std.debug.print("\n", .{});

    // Demonstrate more control flow patterns
    try demonstrateAdvancedPatterns();
}

// Helper function for error handling example
fn safeDivide(a: f32, b: f32) !f32 {
    if (b == 0) {
        return error.DivisionByZero;
    }
    return a / b;
}

fn demonstrateAdvancedPatterns() !void {
    std.debug.print("=== Advanced Control Flow Patterns ===\n", .{});

    // ================================
    // WHILE WITH OPTIONAL
    // ================================
    std.debug.print("While with optional:\n", .{});

    var items = [_]?i32{ 1, 2, null, 4, 5 };
    var index: usize = 0;

    while (index < items.len) : (index += 1) {
        if (items[index]) |value| {
            std.debug.print("Item {d}: {d}\n", .{ index, value });
        } else {
            std.debug.print("Item {d}: null\n", .{index});
        }
    }

    std.debug.print("\n", .{});

    // ================================
    // SWITCH WITH CAPTURE
    // ================================
    std.debug.print("Switch with capture:\n", .{});

    const maybe_value: ?i32 = 42;
    const message = switch (maybe_value) {
        null => "No value",
        else => |value| if (value > 0) "Positive" else "Non-positive",
    };
    std.debug.print("Value status: {s}\n", .{message});

    std.debug.print("\n", .{});

    // ================================
    // FOR LOOP WITH MULTIPLE ARRAYS
    // ================================
    std.debug.print("Parallel iteration:\n", .{});

    const names = [_][]const u8{ "Alice", "Bob", "Charlie" };
    const ages_array = [_]i32{ 25, 30, 35 };

    for (names, ages_array) |name, age_val| {
        std.debug.print("{s} is {d} years old\n", .{ name, age_val });
    }

    std.debug.print("\n", .{});

    // ================================
    // COMPTIME CONTROL FLOW
    // ================================
    std.debug.print("Comptime control flow:\n", .{});

    // This switch happens at compile time!
    const build_mode = @import("builtin").mode;
    const optimization_msg = switch (build_mode) {
        .Debug => "Debug mode - no optimization",
        .ReleaseSafe => "Release safe - optimized with safety",
        .ReleaseFast => "Release fast - maximum optimization",
        .ReleaseSmall => "Release small - optimize for size",
    };
    std.debug.print("{s}\n", .{optimization_msg});

    // Comptime if
    const should_print_debug = true;
    if (comptime should_print_debug) {
        std.debug.print("This is a compile-time debug message\n", .{});
    }

    std.debug.print("\n", .{});
}

//! Key Takeaways:
//!
//! 1. If statements can be used as expressions to return values
//! 2. While loops are good for unknown iteration counts
//! 3. For loops are perfect for known ranges and collections
//! 4. Switch statements are exhaustive and support ranges
//! 5. Use labeled breaks to exit nested loops
//! 6. Optional unwrapping with if (optional) |value|
//! 7. Error handling with if (result) |value| else |err|
//! 8. Comptime control flow happens at compile time
//! 9. Continue skips to next iteration, break exits the loop
//! 10. Switch statements must handle all possible cases
//!
//! Next: 04_functions.zig - Learn about defining and calling functions!
