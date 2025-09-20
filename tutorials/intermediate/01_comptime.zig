//! Tutorial 09: Comptime - Compile-time Code Execution
//!
//! This tutorial covers:
//! - Understanding comptime in Zig
//! - Comptime variables and expressions
//! - Comptime function execution
//! - Type manipulation at compile time
//! - Generic programming with comptime
//! - Compile-time reflection and metaprogramming
//! - Performance benefits of comptime
//! - Advanced comptime patterns

const std = @import("std");
const print = std.debug.print;

pub fn main() !void {
    print("=== Zig Comptime Tutorial ===\n\n");

    // ================================
    // 1. COMPTIME BASICS
    // ================================
    print("1. Comptime Basics:\n");

    // Comptime variables are evaluated at compile time
    comptime var compile_time_counter = 0;
    compile_time_counter += 1;
    compile_time_counter *= 5;

    print("Comptime counter: {d}\n", .{compile_time_counter});

    // Comptime expressions
    const array_size = comptime calculateArraySize(10, 5);
    var computed_array: [array_size]i32 = undefined;
    print("Array size computed at compile time: {d}\n", .{computed_array.len});

    // Type selection at compile time
    const IntType = comptime selectIntType(true);
    var typed_variable: IntType = 42;
    print("Selected type: {}, value: {d}\n", .{ @TypeOf(typed_variable), typed_variable });

    print("\n");

    // ================================
    // 2. COMPTIME FUNCTIONS
    // ================================
    print("2. Comptime Functions:\n");

    // Functions that can run at compile time
    const factorial_5 = comptime factorial(5);
    print("5! computed at compile time: {d}\n", .{factorial_5});

    // Generate lookup table at compile time
    const fibonacci_table = comptime generateFibonacci(10);
    print("Fibonacci table (first 10): ");
    for (fibonacci_table) |fib| {
        print("{d} ", .{fib});
    }
    print("\n");

    // String processing at compile time
    const reversed = comptime reverseString("Hello");
    print("Reversed 'Hello': {s}\n", .{reversed});

    print("\n");

    // ================================
    // 3. GENERIC FUNCTIONS WITH COMPTIME
    // ================================
    print("3. Generic Functions:\n");

    // Generic stack implementation
    const IntStack = Stack(i32, 5);
    var int_stack = IntStack{};

    int_stack.push(10);
    int_stack.push(20);
    int_stack.push(30);

    print("Stack contents: ");
    while (int_stack.pop()) |value| {
        print("{d} ", .{value});
    }
    print("\n");

    // Generic with different types
    const StringStack = Stack([]const u8, 3);
    var string_stack = StringStack{};

    string_stack.push("first");
    string_stack.push("second");
    string_stack.push("third");

    print("String stack: ");
    while (string_stack.pop()) |value| {
        print("'{s}' ", .{value});
    }
    print("\n");

    print("\n");

    // ================================
    // 4. COMPILE-TIME TYPE MANIPULATION
    // ================================
    print("4. Type Manipulation:\n");

    // Get array element type
    const ArrayType = [5]f32;
    const ElementType = comptime getArrayElementType(ArrayType);
    var element: ElementType = 3.14;
    print("Array element type: {}, value: {d}\n", .{ @TypeOf(element), element });

    // Check if type is integer
    print("Is i32 an integer? {}\n", .{comptime isInteger(i32)});
    print("Is f32 an integer? {}\n", .{comptime isInteger(f32)});

    // Get struct field information
    const Person = struct { name: []const u8, age: u32, height: f32 };
    const field_count = comptime getStructFieldCount(Person);
    print("Person struct has {d} fields\n", .{field_count});

    // Generate struct with comptime
    const Point3D = comptime createPointStruct(3);
    const point = Point3D{ .x = 1.0, .y = 2.0, .z = 3.0 };
    print("3D Point: ({d}, {d}, {d})\n", .{ point.x, point.y, point.z });

    print("\n");

    // ================================
    // 5. COMPTIME CONTROL FLOW
    // ================================
    print("5. Comptime Control Flow:\n");

    // Conditional compilation
    const build_mode = @import("builtin").mode;
    const is_debug = comptime (build_mode == .Debug);

    if (comptime is_debug) {
        print("Running in debug mode - extra checks enabled\n");
        debugFunction();
    } else {
        print("Running in release mode - optimized\n");
    }

    // Comptime loops
    print("Powers of 2: ");
    comptime var power = 1;
    inline for (0..8) |i| {
        print("{d} ", .{power});
        power *= 2;
    }
    print("\n");

    // Generate code based on comptime conditions
    const MathOps = comptime generateMathOperations();
    print("Generated addition: 5 + 3 = {d}\n", .{MathOps.add(5, 3)});
    print("Generated multiply: 5 * 3 = {d}\n", .{MathOps.multiply(5, 3)});

    print("\n");

    // ================================
    // 6. ADVANCED COMPTIME PATTERNS
    // ================================
    print("6. Advanced Patterns:\n");

    try demonstrateAdvancedComptime();

    // ================================
    // 7. PERFORMANCE DEMONSTRATION
    // ================================
    print("\n7. Performance Benefits:\n");

    // Runtime computation
    const start_time = std.time.microTimestamp();

    var runtime_result: u64 = 0;
    for (0..1000) |i| {
        runtime_result += fibonacci_runtime(@intCast(i % 20));
    }

    const end_time = std.time.microTimestamp();
    print("Runtime computation result: {d}\n", .{runtime_result});
    print("Runtime computation time: {d} microseconds\n", .{end_time - start_time});

    // Comptime precomputed table
    const fib_lookup = comptime generateFibonacci(20);

    const start_time2 = std.time.microTimestamp();

    var comptime_result: u64 = 0;
    for (0..1000) |i| {
        comptime_result += fib_lookup[i % 20];
    }

    const end_time2 = std.time.microTimestamp();
    print("Comptime lookup result: {d}\n", .{comptime_result});
    print("Comptime lookup time: {d} microseconds\n", .{end_time2 - start_time2});

    print("\n");
}

// ================================
// BASIC COMPTIME FUNCTIONS
// ================================

fn calculateArraySize(base: comptime_int, multiplier: comptime_int) comptime_int {
    return base * multiplier;
}

fn selectIntType(comptime use_large: bool) type {
    return if (use_large) u64 else u32;
}

fn factorial(comptime n: u32) u64 {
    if (n <= 1) return 1;
    return n * factorial(n - 1);
}

fn generateFibonacci(comptime count: u32) [count]u64 {
    var result: [count]u64 = undefined;

    if (count > 0) result[0] = 0;
    if (count > 1) result[1] = 1;

    for (2..count) |i| {
        result[i] = result[i-1] + result[i-2];
    }

    return result;
}

fn reverseString(comptime str: []const u8) [str.len]u8 {
    var result: [str.len]u8 = undefined;
    for (str, 0..) |char, i| {
        result[str.len - 1 - i] = char;
    }
    return result;
}

// ================================
// GENERIC STACK
// ================================

fn Stack(comptime T: type, comptime capacity: usize) type {
    return struct {
        items: [capacity]T = undefined,
        count: usize = 0,

        const Self = @This();

        fn push(self: *Self, item: T) void {
            if (self.count < capacity) {
                self.items[self.count] = item;
                self.count += 1;
            }
        }

        fn pop(self: *Self) ?T {
            if (self.count == 0) return null;
            self.count -= 1;
            return self.items[self.count];
        }

        fn peek(self: *const Self) ?T {
            if (self.count == 0) return null;
            return self.items[self.count - 1];
        }

        fn isEmpty(self: *const Self) bool {
            return self.count == 0;
        }

        fn isFull(self: *const Self) bool {
            return self.count == capacity;
        }
    };
}

// ================================
// TYPE MANIPULATION
// ================================

fn getArrayElementType(comptime ArrayType: type) type {
    const type_info = @typeInfo(ArrayType);
    return switch (type_info) {
        .Array => |array| array.child,
        else => @compileError("Expected array type"),
    };
}

fn isInteger(comptime T: type) bool {
    return switch (@typeInfo(T)) {
        .Int => true,
        else => false,
    };
}

fn getStructFieldCount(comptime StructType: type) u32 {
    const type_info = @typeInfo(StructType);
    return switch (type_info) {
        .Struct => |struct_info| @intCast(struct_info.fields.len),
        else => @compileError("Expected struct type"),
    };
}

fn createPointStruct(comptime dimensions: u32) type {
    return switch (dimensions) {
        2 => struct {
            x: f32,
            y: f32,
        },
        3 => struct {
            x: f32,
            y: f32,
            z: f32,
        },
        4 => struct {
            x: f32,
            y: f32,
            z: f32,
            w: f32,
        },
        else => @compileError("Unsupported dimension count"),
    };
}

// ================================
// CONDITIONAL COMPILATION
// ================================

fn debugFunction() void {
    print("  Debug function called - this only runs in debug builds\n");
}

fn generateMathOperations() type {
    return struct {
        fn add(a: i32, b: i32) i32 {
            return a + b;
        }

        fn multiply(a: i32, b: i32) i32 {
            return a * b;
        }

        // Could conditionally include more operations
        fn divide(a: i32, b: i32) i32 {
            return @divTrunc(a, b);
        }
    };
}

// ================================
// ADVANCED COMPTIME PATTERNS
// ================================

fn demonstrateAdvancedComptime() !void {
    print("Advanced comptime patterns:\n");

    // ================================
    // COMPTIME STRING PROCESSING
    // ================================
    print("String processing at compile time:\n");

    const template = "Hello, {name}! You are {age} years old.";
    const processed = comptime processTemplate(template);
    print("  Template processing result: {s}\n", .{processed});

    // ================================
    // ENUM GENERATION
    // ================================
    print("Dynamic enum generation:\n");

    const ColorEnum = comptime createEnum(&[_][]const u8{ "Red", "Green", "Blue", "Yellow" });
    const my_color = ColorEnum.Green;
    print("  Generated color: {}\n", .{my_color});
    print("  Color count: {d}\n", .{comptime @typeInfo(ColorEnum).Enum.fields.len});

    // ================================
    // COMPILE-TIME VALIDATION
    // ================================
    print("Compile-time validation:\n");

    const ValidatedStruct = struct {
        value: u32,

        fn init(comptime val: u32) @This() {
            if (val > 100) {
                @compileError("Value must be <= 100");
            }
            return @This(){ .value = val };
        }
    };

    const valid_instance = ValidatedStruct.init(50);
    print("  Valid instance value: {d}\n", .{valid_instance.value});

    // This would cause compile error:
    // const invalid_instance = ValidatedStruct.init(150);

    // ================================
    // COMPILE-TIME MEMORY ALLOCATION
    // ================================
    print("Compile-time arrays:\n");

    const generated_array = comptime blk: {
        var arr: [10]i32 = undefined;
        for (arr, 0..) |*item, i| {
            item.* = @as(i32, @intCast(i * i));
        }
        break :blk arr;
    };

    print("  Generated squares: ");
    for (generated_array[0..5]) |val| {
        print("{d} ", .{val});
    }
    print("...\n");

    // ================================
    // COMPTIME INTERFACE GENERATION
    // ================================
    print("Interface generation:\n");

    const Drawable = comptime createInterface(&[_][]const u8{ "draw", "getArea" });

    const Circle = struct {
        radius: f32,

        pub fn draw(self: @This()) void {
            print("    Drawing circle with radius {d}\n", .{self.radius});
        }

        pub fn getArea(self: @This()) f32 {
            return std.math.pi * self.radius * self.radius;
        }

        // Compile-time interface verification
        comptime {
            Drawable.verify(@This());
        }
    };

    const circle = Circle{ .radius = 5.0 };
    circle.draw();
    print("    Circle area: {d:.2}\n", .{circle.getArea()});

    print("\n");
}

// Helper functions for advanced patterns

fn processTemplate(comptime template: []const u8) []const u8 {
    // Simple template processor - in real code this would be more sophisticated
    return "Template processed: " ++ template;
}

fn createEnum(comptime fields: []const []const u8) type {
    var enum_fields: [fields.len]std.builtin.Type.EnumField = undefined;

    for (fields, 0..) |name, i| {
        enum_fields[i] = std.builtin.Type.EnumField{
            .name = name,
            .value = i,
        };
    }

    return @Type(std.builtin.Type{
        .Enum = .{
            .tag_type = u32,
            .fields = &enum_fields,
            .decls = &[_]std.builtin.Type.Declaration{},
            .is_exhaustive = true,
        },
    });
}

fn createInterface(comptime method_names: []const []const u8) type {
    return struct {
        pub fn verify(comptime T: type) void {
            const type_info = @typeInfo(T);
            if (type_info != .Struct) {
                @compileError("Interface can only be implemented by structs");
            }

            inline for (method_names) |method_name| {
                if (!@hasDecl(T, method_name)) {
                    @compileError("Missing required method: " ++ method_name);
                }
            }
        }
    };
}

// ================================
// PERFORMANCE COMPARISON HELPERS
// ================================

fn fibonacci_runtime(n: u32) u64 {
    if (n <= 1) return n;

    var a: u64 = 0;
    var b: u64 = 1;

    for (2..n + 1) |_| {
        const temp = a + b;
        a = b;
        b = temp;
    }

    return b;
}

//! Key Takeaways:
//!
//! 1. comptime executes code at compile time, not runtime
//! 2. comptime variables and functions are evaluated during compilation
//! 3. Generic functions use comptime parameters for types
//! 4. Type manipulation and reflection happen at compile time
//! 5. Conditional compilation based on comptime conditions
//! 6. Comptime provides zero-cost abstractions
//! 7. Use comptime for performance-critical precomputed tables
//! 8. Compile-time validation prevents runtime errors
//! 9. @compileError provides compile-time assertions
//! 10. Comptime enables powerful metaprogramming patterns
//!
//! Next: 02_generics.zig - Deep dive into generic programming!
