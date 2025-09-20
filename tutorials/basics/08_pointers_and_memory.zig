//! Tutorial 08: Pointers and Memory Management in Zig
//!
//! This tutorial covers:
//! - Pointer types and dereferencing
//! - Stack vs heap allocation
//! - Memory allocators in Zig
//! - Pointer arithmetic and safety
//! - Reference vs value semantics
//! - Memory leaks and management
//! - Slice pointers and arrays
//! - Const pointers and mutability

const std = @import("std");

pub fn main() !void {
    std.debug.print("=== Zig Pointers and Memory Tutorial ===\n\n", .{});

    // ================================
    // 1. BASIC POINTERS
    // ================================
    std.debug.print("1. Basic Pointers:\n", .{});

    // Stack variable
    var number: i32 = 42;
    std.debug.print("Original value: {d}\n", .{number});

    // Get pointer to the variable
    var number_ptr: *i32 = &number;
    std.debug.print("Pointer address: {*}\n", .{number_ptr});
    std.debug.print("Dereferenced value: {d}\n", .{number_ptr.*});

    // Modify through pointer
    number_ptr.* = 100;
    std.debug.print("After modification through pointer: {d}\n", .{number});

    // Const pointer (cannot modify the pointed-to value)
    const const_ptr: *const i32 = &number;
    std.debug.print("Value through const pointer: {d}\n", .{const_ptr.*});
    // const_ptr.* = 200; // ERROR! Cannot modify through const pointer

    std.debug.print("\n", .{});

    // ================================
    // 2. POINTER TYPES
    // ================================
    std.debug.print("2. Different Pointer Types:\n", .{});

    // Single-item pointer
    var single_value: f32 = 3.14;
    var single_ptr: *f32 = &single_value;
    std.debug.print("Single pointer: {d}\n", .{single_ptr.*});

    // Many-item pointer (unknown length)
    var array = [_]i32{ 1, 2, 3, 4, 5 };
    var many_ptr: [*]i32 = &array; // Points to first element
    std.debug.print("Many pointer first element: {d}\n", .{many_ptr[0]});
    std.debug.print("Many pointer second element: {d}\n", .{many_ptr[1]});

    // Slice (fat pointer: pointer + length)
    var slice: []i32 = array[0..];
    std.debug.print("Slice pointer: {*}, length: {d}\n", .{ slice.ptr, slice.len });

    // Optional pointer (can be null)
    var maybe_ptr: ?*i32 = &number;
    if (maybe_ptr) |ptr| {
        std.debug.print("Optional pointer value: {d}\n", .{ptr.*});
    }

    maybe_ptr = null;
    if (maybe_ptr) |ptr| {
        std.debug.print("This won't print\n", .{});
    } else {
        std.debug.print("Optional pointer is null\n", .{});
    }

    std.debug.print("\n", .{});

    // ================================
    // 3. MEMORY ALLOCATION
    // ================================
    std.debug.print("3. Memory Allocation:\n", .{});

    // Set up allocator
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    // Allocate single item
    const allocated_number = try allocator.create(i32);
    defer allocator.destroy(allocated_number);

    allocated_number.* = 777;
    std.debug.print("Allocated number: {d} at {*}\n", .{ allocated_number.*, allocated_number });

    // Allocate array
    const allocated_array = try allocator.alloc(i32, 5);
    defer allocator.free(allocated_array);

    for (allocated_array, 0..) |*item, i| {
        item.* = @as(i32, @intCast(i * 10));
    }

    std.debug.print("Allocated array: ");
    for (allocated_array) |item| {
        std.debug.print("{d} ", .{item});
    }
    std.debug.print("\n", .{});

    // Allocate with initial value
    const allocated_slice = try allocator.dupe(i32, &[_]i32{ 100, 200, 300 });
    defer allocator.free(allocated_slice);

    std.debug.print("Duplicated slice: ");
    for (allocated_slice) |item| {
        std.debug.print("{d} ", .{item});
    }
    std.debug.print("\n", .{});

    std.debug.print("\n", .{});

    // ================================
    // 4. POINTER ARITHMETIC
    // ================================
    std.debug.print("4. Pointer Arithmetic:\n", .{});

    var numbers = [_]i32{ 10, 20, 30, 40, 50 };
    var ptr = &numbers[0]; // Points to first element

    std.debug.print("Array elements via pointer arithmetic:\n", .{});
    for (0..numbers.len) |i| {
        const element_ptr = ptr + i;
        std.debug.print("  [{d}] = {d} (address: {*})\n", .{ i, element_ptr.*, element_ptr });
    }

    // Moving pointer
    var moving_ptr: [*]i32 = &numbers[0];
    std.debug.print("Moving through array:\n", .{});
    for (0..numbers.len) |i| {
        std.debug.print("  Element {d}: {d}\n", .{ i, moving_ptr[0] });
        moving_ptr += 1; // Move to next element
    }

    std.debug.print("\n", .{});

    // ================================
    // 5. STACK VS HEAP EXAMPLES
    // ================================
    std.debug.print("5. Stack vs Heap:\n", .{});

    // Stack allocation (automatic cleanup)
    {
        var stack_array: [1000]i32 = undefined;
        stack_array[0] = 123;
        stack_array[999] = 456;
        std.debug.print("Stack array first: {d}, last: {d}\n", .{ stack_array[0], stack_array[999] });
        // Automatically cleaned up when scope ends
    }

    // Heap allocation (manual cleanup required)
    {
        const heap_array = try allocator.alloc(i32, 1000);
        defer allocator.free(heap_array); // Must manually free

        heap_array[0] = 789;
        heap_array[999] = 101112;
        std.debug.print("Heap array first: {d}, last: {d}\n", .{ heap_array[0], heap_array[999] });
    }

    std.debug.print("\n", .{});

    // ================================
    // 6. POINTER SAFETY
    // ================================
    std.debug.print("6. Pointer Safety:\n", .{});

    // Zig prevents many common pointer errors at compile time

    // Null pointer safety
    var safe_ptr: ?*i32 = null;
    if (safe_ptr) |ptr| {
        std.debug.print("Safe pointer: {d}\n", .{ptr.*});
    } else {
        std.debug.print("Pointer is safely null\n", .{});
    }

    // Bounds checking (in debug mode)
    const safe_array = [_]i32{ 1, 2, 3 };
    const safe_index: usize = 1;
    if (safe_index < safe_array.len) {
        std.debug.print("Safe array access: {d}\n", .{safe_array[safe_index]});
    }

    // Use after free protection (compile-time analysis)
    try demonstrateSafeMemoryPatterns(allocator);

    std.debug.print("\n", .{});

    // ================================
    // 7. REFERENCE PATTERNS
    // ================================
    std.debug.print("7. Reference Patterns:\n", .{});

    var original_value: i32 = 50;

    // Pass by value (copy)
    modifyByValue(original_value);
    std.debug.print("After modify by value: {d}\n", .{original_value});

    // Pass by reference (pointer)
    modifyByReference(&original_value);
    std.debug.print("After modify by reference: {d}\n", .{original_value});

    // Return pointer (dangerous - don't return stack pointers!)
    const heap_value = try allocator.create(i32);
    defer allocator.destroy(heap_value);
    heap_value.* = 25;

    const returned_ptr = returnPointer(heap_value);
    std.debug.print("Returned pointer value: {d}\n", .{returned_ptr.*});

    std.debug.print("\n", .{});

    // ================================
    // 8. ADVANCED MEMORY PATTERNS
    // ================================
    std.debug.print("8. Advanced Memory Patterns:\n", .{});

    try demonstrateAdvancedPatterns(allocator);
}

fn modifyByValue(value: i32) void {
    var local_value = value;
    local_value *= 2;
    std.debug.print("  Inside modifyByValue: {d}\n", .{local_value});
}

fn modifyByReference(value_ptr: *i32) void {
    value_ptr.* *= 2;
    std.debug.print("  Inside modifyByReference: {d}\n", .{value_ptr.*});
}

fn returnPointer(ptr: *i32) *i32 {
    return ptr; // Safe because ptr points to heap memory
}

fn demonstrateSafeMemoryPatterns(allocator: std.mem.Allocator) !void {
    std.debug.print("Safe memory management patterns:\n", .{});

    // RAII pattern with defer
    const resource = try allocator.create(i32);
    defer allocator.destroy(resource); // Always cleanup

    resource.* = 999;
    std.debug.print("  Resource value: {d}\n", .{resource.*});

    // Scope-based cleanup
    {
        const temp_array = try allocator.alloc(i32, 3);
        defer allocator.free(temp_array);

        temp_array[0] = 1;
        temp_array[1] = 2;
        temp_array[2] = 3;

        std.debug.print("  Temp array: ");
        for (temp_array) |val| {
            std.debug.print("{d} ", .{val});
        }
        std.debug.print("\n", .{});
        // temp_array is freed when scope ends
    }

    // Optional pointer cleanup
    var maybe_resource: ?*i32 = try allocator.create(i32);
    defer if (maybe_resource) |res| allocator.destroy(res);

    if (maybe_resource) |res| {
        res.* = 555;
        std.debug.print("  Optional resource: {d}\n", .{res.*});
    }
}

fn demonstrateAdvancedPatterns(allocator: std.mem.Allocator) !void {
    std.debug.print("Advanced memory patterns:\n", .{});

    // ================================
    // CUSTOM ALLOCATOR WRAPPER
    // ================================
    const TrackingAllocator = struct {
        child_allocator: std.mem.Allocator,
        allocations: usize,
        deallocations: usize,

        const Self = @This();

        fn init(child: std.mem.Allocator) Self {
            return Self{
                .child_allocator = child,
                .allocations = 0,
                .deallocations = 0,
            };
        }

        fn allocator(self: *Self) std.mem.Allocator {
            return std.mem.Allocator{
                .ptr = self,
                .vtable = &.{
                    .alloc = alloc,
                    .resize = resize,
                    .free = free,
                },
            };
        }

        fn alloc(ctx: *anyopaque, len: usize, log2_ptr_align: u8, ra: usize) ?[*]u8 {
            const self: *Self = @ptrCast(@alignCast(ctx));
            self.allocations += 1;
            return self.child_allocator.rawAlloc(len, log2_ptr_align, ra);
        }

        fn resize(ctx: *anyopaque, buf: []u8, log2_buf_align: u8, new_len: usize, ra: usize) bool {
            const self: *Self = @ptrCast(@alignCast(ctx));
            return self.child_allocator.rawResize(buf, log2_buf_align, new_len, ra);
        }

        fn free(ctx: *anyopaque, buf: []u8, log2_buf_align: u8, ra: usize) void {
            const self: *Self = @ptrCast(@alignCast(ctx));
            self.deallocations += 1;
            self.child_allocator.rawFree(buf, log2_buf_align, ra);
        }

        fn printStats(self: Self) void {
            std.debug.print("  Allocations: {d}, Deallocations: {d}, Leaks: {d}\n",
                           .{ self.allocations, self.deallocations, self.allocations - self.deallocations });
        }
    };

    var tracking_allocator = TrackingAllocator.init(allocator);
    const tracked_alloc = tracking_allocator.allocator();

    // Use the tracking allocator
    const tracked_memory1 = try tracked_alloc.alloc(i32, 5);
    const tracked_memory2 = try tracked_alloc.create(f32);

    tracked_alloc.free(tracked_memory1);
    tracked_alloc.destroy(tracked_memory2);

    tracking_allocator.printStats();

    // ================================
    // MEMORY POOL PATTERN
    // ================================
    std.debug.print("Memory pool pattern:\n", .{});

    const MemoryPool = struct {
        buffer: []u8,
        offset: usize,
        allocator_instance: std.mem.Allocator,

        const PoolSelf = @This();

        fn init(backing_allocator: std.mem.Allocator, size: usize) !PoolSelf {
            const buffer = try backing_allocator.alloc(u8, size);
            return PoolSelf{
                .buffer = buffer,
                .offset = 0,
                .allocator_instance = std.mem.Allocator{
                    .ptr = undefined, // Will be set later
                    .vtable = &.{
                        .alloc = poolAlloc,
                        .resize = poolResize,
                        .free = poolFree,
                    },
                },
            };
        }

        fn deinit(self: *PoolSelf, backing_allocator: std.mem.Allocator) void {
            backing_allocator.free(self.buffer);
        }

        fn allocator(self: *PoolSelf) std.mem.Allocator {
            var alloc = self.allocator_instance;
            alloc.ptr = self;
            return alloc;
        }

        fn reset(self: *PoolSelf) void {
            self.offset = 0;
        }

        fn poolAlloc(ctx: *anyopaque, len: usize, log2_ptr_align: u8, ra: usize) ?[*]u8 {
            _ = ra;
            const self: *PoolSelf = @ptrCast(@alignCast(ctx));
            const alignment = @as(usize, 1) << @as(u6, @intCast(log2_ptr_align));
            const aligned_offset = std.mem.alignForward(usize, self.offset, alignment);

            if (aligned_offset + len > self.buffer.len) {
                return null; // Out of memory
            }

            self.offset = aligned_offset + len;
            return self.buffer.ptr + aligned_offset;
        }

        fn poolResize(ctx: *anyopaque, buf: []u8, log2_buf_align: u8, new_len: usize, ra: usize) bool {
            _ = ctx; _ = buf; _ = log2_buf_align; _ = new_len; _ = ra;
            return false; // Simple pool doesn't support resize
        }

        fn poolFree(ctx: *anyopaque, buf: []u8, log2_buf_align: u8, ra: usize) void {
            _ = ctx; _ = buf; _ = log2_buf_align; _ = ra;
            // Simple pool doesn't free individual allocations
        }
    };

    var memory_pool = try MemoryPool.init(allocator, 1024);
    defer memory_pool.deinit(allocator);

    const pool_alloc = memory_pool.allocator();

    // Allocate from pool
    const pool_mem1 = try pool_alloc.alloc(i32, 5);
    const pool_mem2 = try pool_alloc.alloc(u8, 100);

    std.debug.print("  Pool allocation 1: {d} bytes\n", .{pool_mem1.len * @sizeOf(i32)});
    std.debug.print("  Pool allocation 2: {d} bytes\n", .{pool_mem2.len});
    std.debug.print("  Pool used: {d}/{d} bytes\n", .{ memory_pool.offset, memory_pool.buffer.len });

    // Reset pool (frees all allocations at once)
    memory_pool.reset();
    std.debug.print("  Pool after reset: {d}/{d} bytes\n", .{ memory_pool.offset, memory_pool.buffer.len });

    // ================================
    // SHARED POINTER SIMULATION
    // ================================
    std.debug.print("Reference counting pattern:\n", .{});

    const RefCounted = struct {
        data: i32,
        ref_count: usize,
        allocator_ref: std.mem.Allocator,

        const RefSelf = @This();

        fn create(alloc: std.mem.Allocator, value: i32) !*RefSelf {
            const self = try alloc.create(RefSelf);
            self.* = RefSelf{
                .data = value,
                .ref_count = 1,
                .allocator_ref = alloc,
            };
            return self;
        }

        fn retain(self: *RefSelf) *RefSelf {
            self.ref_count += 1;
            return self;
        }

        fn release(self: *RefSelf) void {
            self.ref_count -= 1;
            if (self.ref_count == 0) {
                const alloc = self.allocator_ref;
                alloc.destroy(self);
            }
        }

        fn getValue(self: *const RefSelf) i32 {
            return self.data;
        }

        fn getRefCount(self: *const RefSelf) usize {
            return self.ref_count;
        }
    };

    const shared_data = try RefCounted.create(allocator, 42);
    std.debug.print("  Initial ref count: {d}, value: {d}\n", .{ shared_data.getRefCount(), shared_data.getValue() });

    const shared_ref2 = shared_data.retain();
    const shared_ref3 = shared_data.retain();
    std.debug.print("  After retains: {d}\n", .{shared_data.getRefCount()});

    shared_ref2.release();
    std.debug.print("  After first release: {d}\n", .{shared_data.getRefCount()});

    shared_ref3.release();
    std.debug.print("  After second release: {d}\n", .{shared_data.getRefCount()});

    shared_data.release(); // Final release - memory is freed
    std.debug.print("  After final release (memory freed)\n", .{});

    std.debug.print("\n", .{});
}

//! Key Takeaways:
//!
//! 1. Pointers are explicit and type-safe in Zig
//! 2. Use & to get address, * to dereference
//! 3. Different pointer types: *T (single), [*]T (many), []T (slice)
//! 4. Stack memory is automatic, heap memory requires manual management
//! 5. Allocators provide memory management abstraction
//! 6. Use defer to ensure cleanup happens
//! 7. Optional pointers (?*T) prevent null pointer dereferences
//! 8. Pointer arithmetic is explicit and bounds-checked in debug mode
//! 9. Const pointers (*const T) prevent modification
//! 10. Memory safety is enforced at compile time where possible
//!
//! Next tutorial series: Intermediate concepts with comptime, generics, and more!
