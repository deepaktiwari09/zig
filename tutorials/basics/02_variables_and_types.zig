//! Tutorial 02: Variables and Types in Zig
//!
//! This tutorial covers:
//! - Variable declaration with var and const
//! - Zig's built-in types
//! - Type inference
//! - Mutability
//! - Type coercion and casting
//! - Comptime variables

const std = @import("std");

pub fn main() !void {
    std.debug.print("=== Zig Variables and Types Tutorial ===\n\n", .{});

    // ================================
    // 1. VARIABLE DECLARATION
    // ================================
    std.debug.print("1. Variable Declaration:\n", .{});

    // var = mutable variable (can be changed)
    var mutable_number: i32 = 42;
    std.debug.print("Original value: {d}\n", .{mutable_number});

    mutable_number = 100; // OK - we can change it
    std.debug.print("Changed value: {d}\n", .{mutable_number});

    // const = immutable variable (cannot be changed after initialization)
    const immutable_number: i32 = 42;
    std.debug.print("Constant value: {d}\n", .{immutable_number});
    // immutable_number = 100; // ERROR! Cannot modify const variable

    std.debug.print("\n", .{});

    // ================================
    // 2. TYPE INFERENCE
    // ================================
    std.debug.print("2. Type Inference:\n", .{});

    // Zig can infer types automatically
    var inferred_int = 42; // Zig infers this as comptime_int
    var inferred_float = 3.14; // Zig infers this as comptime_float
    var inferred_string = "Hello"; // Zig infers this as *const [5:0]u8

    std.debug.print("Inferred int: {d}\n", .{inferred_int});
    std.debug.print("Inferred float: {d}\n", .{inferred_float});
    std.debug.print("Inferred string: {s}\n", .{inferred_string});

    std.debug.print("\n", .{});

    // ================================
    // 3. INTEGER TYPES
    // ================================
    std.debug.print("3. Integer Types:\n", .{});

    // Signed integers (can be negative)
    var i8_var: i8 = -128; // 8-bit signed (-128 to 127)
    var i16_var: i16 = -32768; // 16-bit signed
    var i32_var: i32 = -2147483648; // 32-bit signed
    var i64_var: i64 = -9223372036854775808; // 64-bit signed

    std.debug.print("i8: {d}, i16: {d}, i32: {d}, i64: {d}\n", .{ i8_var, i16_var, i32_var, i64_var });

    // Unsigned integers (only positive)
    var u8_var: u8 = 255; // 8-bit unsigned (0 to 255)
    var u16_var: u16 = 65535; // 16-bit unsigned
    var u32_var: u32 = 4294967295; // 32-bit unsigned
    var u64_var: u64 = 18446744073709551615; // 64-bit unsigned

    std.debug.print("u8: {d}, u16: {d}, u32: {d}, u64: {d}\n", .{ u8_var, u16_var, u32_var, u64_var });

    // Special integer types
    var usize_var: usize = 1000; // Pointer-sized unsigned integer
    var isize_var: isize = -1000; // Pointer-sized signed integer

    std.debug.print("usize: {d}, isize: {d}\n", .{ usize_var, isize_var });

    // Arbitrary bit-width integers (Zig specialty!)
    var i3_var: i3 = -4; // 3-bit signed integer (-4 to 3)
    var u3_var: u3 = 7; // 3-bit unsigned integer (0 to 7)

    std.debug.print("i3: {d}, u3: {d}\n", .{ i3_var, u3_var });

    std.debug.print("\n", .{});

    // ================================
    // 4. FLOATING POINT TYPES
    // ================================
    std.debug.print("4. Floating Point Types:\n", .{});

    var f16_var: f16 = 3.14; // 16-bit float
    var f32_var: f32 = 3.14159; // 32-bit float (single precision)
    var f64_var: f64 = 3.141592653589793; // 64-bit float (double precision)
    var f80_var: f80 = 3.141592653589793238; // 80-bit float (extended precision)
    var f128_var: f128 = 3.14159265358979323846264338327950288; // 128-bit float (quadruple precision)

    std.debug.print("f16: {d:.3}\n", .{f16_var});
    std.debug.print("f32: {d:.5}\n", .{f32_var});
    std.debug.print("f64: {d:.10}\n", .{f64_var});
    std.debug.print("f80: {d:.15}\n", .{f80_var});
    std.debug.print("f128: {d:.20}\n", .{f128_var});

    std.debug.print("\n", .{});

    // ================================
    // 5. BOOLEAN TYPE
    // ================================
    std.debug.print("5. Boolean Type:\n", .{});

    var is_true: bool = true;
    var is_false: bool = false;

    std.debug.print("True: {}, False: {}\n", .{ is_true, is_false });

    // Boolean operations
    std.debug.print("AND: {} and {} = {}\n", .{ is_true, is_false, is_true and is_false });
    std.debug.print("OR: {} or {} = {}\n", .{ is_true, is_false, is_true or is_false });
    std.debug.print("NOT: not {} = {}\n", .{ is_true, !is_true });

    std.debug.print("\n", .{});

    // ================================
    // 6. CHARACTER TYPE
    // ================================
    std.debug.print("6. Character Type:\n", .{});

    var char_a: u8 = 'A'; // Characters are just u8 values
    var char_z: u8 = 'Z';
    var char_newline: u8 = '\n';

    std.debug.print("Char as number: {d}, as char: {c}\n", .{ char_a, char_a });
    std.debug.print("Char range: {c} to {c}\n", .{ char_a, char_z });

    // Unicode characters (need u21 for full Unicode)
    var unicode_char: u21 = '🦎'; // Zig mascot!
    std.debug.print("Unicode: {} (value: {d})\n", .{ unicode_char, unicode_char });

    std.debug.print("\n", .{});

    // ================================
    // 7. STRING TYPES
    // ================================
    std.debug.print("7. String Types:\n", .{});

    // String literals are null-terminated arrays of u8
    const string_literal = "Hello, Zig!";
    std.debug.print("String literal: {s}\n", .{string_literal});
    std.debug.print("String type: {}\n", .{@TypeOf(string_literal)});

    // Byte arrays
    const byte_array: [5]u8 = [_]u8{ 'H', 'e', 'l', 'l', 'o' };
    std.debug.print("Byte array: {s}\n", .{byte_array});

    // Multi-line strings
    const multiline_string =
        \\This is a
        \\multi-line
        \\string in Zig!
    ;
    std.debug.print("Multiline:\n{s}\n", .{multiline_string});

    std.debug.print("\n", .{});

    // ================================
    // 8. VOID AND NORETURN
    // ================================
    std.debug.print("8. Special Types:\n", .{});

    // void - represents no value
    const void_value: void = {};
    std.debug.print("Void size: {d} bytes\n", .{@sizeOf(void)});

    // noreturn - for functions that never return (like exit() or infinite loops)
    // We can't demonstrate this easily, but here's the concept:
    // fn panic() noreturn {
    //     while (true) {}
    // }

    std.debug.print("\n", .{});

    // ================================
    // 9. TYPE COERCION
    // ================================
    std.debug.print("9. Type Coercion:\n", .{});

    // Zig performs some automatic type coercion
    var small_int: u8 = 100;
    var big_int: u32 = small_int; // u8 can coerce to u32 (widening)

    std.debug.print("Small: {d}, Big: {d}\n", .{ small_int, big_int });

    // Explicit casting with @intCast
    var large_value: u32 = 300;
    var small_value: u8 = @intCast(large_value); // Explicit cast (be careful!)

    std.debug.print("Large: {d}, Casted to small: {d}\n", .{ large_value, small_value });

    std.debug.print("\n", .{});

    // ================================
    // 10. COMPTIME VARIABLES
    // ================================
    std.debug.print("10. Comptime Variables:\n", .{});

    // comptime variables are evaluated at compile time
    comptime var comptime_value = 42;
    comptime_value += 8; // This happens at compile time!

    std.debug.print("Comptime value: {d}\n", .{comptime_value});

    // You can use comptime for type selection
    const IntType = if (comptime_value > 50) u64 else u32;
    var typed_var: IntType = 1000;
    std.debug.print("Conditionally typed variable: {d} (type: {})\n", .{ typed_var, @TypeOf(typed_var) });

    std.debug.print("\n", .{});

    // ================================
    // 11. UNDEFINED AND NULL
    // ================================
    std.debug.print("11. Undefined and Null:\n", .{});

    // undefined - uninitialized value (dangerous!)
    var undefined_var: i32 = undefined;
    undefined_var = 42; // Must initialize before use
    std.debug.print("Previously undefined: {d}\n", .{undefined_var});

    // Optional types (can be null)
    var maybe_number: ?i32 = null;
    std.debug.print("Optional (null): {?}\n", .{maybe_number});

    maybe_number = 42;
    std.debug.print("Optional (value): {?}\n", .{maybe_number});

    std.debug.print("\n", .{});

    // ================================
    // 12. TYPE INTROSPECTION
    // ================================
    std.debug.print("12. Type Introspection:\n", .{});

    const some_var: f64 = 3.14;

    std.debug.print("Type of some_var: {}\n", .{@TypeOf(some_var)});
    std.debug.print("Size of f64: {d} bytes\n", .{@sizeOf(f64)});
    std.debug.print("Alignment of f64: {d} bytes\n", .{@alignOf(f64)});

    // Type info
    const type_info = @typeInfo(@TypeOf(some_var));
    std.debug.print("Type info: {}\n", .{type_info});

    demonstrateConstants();
}

fn demonstrateConstants() void {
    std.debug.print("\n=== Constants vs Variables ===\n", .{});

    // Constants must be known at compile time
    const COMPILE_TIME_CONSTANT = 100;

    // Variables can be set at runtime
    var runtime_variable: i32 = undefined;
    runtime_variable = 200;

    std.debug.print("Compile-time constant: {d}\n", .{COMPILE_TIME_CONSTANT});
    std.debug.print("Runtime variable: {d}\n", .{runtime_variable});

    // You can make runtime constants too
    const runtime_constant = runtime_variable * 2; // Known at runtime, but still const
    std.debug.print("Runtime constant: {d}\n", .{runtime_constant});
}

//! Key Takeaways:
//!
//! 1. Use 'var' for mutable variables, 'const' for immutable ones
//! 2. Zig has rich type system with arbitrary bit-width integers
//! 3. Type inference reduces boilerplate while maintaining type safety
//! 4. String literals are null-terminated arrays of u8
//! 5. Use 'comptime' for compile-time computation
//! 6. Optional types (?T) can hold null values
//! 7. Undefined values must be initialized before use
//! 8. Type coercion happens automatically when safe, use casts otherwise
//!
//! Next: 03_control_flow.zig - Learn about if statements, loops, and switches!
