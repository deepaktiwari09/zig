//! Tutorial 06: Structs and Enums in Zig
//!
//! This tutorial covers:
//! - Struct definition and initialization
//! - Struct methods and associated functions
//! - Field access and modification
//! - Enum definition and usage
//! - Enum with values and methods
//! - Tagged unions
//! - Packed structs for memory efficiency
//! - Anonymous structs and tuples

const std = @import("std");

pub fn main() !void {
    std.debug.print("=== Zig Structs and Enums Tutorial ===\n\n", .{});

    // ================================
    // 1. BASIC STRUCTS
    // ================================
    std.debug.print("1. Basic Structs:\n", .{});

    // Simple struct definition and usage
    const Person = struct {
        name: []const u8,
        age: u32,
        height: f32,

        // Method on struct
        fn greet(self: Person) void {
            std.debug.print("Hello, I'm {s}, {d} years old!\n", .{ self.name, self.age });
        }

        // Method that modifies the struct
        fn haveBirthday(self: *Person) void {
            self.age += 1;
        }

        // Associated function (like static method)
        fn create(name: []const u8, age: u32, height: f32) Person {
            return Person{
                .name = name,
                .age = age,
                .height = height,
            };
        }
    };

    // Create struct instances
    var alice = Person{
        .name = "Alice",
        .age = 25,
        .height = 165.0,
    };

    var bob = Person.create("Bob", 30, 180.5);

    std.debug.print("Alice: {s}, age {d}, height {d:.1}cm\n", .{ alice.name, alice.age, alice.height });
    std.debug.print("Bob: {s}, age {d}, height {d:.1}cm\n", .{ bob.name, bob.age, bob.height });

    // Call methods
    alice.greet();
    bob.greet();

    // Modify through method
    alice.haveBirthday();
    std.debug.print("After birthday, Alice is {d} years old\n", .{alice.age});

    std.debug.print("\n", .{});

    // ================================
    // 2. STRUCT INITIALIZATION PATTERNS
    // ================================
    std.debug.print("2. Struct Initialization Patterns:\n", .{});

    const Point = struct {
        x: f32,
        y: f32,

        // Default initialization
        fn init() Point {
            return Point{ .x = 0.0, .y = 0.0 };
        }

        // Constructor with parameters
        fn new(x: f32, y: f32) Point {
            return Point{ .x = x, .y = y };
        }

        // Distance calculation
        fn distance(self: Point, other: Point) f32 {
            const dx = self.x - other.x;
            const dy = self.y - other.y;
            return @sqrt(dx * dx + dy * dy);
        }

        // Translate point
        fn translate(self: *Point, dx: f32, dy: f32) void {
            self.x += dx;
            self.y += dy;
        }
    };

    // Different ways to create structs
    const origin = Point.init();
    var point1 = Point.new(3.0, 4.0);
    const point2 = Point{ .x = 6.0, .y = 8.0 };

    std.debug.print("Origin: ({d}, {d})\n", .{ origin.x, origin.y });
    std.debug.print("Point1: ({d}, {d})\n", .{ point1.x, point1.y });
    std.debug.print("Point2: ({d}, {d})\n", .{ point2.x, point2.y });

    const dist = point1.distance(point2);
    std.debug.print("Distance between points: {d:.2}\n", .{dist});

    // Modify point
    point1.translate(1.0, 1.0);
    std.debug.print("Point1 after translation: ({d}, {d})\n", .{ point1.x, point1.y });

    std.debug.print("\n", .{});

    // ================================
    // 3. NESTED STRUCTS
    // ================================
    std.debug.print("3. Nested Structs:\n", .{});

    const Address = struct {
        street: []const u8,
        city: []const u8,
        zip_code: []const u8,

        fn display(self: Address) void {
            std.debug.print("{s}, {s} {s}\n", .{ self.street, self.city, self.zip_code });
        }
    };

    const Employee = struct {
        id: u32,
        name: []const u8,
        address: Address,
        salary: f32,

        fn displayInfo(self: Employee) void {
            std.debug.print("Employee #{d}: {s}\n", .{ self.id, self.name });
            std.debug.print("Address: ");
            self.address.display();
            std.debug.print("Salary: ${d:.2}\n", .{self.salary});
        }

        fn giveRaise(self: *Employee, percentage: f32) void {
            self.salary *= (1.0 + percentage / 100.0);
        }
    };

    var employee = Employee{
        .id = 1001,
        .name = "John Doe",
        .address = Address{
            .street = "123 Main St",
            .city = "Anytown",
            .zip_code = "12345",
        },
        .salary = 50000.0,
    };

    employee.displayInfo();
    employee.giveRaise(10.0); // 10% raise
    std.debug.print("After 10%% raise: ${d:.2}\n", .{employee.salary});

    std.debug.print("\n", .{});

    // ================================
    // 4. BASIC ENUMS
    // ================================
    std.debug.print("4. Basic Enums:\n", .{});

    const Color = enum {
        red,
        green,
        blue,
        yellow,
        purple,

        // Method on enum
        fn isWarm(self: Color) bool {
            return switch (self) {
                .red, .yellow => true,
                .green, .blue, .purple => false,
            };
        }

        // Get hex value
        fn toHex(self: Color) []const u8 {
            return switch (self) {
                .red => "#FF0000",
                .green => "#00FF00",
                .blue => "#0000FF",
                .yellow => "#FFFF00",
                .purple => "#800080",
            };
        }
    };

    const favorite_color = Color.blue;
    const warm_color = Color.red;

    std.debug.print("Favorite color: {}\n", .{favorite_color});
    std.debug.print("Is blue warm? {}\n", .{favorite_color.isWarm()});
    std.debug.print("Is red warm? {}\n", .{warm_color.isWarm()});
    std.debug.print("Blue hex: {s}\n", .{favorite_color.toHex()});
    std.debug.print("Red hex: {s}\n", .{warm_color.toHex()});

    std.debug.print("\n", .{});

    // ================================
    // 5. ENUMS WITH VALUES
    // ================================
    std.debug.print("5. Enums with Values:\n", .{});

    const Planet = enum(u8) {
        mercury = 1,
        venus = 2,
        earth = 3,
        mars = 4,
        jupiter = 5,
        saturn = 6,
        uranus = 7,
        neptune = 8,

        fn distanceFromSun(self: Planet) f32 {
            return switch (self) {
                .mercury => 0.39,
                .venus => 0.72,
                .earth => 1.00,
                .mars => 1.52,
                .jupiter => 5.20,
                .saturn => 9.58,
                .uranus => 19.22,
                .neptune => 30.05,
            };
        }

        fn getName(self: Planet) []const u8 {
            return switch (self) {
                .mercury => "Mercury",
                .venus => "Venus",
                .earth => "Earth",
                .mars => "Mars",
                .jupiter => "Jupiter",
                .saturn => "Saturn",
                .uranus => "Uranus",
                .neptune => "Neptune",
            };
        }
    };

    const home_planet = Planet.earth;
    const red_planet = Planet.mars;

    std.debug.print("Home planet: {s} (distance: {d:.2} AU)\n",
                   .{ home_planet.getName(), home_planet.distanceFromSun() });
    std.debug.print("Red planet: {s} (distance: {d:.2} AU)\n",
                   .{ red_planet.getName(), red_planet.distanceFromSun() });

    // Enum ordinal values
    std.debug.print("Earth is planet #{d}\n", .{@intFromEnum(home_planet)});
    std.debug.print("Mars is planet #{d}\n", .{@intFromEnum(red_planet)});

    std.debug.print("\n", .{});

    // ================================
    // 6. TAGGED UNIONS
    // ================================
    std.debug.print("6. Tagged Unions:\n", .{});

    const Shape = union(enum) {
        circle: f32, // radius
        rectangle: struct { width: f32, height: f32 },
        triangle: struct { base: f32, height: f32 },

        fn area(self: Shape) f32 {
            return switch (self) {
                .circle => |radius| std.math.pi * radius * radius,
                .rectangle => |rect| rect.width * rect.height,
                .triangle => |tri| 0.5 * tri.base * tri.height,
            };
        }

        fn perimeter(self: Shape) f32 {
            return switch (self) {
                .circle => |radius| 2.0 * std.math.pi * radius,
                .rectangle => |rect| 2.0 * (rect.width + rect.height),
                .triangle => |tri| tri.base + 2.0 * @sqrt(tri.base * tri.base / 4.0 + tri.height * tri.height),
            };
        }

        fn describe(self: Shape) void {
            switch (self) {
                .circle => |radius| std.debug.print("Circle with radius {d:.1}\n", .{radius}),
                .rectangle => |rect| std.debug.print("Rectangle {d:.1} x {d:.1}\n", .{ rect.width, rect.height }),
                .triangle => |tri| std.debug.print("Triangle base {d:.1}, height {d:.1}\n", .{ tri.base, tri.height }),
            }
        }
    };

    const shapes = [_]Shape{
        Shape{ .circle = 5.0 },
        Shape{ .rectangle = .{ .width = 4.0, .height = 6.0 } },
        Shape{ .triangle = .{ .base = 8.0, .height = 3.0 } },
    };

    for (shapes) |shape| {
        shape.describe();
        std.debug.print("  Area: {d:.2}, Perimeter: {d:.2}\n", .{ shape.area(), shape.perimeter() });
    }

    std.debug.print("\n", .{});

    // ================================
    // 7. PACKED STRUCTS
    // ================================
    std.debug.print("7. Packed Structs:\n", .{});

    // Regular struct
    const RegularStruct = struct {
        a: u8,
        b: u16,
        c: u8,
    };

    // Packed struct (no padding)
    const PackedStruct = packed struct {
        a: u8,
        b: u16,
        c: u8,
    };

    // Bit-packed struct
    const Flags = packed struct {
        is_visible: bool,
        is_enabled: bool,
        is_selected: bool,
        priority: u3, // 3-bit field (0-7)
        category: u2, // 2-bit field (0-3)
    };

    std.debug.print("Regular struct size: {d} bytes\n", .{@sizeOf(RegularStruct)});
    std.debug.print("Packed struct size: {d} bytes\n", .{@sizeOf(PackedStruct)});
    std.debug.print("Flags struct size: {d} bytes\n", .{@sizeOf(Flags)});

    var flags = Flags{
        .is_visible = true,
        .is_enabled = false,
        .is_selected = true,
        .priority = 5,
        .category = 2,
    };

    std.debug.print("Flags: visible={}, enabled={}, selected={}, priority={d}, category={d}\n",
                   .{ flags.is_visible, flags.is_enabled, flags.is_selected, flags.priority, flags.category });

    std.debug.print("\n", .{});

    // ================================
    // 8. ANONYMOUS STRUCTS AND TUPLES
    // ================================
    std.debug.print("8. Anonymous Structs and Tuples:\n", .{});

    // Anonymous struct
    const config = .{
        .debug = true,
        .max_connections = 100,
        .timeout = 30.0,
    };

    std.debug.print("Config: debug={}, max_connections={d}, timeout={d}\n",
                   .{ config.debug, config.max_connections, config.timeout });

    // Tuple (anonymous struct with numbered fields)
    const coordinates = .{ 10.5, 20.3, 15.7 };
    std.debug.print("Coordinates: x={d}, y={d}, z={d}\n", .{ coordinates[0], coordinates[1], coordinates[2] });

    // Function returning anonymous struct
    const stats = calculateStats([_]f32{ 1.0, 2.0, 3.0, 4.0, 5.0 });
    std.debug.print("Stats: min={d}, max={d}, avg={d:.2}\n", .{ stats.min, stats.max, stats.avg });

    std.debug.print("\n", .{});

    // ================================
    // 9. STRUCT COMPOSITION AND INHERITANCE-LIKE PATTERNS
    // ================================
    std.debug.print("9. Struct Composition:\n", .{});

    const Animal = struct {
        name: []const u8,
        age: u32,

        fn makeSound(self: Animal) void {
            std.debug.print("{s} makes a generic animal sound\n", .{self.name});
        }

        fn getAge(self: Animal) u32 {
            return self.age;
        }
    };

    const Dog = struct {
        animal: Animal, // Composition
        breed: []const u8,

        fn init(name: []const u8, age: u32, breed: []const u8) Dog {
            return Dog{
                .animal = Animal{ .name = name, .age = age },
                .breed = breed,
            };
        }

        fn bark(self: Dog) void {
            std.debug.print("{s} the {s} barks: Woof!\n", .{ self.animal.name, self.breed });
        }

        fn getInfo(self: Dog) void {
            std.debug.print("Dog: {s}, Age: {d}, Breed: {s}\n",
                           .{ self.animal.name, self.animal.age, self.breed });
        }
    };

    const buddy = Dog.init("Buddy", 3, "Golden Retriever");
    buddy.getInfo();
    buddy.bark();
    buddy.animal.makeSound();

    std.debug.print("\n", .{});

    // Demonstrate more advanced patterns
    try demonstrateAdvancedPatterns();
}

// Helper function for anonymous struct example
fn calculateStats(numbers: []const f32) struct { min: f32, max: f32, avg: f32 } {
    if (numbers.len == 0) return .{ .min = 0, .max = 0, .avg = 0 };

    var min_val = numbers[0];
    var max_val = numbers[0];
    var sum: f32 = 0;

    for (numbers) |num| {
        if (num < min_val) min_val = num;
        if (num > max_val) max_val = num;
        sum += num;
    }

    return .{
        .min = min_val,
        .max = max_val,
        .avg = sum / @as(f32, @floatFromInt(numbers.len)),
    };
}

fn demonstrateAdvancedPatterns() !void {
    std.debug.print("=== Advanced Struct and Enum Patterns ===\n", .{});

    // ================================
    // STATE MACHINE WITH ENUMS
    // ================================
    std.debug.print("State Machine Pattern:\n", .{});

    const State = enum {
        idle,
        running,
        paused,
        stopped,

        fn transition(self: State, action: Action) State {
            return switch (self) {
                .idle => switch (action) {
                    .start => .running,
                    else => self,
                },
                .running => switch (action) {
                    .pause => .paused,
                    .stop => .stopped,
                    else => self,
                },
                .paused => switch (action) {
                    .resume => .running,
                    .stop => .stopped,
                    else => self,
                },
                .stopped => switch (action) {
                    .start => .running,
                    else => self,
                },
            };
        }

        fn canTransition(self: State, action: Action) bool {
            return self.transition(action) != self;
        }
    };

    const Action = enum { start, pause, resume, stop };

    var current_state = State.idle;
    const actions = [_]Action{ .start, .pause, .resume, .stop, .start };

    for (actions) |action| {
        const old_state = current_state;
        current_state = current_state.transition(action);
        std.debug.print("{} --{}--> {}\n", .{ old_state, action, current_state });
    }

    std.debug.print("\n", .{});

    // ================================
    // GENERIC STRUCTS
    // ================================
    std.debug.print("Generic Structs:\n", .{});

    const Vector = struct {
        fn VectorType(comptime T: type, comptime size: usize) type {
            return struct {
                data: [size]T,

                const Self = @This();

                fn init(values: [size]T) Self {
                    return Self{ .data = values };
                }

                fn get(self: Self, index: usize) T {
                    return self.data[index];
                }

                fn set(self: *Self, index: usize, value: T) void {
                    self.data[index] = value;
                }

                fn dot(self: Self, other: Self) T {
                    var result: T = 0;
                    for (self.data, other.data) |a, b| {
                        result += a * b;
                    }
                    return result;
                }

                fn magnitude(self: Self) f32 {
                    var sum: T = 0;
                    for (self.data) |val| {
                        sum += val * val;
                    }
                    return @sqrt(@as(f32, @floatFromInt(sum)));
                }
            };
        }
    };

    const Vec3i = Vector.VectorType(i32, 3);
    const Vec3f = Vector.VectorType(f32, 3);

    var vec1 = Vec3i.init([_]i32{ 1, 2, 3 });
    var vec2 = Vec3i.init([_]i32{ 4, 5, 6 });

    std.debug.print("Vector1: [{d}, {d}, {d}]\n", .{ vec1.get(0), vec1.get(1), vec1.get(2) });
    std.debug.print("Vector2: [{d}, {d}, {d}]\n", .{ vec2.get(0), vec2.get(1), vec2.get(2) });
    std.debug.print("Dot product: {d}\n", .{vec1.dot(vec2)});

    var vec3f = Vec3f.init([_]f32{ 3.0, 4.0, 0.0 });
    std.debug.print("Float vector magnitude: {d:.2}\n", .{vec3f.magnitude()});

    std.debug.print("\n", .{});

    // ================================
    // ERROR ENUMS AND RESULT TYPES
    // ================================
    std.debug.print("Error Handling with Enums:\n", .{});

    const MathError = error{
        DivisionByZero,
        NegativeSquareRoot,
        Overflow,
    };

    const Result = union(enum) {
        ok: f32,
        err: MathError,

        fn isOk(self: Result) bool {
            return switch (self) {
                .ok => true,
                .err => false,
            };
        }

        fn unwrap(self: Result) !f32 {
            return switch (self) {
                .ok => |value| value,
                .err => |e| e,
            };
        }
    };

    const Calculator = struct {
        fn divide(a: f32, b: f32) Result {
            if (b == 0) {
                return Result{ .err = MathError.DivisionByZero };
            }
            return Result{ .ok = a / b };
        }

        fn sqrt(x: f32) Result {
            if (x < 0) {
                return Result{ .err = MathError.NegativeSquareRoot };
            }
            return Result{ .ok = @sqrt(x) };
        }
    };

    const division_result = Calculator.divide(10, 2);
    const sqrt_result = Calculator.sqrt(16);
    const error_result = Calculator.divide(10, 0);

    std.debug.print("10 / 2 = ");
    if (division_result.isOk()) {
        std.debug.print("{d}\n", .{division_result.unwrap() catch unreachable});
    } else {
        std.debug.print("Error!\n", .{});
    }

    std.debug.print("sqrt(16) = ");
    if (sqrt_result.isOk()) {
        std.debug.print("{d}\n", .{sqrt_result.unwrap() catch unreachable});
    } else {
        std.debug.print("Error!\n", .{});
    }

    std.debug.print("10 / 0 = ");
    if (error_result.isOk()) {
        std.debug.print("{d}\n", .{error_result.unwrap() catch unreachable});
    } else {
        std.debug.print("Error: Division by zero!\n", .{});
    }

    std.debug.print("\n", .{});
}

//! Key Takeaways:
//!
//! 1. Structs define custom data types with named fields
//! 2. Methods are functions with 'self' parameter
//! 3. Use '*Self' for methods that modify the struct
//! 4. Enums define a set of named constants
//! 5. Tagged unions combine enums with data (union(enum))
//! 6. Packed structs control memory layout precisely
//! 7. Anonymous structs (.{}) create lightweight data structures
//! 8. Composition preferred over inheritance in Zig
//! 9. Generic structs use comptime parameters
//! 10. Switch statements work perfectly with enums
//!
//! Next: 07_error_handling.zig - Learn Zig's unique error handling approach!
