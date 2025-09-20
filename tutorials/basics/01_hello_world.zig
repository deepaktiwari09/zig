//! Tutorial 01: Hello World in Zig
//!
//! This is your first Zig program! This tutorial introduces:
//! - Basic program structure
//! - The main function
//! - Printing to console
//! - Comments and documentation
//! - Basic compilation and execution

const std = @import("std");

// This is a single-line comment
// Comments in Zig start with //

/*
 * This is a multi-line comment
 * You can use these for longer explanations
 */

//! Documentation comments start with //!
//! These are used to document modules, functions, and types

/// Function documentation comments start with ///
/// This documents the specific function below
pub fn main() !void {
    // The main function is the entry point of your program
    // pub = public (can be called from outside)
    // fn = function keyword
    // main = function name (special name for program entry)
    // () = no parameters
    // !void = can return an error, otherwise returns nothing

    // Print "Hello, World!" to the console
    std.debug.print("Hello, World!\n", .{});

    // Let's print some more examples:
    std.debug.print("Welcome to Zig programming!\n", .{});

    // Printing with formatting (like printf in C)
    const name = "Zig";
    const version = 0.11;
    std.debug.print("Learning {s} version {d}!\n", .{ name, version });

    // Different ways to print:

    // 1. std.debug.print - for debugging (prints to stderr)
    std.debug.print("Debug message: This is for debugging\n", .{});

    // 2. Using stdout directly (more explicit)
    const stdout = std.io.getStdOut().writer();
    try stdout.print("This goes to stdout\n");

    // 3. Print with error handling
    std.io.getStdOut().writer().print("Another way to print\n") catch {
        std.debug.print("Failed to write to stdout\n", .{});
    };

    // Demonstrating different data types in print
    const integer = 42;
    const floating = 3.14159;
    const boolean = true;
    const character = 'Z';

    std.debug.print("Integer: {d}\n", .{integer});
    std.debug.print("Float: {d:.2}\n", .{floating}); // .2 means 2 decimal places
    std.debug.print("Boolean: {}\n", .{boolean});
    std.debug.print("Character: {c}\n", .{character});

    // Unicode support
    std.debug.print("Unicode: 🦎 Zig mascot!\n", .{});

    // Multiple values in one print
    std.debug.print("Name: {s}, Age: {d}, Height: {d:.1}m\n", .{ "Alice", 25, 1.75 });

    // Escape sequences
    std.debug.print("Tab:\tTabbed text\n", .{});
    std.debug.print("Quote: \"Hello\"\n", .{});
    std.debug.print("Backslash: \\\n", .{});

    // Raw strings (useful for paths on Windows)
    std.debug.print("Raw string: " ++ "C:\\Users\\Name\\Desktop\n", .{});
}

// Additional functions to demonstrate program structure
fn greet(name: []const u8) void {
    std.debug.print("Hello, {s}!\n", .{name});
}

fn add(a: i32, b: i32) i32 {
    return a + b;
}

// You can test these functions by calling them from main:
// greet("World");
// const result = add(5, 3);
// std.debug.print("5 + 3 = {d}\n", .{result});

//! How to run this program:
//!
//! From the command line:
//! 1. zig run 01_hello_world.zig
//!
//! To compile and then run:
//! 1. zig build-exe 01_hello_world.zig
//! 2. ./01_hello_world (or 01_hello_world.exe on Windows)
//!
//! Key takeaways:
//! - Every Zig program needs a main() function
//! - Use std.debug.print() for simple output
//! - Format specifiers: {s} for strings, {d} for numbers, {} for default
//! - The !void return type means the function can fail
//! - const std = @import("std") imports the standard library
//!
//! Next: 02_variables_and_types.zig - Learn about Zig's type system!
