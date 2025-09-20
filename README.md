# Zig Programming Language Tutorial Series

Welcome to the comprehensive Zig programming language tutorial series! This collection of files will take you from a complete beginner to an advanced Zig programmer with real-world application knowledge.

## What is Zig?

Zig is a general-purpose programming language and toolchain for maintaining robust, optimal, and reusable software. It focuses on:

- **Safety**: Prevents common programming errors like buffer overflows and null pointer dereferences
- **Performance**: Compiles to efficient machine code with manual memory management
- **Simplicity**: Clean syntax with no hidden control flow or memory allocations
- **Interoperability**: Works seamlessly with C libraries and can compile C code

## Tutorial Structure

### 📚 Basics (`tutorials/basics/`)
Start here if you're new to Zig or programming in general.

1. **01_hello_world.zig** - Your first Zig program
2. **02_variables_and_types.zig** - Understanding Zig's type system
3. **03_control_flow.zig** - If statements, loops, and switches
4. **04_functions.zig** - Defining and calling functions
5. **05_arrays_and_slices.zig** - Working with collections
6. **06_structs_and_enums.zig** - Custom data types
7. **07_error_handling.zig** - Zig's unique error handling approach
8. **08_pointers_and_memory.zig** - Understanding memory management

### 🔧 Intermediate (`tutorials/intermediate/`)
Build upon the basics with more complex concepts.

1. **01_comptime.zig** - Compile-time code execution
2. **02_generics.zig** - Generic programming with types
3. **03_allocators.zig** - Memory allocation strategies
4. **04_testing.zig** - Writing and running tests
5. **05_modules.zig** - Organizing code into modules
6. **06_optionals_and_unions.zig** - Advanced type concepts
7. **07_async_await.zig** - Asynchronous programming
8. **08_c_interop.zig** - Interfacing with C libraries

### 🚀 Advanced (`tutorials/advanced/`)
Master advanced Zig concepts and patterns.

1. **01_metaprogramming.zig** - Advanced compile-time programming
2. **02_custom_allocators.zig** - Building your own allocators
3. **03_packed_structs.zig** - Low-level data layout control
4. **04_inline_assembly.zig** - Embedding assembly code
5. **05_build_system.zig** - Using Zig's build system
6. **06_cross_compilation.zig** - Compiling for different targets
7. **07_performance_optimization.zig** - Writing high-performance code
8. **08_undefined_behavior.zig** - Understanding and avoiding UB

### 🌍 Real World (`tutorials/real_world/`)
Apply your knowledge to practical projects.

1. **01_cli_tool.zig** - Command-line argument parsing and file I/O
2. **02_web_server.zig** - Building a simple HTTP server
3. **03_json_parser.zig** - Parsing and generating JSON
4. **04_database_connection.zig** - Working with databases
5. **05_game_engine_basics.zig** - Graphics and game development
6. **06_embedded_programming.zig** - Programming microcontrollers
7. **07_networking.zig** - TCP/UDP networking
8. **08_system_programming.zig** - OS-level programming

## Prerequisites

- Basic understanding of programming concepts (variables, functions, loops)
- Zig compiler installed (version 0.11.0 or later recommended)

## Installation

### Download Zig
Visit [ziglang.org/download](https://ziglang.org/download/) and download the latest version for your platform.

### Verify Installation
```bash
zig version
```

## How to Use This Tutorial

1. **Start with basics**: Even if you're an experienced programmer, start with the basics to understand Zig's unique features
2. **Run the code**: Each tutorial file is executable. Use `zig run filename.zig` to execute
3. **Experiment**: Modify the code, break things, and fix them to learn
4. **Practice**: Try implementing similar concepts in your own programs
5. **Build projects**: Use the real-world examples as starting points for your own projects

## Running Tutorial Files

```bash
# Navigate to the zig directory
cd zig

# Run a basic tutorial
zig run tutorials/basics/01_hello_world.zig

# Run with optimization
zig run -O ReleaseFast tutorials/basics/01_hello_world.zig

# Compile without running
zig build-exe tutorials/basics/01_hello_world.zig
```

## Key Zig Concepts You'll Learn

- **Comptime**: Code that runs at compile time
- **Error handling**: Using `try`, `catch`, and error unions
- **Memory management**: Allocators and manual memory control
- **Safety**: Preventing undefined behavior
- **Interoperability**: Working with C and other languages
- **Performance**: Zero-cost abstractions and optimal code generation

## Resources

- [Official Zig Documentation](https://ziglang.org/documentation/master/)
- [Zig Standard Library](https://ziglang.org/documentation/master/std/)
- [Zig Community](https://github.com/ziglang/zig/wiki/Community)
- [Zig by Example](https://zig-by-example.com/)

## Contributing

Found an error or want to improve a tutorial? Feel free to:
1. Fix typos or unclear explanations
2. Add more examples
3. Suggest additional topics
4. Optimize existing code

## Learning Path Recommendation

1. Complete all **Basics** tutorials in order
2. Work through **Intermediate** tutorials (you can skip async/await if not needed)
3. Pick **Advanced** topics based on your interests
4. Build **Real World** projects to solidify your knowledge

Happy coding with Zig! 🦎

## Quick Reference

| Concept | Syntax | Example |
|---------|--------|---------|
| Variable | `var name: type = value;` | `var x: i32 = 42;` |
| Constant | `const name = value;` | `const PI = 3.14159;` |
| Function | `fn name(args) return_type { }` | `fn add(a: i32, b: i32) i32 { return a + b; }` |
| Error | `error_type!return_type` | `fn divide(a: f32, b: f32) !f32` |
| Optional | `?type` | `var maybe_number: ?i32 = null;` |
| Array | `[N]type` | `var arr: [5]i32 = [_]i32{1,2,3,4,5};` |
| Slice | `[]type` | `var slice: []i32 = arr[0..3];` |