//! Tutorial 05: Arrays and Slices in Zig
//!
//! This tutorial covers:
//! - Array declaration and initialization
//! - Array indexing and bounds checking
//! - Multi-dimensional arrays
//! - Slices and their relationship to arrays
//! - Slice operations and manipulation
//! - String handling with slices
//! - Dynamic arrays with ArrayList
//! - Memory management considerations

const std = @import("std");

pub fn main() !void {
    std.debug.print("=== Zig Arrays and Slices Tutorial ===\n\n", .{});

    // ================================
    // 1. ARRAY BASICS
    // ================================
    std.debug.print("1. Array Basics:\n", .{});

    // Fixed-size array declaration
    var numbers: [5]i32 = [_]i32{ 1, 2, 3, 4, 5 };
    std.debug.print("Array: ");
    for (numbers) |num| {
        std.debug.print("{d} ", .{num});
    }
    std.debug.print("\n", .{});

    // Array with explicit size
    var explicit_array: [3]f32 = [3]f32{ 1.1, 2.2, 3.3 };
    std.debug.print("Explicit array: ");
    for (explicit_array) |val| {
        std.debug.print("{d:.1} ", .{val});
    }
    std.debug.print("\n", .{});

    // Array with repeated values
    var repeated: [4]i32 = [_]i32{42} ** 4;
    std.debug.print("Repeated values: ");
    for (repeated) |val| {
        std.debug.print("{d} ", .{val});
    }
    std.debug.print("\n", .{});

    // Array with mixed initialization
    var mixed: [5]i32 = [_]i32{ 1, 2, 3, 0, 0 };
    std.debug.print("Mixed initialization: ");
    for (mixed) |val| {
        std.debug.print("{d} ", .{val});
    }
    std.debug.print("\n", .{});

    std.debug.print("\n", .{});

    // ================================
    // 2. ARRAY INDEXING AND MODIFICATION
    // ================================
    std.debug.print("2. Array Indexing:\n", .{});

    // Access elements by index
    std.debug.print("First element: {d}\n", .{numbers[0]});
    std.debug.print("Last element: {d}\n", .{numbers[numbers.len - 1]});

    // Modify array elements
    numbers[2] = 100;
    std.debug.print("After modification: ");
    for (numbers) |num| {
        std.debug.print("{d} ", .{num});
    }
    std.debug.print("\n", .{});

    // Array length
    std.debug.print("Array length: {d}\n", .{numbers.len});

    // Safe indexing (bounds checking at runtime in debug mode)
    const index: usize = 3;
    if (index < numbers.len) {
        std.debug.print("Safe access numbers[{d}] = {d}\n", .{ index, numbers[index] });
    }

    std.debug.print("\n", .{});

    // ================================
    // 3. MULTI-DIMENSIONAL ARRAYS
    // ================================
    std.debug.print("3. Multi-dimensional Arrays:\n", .{});

    // 2D array (matrix)
    var matrix: [3][3]i32 = [_][3]i32{
        [_]i32{ 1, 2, 3 },
        [_]i32{ 4, 5, 6 },
        [_]i32{ 7, 8, 9 },
    };

    std.debug.print("3x3 Matrix:\n", .{});
    for (matrix, 0..) |row, i| {
        for (row, 0..) |val, j| {
            std.debug.print("{d:2} ", .{val});
        }
        std.debug.print("\n", .{});
    }

    // Access 2D array element
    std.debug.print("Element at [1][2]: {d}\n", .{matrix[1][2]});

    // 3D array
    var cube: [2][2][2]i32 = [_][2][2]i32{
        [_][2]i32{
            [_]i32{ 1, 2 },
            [_]i32{ 3, 4 },
        },
        [_][2]i32{
            [_]i32{ 5, 6 },
            [_]i32{ 7, 8 },
        },
    };

    std.debug.print("3D cube [0][1][0]: {d}\n", .{cube[0][1][0]});

    std.debug.print("\n", .{});

    // ================================
    // 4. SLICES INTRODUCTION
    // ================================
    std.debug.print("4. Slices Introduction:\n", .{});

    // Convert array to slice
    const array_slice: []i32 = numbers[0..];
    std.debug.print("Array as slice: ");
    for (array_slice) |val| {
        std.debug.print("{d} ", .{val});
    }
    std.debug.print("\n", .{});

    // Partial slices
    const partial_slice = numbers[1..4];
    std.debug.print("Partial slice [1..4]: ");
    for (partial_slice) |val| {
        std.debug.print("{d} ", .{val});
    }
    std.debug.print("\n", .{});

    // Slice from start
    const start_slice = numbers[0..3];
    std.debug.print("Start slice [0..3]: ");
    for (start_slice) |val| {
        std.debug.print("{d} ", .{val});
    }
    std.debug.print("\n", .{});

    // Slice to end
    const end_slice = numbers[2..];
    std.debug.print("End slice [2..]: ");
    for (end_slice) |val| {
        std.debug.print("{d} ", .{val});
    }
    std.debug.print("\n", .{});

    std.debug.print("\n", .{});

    // ================================
    // 5. SLICE OPERATIONS
    // ================================
    std.debug.print("5. Slice Operations:\n", .{});

    var large_array = [_]i32{ 10, 20, 30, 40, 50, 60, 70, 80, 90, 100 };
    var slice = large_array[0..];

    std.debug.print("Original slice: ");
    printSlice(slice);

    // Slice length and capacity
    std.debug.print("Slice length: {d}\n", .{slice.len});

    // Sub-slicing
    var sub_slice = slice[2..7];
    std.debug.print("Sub-slice [2..7]: ");
    printSlice(sub_slice);

    // Modify through slice
    sub_slice[0] = 999;
    std.debug.print("After modification: ");
    printSlice(large_array[0..]);

    std.debug.print("\n", .{});

    // ================================
    // 6. STRING HANDLING WITH SLICES
    // ================================
    std.debug.print("6. String Handling:\n", .{});

    // String literals are slices
    const message = "Hello, Zig Programming!";
    std.debug.print("Full string: {s}\n", .{message});
    std.debug.print("String length: {d}\n", .{message.len});

    // String slicing
    const greeting = message[0..5];
    const language = message[7..10];
    std.debug.print("Greeting: {s}\n", .{greeting});
    std.debug.print("Language: {s}\n", .{language});

    // Character access
    std.debug.print("First character: {c} (ASCII: {d})\n", .{ message[0], message[0] });

    // String iteration
    std.debug.print("Characters: ");
    for (message) |char| {
        if (char == ' ') {
            std.debug.print("_ ", .{});
        } else {
            std.debug.print("{c} ", .{char});
        }
    }
    std.debug.print("\n", .{});

    std.debug.print("\n", .{});

    // ================================
    // 7. ARRAY AND SLICE ALGORITHMS
    // ================================
    std.debug.print("7. Array Algorithms:\n", .{});

    var unsorted = [_]i32{ 64, 34, 25, 12, 22, 11, 90 };
    std.debug.print("Unsorted: ");
    printSlice(unsorted[0..]);

    // Find maximum
    const max_val = findMaximum(unsorted[0..]);
    std.debug.print("Maximum value: {d}\n", .{max_val});

    // Find minimum
    const min_val = findMinimum(unsorted[0..]);
    std.debug.print("Minimum value: {d}\n", .{min_val});

    // Sum all elements
    const total = sumSlice(unsorted[0..]);
    std.debug.print("Sum: {d}\n", .{total});

    // Reverse array
    reverseSlice(unsorted[0..]);
    std.debug.print("Reversed: ");
    printSlice(unsorted[0..]);

    // Simple bubble sort
    bubbleSort(unsorted[0..]);
    std.debug.print("Sorted: ");
    printSlice(unsorted[0..]);

    std.debug.print("\n", .{});

    // ================================
    // 8. DYNAMIC ARRAYS (ArrayList)
    // ================================
    std.debug.print("8. Dynamic Arrays (ArrayList):\n", .{});

    // Note: ArrayList requires an allocator
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var dynamic_array = std.ArrayList(i32).init(allocator);
    defer dynamic_array.deinit();

    // Add elements
    try dynamic_array.append(1);
    try dynamic_array.append(2);
    try dynamic_array.append(3);

    std.debug.print("Dynamic array: ");
    for (dynamic_array.items) |item| {
        std.debug.print("{d} ", .{item});
    }
    std.debug.print("\n", .{});

    // Insert at position
    try dynamic_array.insert(1, 99);
    std.debug.print("After insert at index 1: ");
    for (dynamic_array.items) |item| {
        std.debug.print("{d} ", .{item});
    }
    std.debug.print("\n", .{});

    // Remove element
    _ = dynamic_array.orderedRemove(1);
    std.debug.print("After removal: ");
    for (dynamic_array.items) |item| {
        std.debug.print("{d} ", .{item});
    }
    std.debug.print("\n", .{});

    std.debug.print("ArrayList capacity: {d}, length: {d}\n",
                   .{ dynamic_array.capacity, dynamic_array.items.len });

    std.debug.print("\n", .{});

    // ================================
    // 9. ARRAY INITIALIZATION PATTERNS
    // ================================
    std.debug.print("9. Initialization Patterns:\n", .{});

    // Zero initialization
    var zeros: [5]i32 = std.mem.zeroes([5]i32);
    std.debug.print("Zeros: ");
    printSlice(zeros[0..]);

    // Undefined initialization (faster but unsafe)
    var undefined_array: [3]i32 = undefined;
    undefined_array[0] = 10;
    undefined_array[1] = 20;
    undefined_array[2] = 30;
    std.debug.print("Undefined then assigned: ");
    printSlice(undefined_array[0..]);

    // Computed initialization
    var computed: [5]i32 = undefined;
    for (computed, 0..) |*item, i| {
        item.* = @intCast(i * i);
    }
    std.debug.print("Computed (squares): ");
    printSlice(computed[0..]);

    std.debug.print("\n", .{});

    // ================================
    // 10. MEMORY LAYOUT AND PERFORMANCE
    // ================================
    std.debug.print("10. Memory Layout:\n", .{});

    const small_array: [5]u8 = [_]u8{ 1, 2, 3, 4, 5 };
    const large_array: [1000]u8 = [_]u8{0} ** 1000;

    std.debug.print("Small array size: {d} bytes\n", .{@sizeOf(@TypeOf(small_array))});
    std.debug.print("Large array size: {d} bytes\n", .{@sizeOf(@TypeOf(large_array))});

    // Array vs slice size
    const array_on_stack: [100]i32 = [_]i32{0} ** 100;
    const slice_of_array = array_on_stack[0..];

    std.debug.print("Array size: {d} bytes\n", .{@sizeOf(@TypeOf(array_on_stack))});
    std.debug.print("Slice size: {d} bytes\n", .{@sizeOf(@TypeOf(slice_of_array))});

    // Demonstrate advanced slice operations
    try demonstrateAdvancedSliceOps(allocator);
}

// ================================
// HELPER FUNCTIONS
// ================================

fn printSlice(slice: []const i32) void {
    for (slice) |val| {
        std.debug.print("{d} ", .{val});
    }
    std.debug.print("\n", .{});
}

fn findMaximum(slice: []const i32) i32 {
    if (slice.len == 0) return 0;

    var max = slice[0];
    for (slice[1..]) |val| {
        if (val > max) max = val;
    }
    return max;
}

fn findMinimum(slice: []const i32) i32 {
    if (slice.len == 0) return 0;

    var min = slice[0];
    for (slice[1..]) |val| {
        if (val < min) min = val;
    }
    return min;
}

fn sumSlice(slice: []const i32) i64 {
    var total: i64 = 0;
    for (slice) |val| {
        total += val;
    }
    return total;
}

fn reverseSlice(slice: []i32) void {
    var i: usize = 0;
    var j: usize = slice.len - 1;

    while (i < j) {
        const temp = slice[i];
        slice[i] = slice[j];
        slice[j] = temp;
        i += 1;
        j -= 1;
    }
}

fn bubbleSort(slice: []i32) void {
    const n = slice.len;
    for (0..n) |i| {
        for (0..n - i - 1) |j| {
            if (slice[j] > slice[j + 1]) {
                const temp = slice[j];
                slice[j] = slice[j + 1];
                slice[j + 1] = temp;
            }
        }
    }
}

fn demonstrateAdvancedSliceOps(allocator: std.mem.Allocator) !void {
    std.debug.print("\n=== Advanced Slice Operations ===\n", .{});

    // ================================
    // SLICE COPYING AND CLONING
    // ================================
    std.debug.print("Slice copying:\n", .{});

    const original = [_]i32{ 1, 2, 3, 4, 5 };

    // Allocate memory for copy
    var copied = try allocator.alloc(i32, original.len);
    defer allocator.free(copied);

    // Copy slice
    std.mem.copy(i32, copied, original[0..]);
    std.debug.print("Original: ");
    printSlice(original[0..]);
    std.debug.print("Copied: ");
    printSlice(copied);

    // Modify copy to show they're independent
    copied[0] = 999;
    std.debug.print("After modifying copy:\n", .{});
    std.debug.print("Original: ");
    printSlice(original[0..]);
    std.debug.print("Modified copy: ");
    printSlice(copied);

    // ================================
    // SLICE COMPARISON
    // ================================
    std.debug.print("\nSlice comparison:\n", .{});

    const slice1 = [_]i32{ 1, 2, 3 };
    const slice2 = [_]i32{ 1, 2, 3 };
    const slice3 = [_]i32{ 1, 2, 4 };

    std.debug.print("slice1 == slice2: {}\n", .{std.mem.eql(i32, slice1[0..], slice2[0..])});
    std.debug.print("slice1 == slice3: {}\n", .{std.mem.eql(i32, slice1[0..], slice3[0..])});

    // ================================
    // SLICE SEARCHING
    // ================================
    std.debug.print("\nSlice searching:\n", .{});

    const haystack = [_]i32{ 10, 20, 30, 40, 50, 30, 60 };
    const needle = 30;

    // Find first occurrence
    if (std.mem.indexOfScalar(i32, haystack[0..], needle)) |index| {
        std.debug.print("First occurrence of {d} at index {d}\n", .{ needle, index });
    }

    // Find last occurrence
    if (std.mem.lastIndexOfScalar(i32, haystack[0..], needle)) |index| {
        std.debug.print("Last occurrence of {d} at index {d}\n", .{ needle, index });
    }

    // Count occurrences
    var count: usize = 0;
    var search_slice = haystack[0..];
    while (std.mem.indexOfScalar(i32, search_slice, needle)) |index| {
        count += 1;
        search_slice = search_slice[index + 1..];
    }
    std.debug.print("Total occurrences of {d}: {d}\n", .{ needle, count });

    // ================================
    // SLICE SPLITTING
    // ================================
    std.debug.print("\nSlice splitting:\n", .{});

    const text = "apple,banana,cherry,date";
    std.debug.print("Original text: {s}\n", .{text});

    // Split by delimiter
    var iterator = std.mem.split(u8, text, ",");
    var part_num: u32 = 1;
    while (iterator.next()) |part| {
        std.debug.print("Part {d}: {s}\n", .{ part_num, part });
        part_num += 1;
    }

    std.debug.print("\n", .{});
}

//! Key Takeaways:
//!
//! 1. Arrays have fixed size known at compile time: [N]T
//! 2. Slices are views into arrays or memory: []T
//! 3. Arrays are stack-allocated, slices contain pointer + length
//! 4. Use [_] for array size inference from initializer
//! 5. Slicing syntax: array[start..end], array[start..], array[..end]
//! 6. String literals are null-terminated arrays of u8
//! 7. ArrayList provides dynamic arrays with allocator
//! 8. Bounds checking happens in debug mode automatically
//! 9. Multi-dimensional arrays: [N][M]T
//! 10. std.mem provides utilities for slice operations
//!
//! Next: 06_structs_and_enums.zig - Learn about custom data types!
