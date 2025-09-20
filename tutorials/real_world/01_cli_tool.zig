//! Tutorial: Building a CLI Tool in Zig
//!
//! This tutorial demonstrates building a real-world command-line tool that:
//! - Parses command-line arguments
//! - Reads and writes files
//! - Handles errors gracefully
//! - Processes text data
//! - Uses standard library features
//! - Follows Zig best practices
//!
//! The tool we'll build is a "word counter" that can:
//! - Count words, lines, and characters in files
//! - Process multiple files
//! - Output results in different formats
//! - Handle various text encodings

const std = @import("std");
const print = std.debug.print;
const ArrayList = std.ArrayList;
const Allocator = std.mem.Allocator;

// ================================
// COMMAND LINE ARGUMENT PARSING
// ================================

const CliArgs = struct {
    files: ArrayList([]const u8),
    count_words: bool = true,
    count_lines: bool = false,
    count_chars: bool = false,
    output_format: OutputFormat = .human,
    verbose: bool = false,
    help: bool = false,

    const OutputFormat = enum {
        human,
        json,
        csv,
    };

    fn init(allocator: Allocator) CliArgs {
        return CliArgs{
            .files = ArrayList([]const u8).init(allocator),
        };
    }

    fn deinit(self: *CliArgs) void {
        self.files.deinit();
    }

    fn parse(allocator: Allocator, args: [][:0]u8) !CliArgs {
        var cli_args = CliArgs.init(allocator);
        errdefer cli_args.deinit();

        var i: usize = 1; // Skip program name
        while (i < args.len) : (i += 1) {
            const arg = args[i];

            if (std.mem.eql(u8, arg, "--help") or std.mem.eql(u8, arg, "-h")) {
                cli_args.help = true;
            } else if (std.mem.eql(u8, arg, "--verbose") or std.mem.eql(u8, arg, "-v")) {
                cli_args.verbose = true;
            } else if (std.mem.eql(u8, arg, "--lines") or std.mem.eql(u8, arg, "-l")) {
                cli_args.count_lines = true;
            } else if (std.mem.eql(u8, arg, "--chars") or std.mem.eql(u8, arg, "-c")) {
                cli_args.count_chars = true;
            } else if (std.mem.eql(u8, arg, "--words") or std.mem.eql(u8, arg, "-w")) {
                cli_args.count_words = true;
            } else if (std.mem.eql(u8, arg, "--format")) {
                i += 1;
                if (i >= args.len) return error.MissingFormatValue;

                const format_str = args[i];
                if (std.mem.eql(u8, format_str, "json")) {
                    cli_args.output_format = .json;
                } else if (std.mem.eql(u8, format_str, "csv")) {
                    cli_args.output_format = .csv;
                } else if (std.mem.eql(u8, format_str, "human")) {
                    cli_args.output_format = .human;
                } else {
                    return error.InvalidFormat;
                }
            } else if (!std.mem.startsWith(u8, arg, "-")) {
                // It's a filename
                try cli_args.files.append(arg);
            } else {
                print("Unknown argument: {s}\n", .{arg});
                return error.UnknownArgument;
            }
        }

        // If no specific counts requested, default to all
        if (!cli_args.count_words and !cli_args.count_lines and !cli_args.count_chars) {
            cli_args.count_words = true;
            cli_args.count_lines = true;
            cli_args.count_chars = true;
        }

        return cli_args;
    }
};

// ================================
// FILE STATISTICS
// ================================

const FileStats = struct {
    filename: []const u8,
    word_count: u64 = 0,
    line_count: u64 = 0,
    char_count: u64 = 0,
    error_message: ?[]const u8 = null,

    fn analyze(allocator: Allocator, filename: []const u8) !FileStats {
        var stats = FileStats{ .filename = filename };

        // Read file contents
        const file_content = readFileContents(allocator, filename) catch |err| {
            const error_msg = try std.fmt.allocPrint(allocator, "Failed to read file: {}", .{err});
            stats.error_message = error_msg;
            return stats;
        };
        defer allocator.free(file_content);

        // Count characters (including whitespace)
        stats.char_count = file_content.len;

        // Count lines
        stats.line_count = 1; // At least one line if file exists
        for (file_content) |char| {
            if (char == '\n') {
                stats.line_count += 1;
            }
        }

        // Count words
        stats.word_count = countWords(file_content);

        return stats;
    }

    fn print(self: FileStats, format: CliArgs.OutputFormat, counts: struct {
        words: bool,
        lines: bool,
        chars: bool,
    }) void {
        if (self.error_message) |err_msg| {
            print("Error processing {s}: {s}\n", .{ self.filename, err_msg });
            return;
        }

        switch (format) {
            .human => self.printHuman(counts),
            .json => self.printJson(counts),
            .csv => self.printCsv(counts),
        }
    }

    fn printHuman(self: FileStats, counts: anytype) void {
        print("{s}: ", .{self.filename});

        var first = true;
        if (counts.words) {
            if (!first) print(", ");
            print("{d} words", .{self.word_count});
            first = false;
        }
        if (counts.lines) {
            if (!first) print(", ");
            print("{d} lines", .{self.line_count});
            first = false;
        }
        if (counts.chars) {
            if (!first) print(", ");
            print("{d} characters", .{self.char_count});
            first = false;
        }
        print("\n");
    }

    fn printJson(self: FileStats, counts: anytype) void {
        print("{{\"filename\": \"{s}\"", .{self.filename});

        if (counts.words) print(", \"words\": {d}", .{self.word_count});
        if (counts.lines) print(", \"lines\": {d}", .{self.line_count});
        if (counts.chars) print(", \"characters\": {d}", .{self.char_count});

        print("}}\n");
    }

    fn printCsv(self: FileStats, counts: anytype) void {
        print("{s}", .{self.filename});

        if (counts.words) print(",{d}", .{self.word_count});
        if (counts.lines) print(",{d}", .{self.line_count});
        if (counts.chars) print(",{d}", .{self.char_count});

        print("\n");
    }
};

// ================================
// CORE FUNCTIONALITY
// ================================

fn readFileContents(allocator: Allocator, filename: []const u8) ![]u8 {
    const file = std.fs.cwd().openFile(filename, .{}) catch |err| switch (err) {
        error.FileNotFound => {
            print("Error: File '{s}' not found\n", .{filename});
            return err;
        },
        error.AccessDenied => {
            print("Error: Permission denied reading '{s}'\n", .{filename});
            return err;
        },
        else => return err,
    };
    defer file.close();

    const file_size = try file.getEndPos();
    const contents = try allocator.alloc(u8, file_size);
    _ = try file.readAll(contents);

    return contents;
}

fn countWords(text: []const u8) u64 {
    var word_count: u64 = 0;
    var in_word = false;

    for (text) |char| {
        const is_whitespace = char == ' ' or char == '\t' or char == '\n' or char == '\r';

        if (is_whitespace) {
            in_word = false;
        } else if (!in_word) {
            in_word = true;
            word_count += 1;
        }
    }

    return word_count;
}

// ================================
// HELP AND USAGE
// ================================

fn printHelp(program_name: []const u8) void {
    print("Word Counter - A simple text analysis tool written in Zig\n\n");
    print("USAGE:\n");
    print("    {s} [OPTIONS] [FILES...]\n\n", .{program_name});
    print("OPTIONS:\n");
    print("    -h, --help          Show this help message\n");
    print("    -v, --verbose       Enable verbose output\n");
    print("    -w, --words         Count words (default if no flags specified)\n");
    print("    -l, --lines         Count lines\n");
    print("    -c, --chars         Count characters\n");
    print("    --format FORMAT     Output format: human (default), json, csv\n\n");
    print("EXAMPLES:\n");
    print("    {s} file.txt                    # Count words, lines, and chars\n", .{program_name});
    print("    {s} -w file1.txt file2.txt      # Count only words in multiple files\n", .{program_name});
    print("    {s} --format json *.txt         # Output results as JSON\n", .{program_name});
    print("    {s} -l -c document.md           # Count lines and characters only\n", .{program_name});
}

// ================================
// MAIN APPLICATION LOGIC
// ================================

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    // Get command line arguments
    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);

    // Parse arguments
    var cli_args = CliArgs.parse(allocator, args) catch |err| {
        switch (err) {
            error.UnknownArgument => {
                print("Use --help for usage information\n");
                std.process.exit(1);
            },
            error.MissingFormatValue => {
                print("Error: --format requires a value (human, json, csv)\n");
                std.process.exit(1);
            },
            error.InvalidFormat => {
                print("Error: Invalid format. Use human, json, or csv\n");
                std.process.exit(1);
            },
            else => return err,
        }
    };
    defer cli_args.deinit();

    // Show help if requested
    if (cli_args.help) {
        printHelp(args[0]);
        return;
    }

    // Check if we have files to process
    if (cli_args.files.items.len == 0) {
        print("Error: No files specified\n");
        print("Use --help for usage information\n");
        std.process.exit(1);
    }

    // Print CSV header if needed
    if (cli_args.output_format == .csv) {
        print("filename");
        if (cli_args.count_words) print(",words");
        if (cli_args.count_lines) print(",lines");
        if (cli_args.count_chars) print(",characters");
        print("\n");
    }

    // Process each file
    var total_stats = FileStats{ .filename = "TOTAL" };
    var processed_files: u32 = 0;

    for (cli_args.files.items) |filename| {
        if (cli_args.verbose) {
            print("Processing: {s}...\n", .{filename});
        }

        const stats = FileStats.analyze(allocator, filename) catch |err| {
            print("Error analyzing {s}: {}\n", .{ filename, err });
            continue;
        };

        // Print individual file stats
        const counts = .{
            .words = cli_args.count_words,
            .lines = cli_args.count_lines,
            .chars = cli_args.count_chars,
        };

        if (cli_args.output_format == .json) {
            if (processed_files > 0) print(",\n");
            if (processed_files == 0 and cli_args.files.items.len > 1) print("[\n");
        }

        stats.print(cli_args.output_format, counts);

        // Add to totals if no error
        if (stats.error_message == null) {
            total_stats.word_count += stats.word_count;
            total_stats.line_count += stats.line_count;
            total_stats.char_count += stats.char_count;
            processed_files += 1;
        }
    }

    // Print totals if multiple files were processed successfully
    if (processed_files > 1) {
        if (cli_args.output_format == .json) {
            print(",\n");
            total_stats.print(cli_args.output_format, .{
                .words = cli_args.count_words,
                .lines = cli_args.count_lines,
                .chars = cli_args.count_chars,
            });
            print("]\n");
        } else {
            print("---\n");
            total_stats.print(cli_args.output_format, .{
                .words = cli_args.count_words,
                .lines = cli_args.count_lines,
                .chars = cli_args.count_chars,
            });
        }
    } else if (cli_args.output_format == .json and cli_args.files.items.len > 1) {
        print("]\n");
    }

    if (cli_args.verbose) {
        print("Processed {d} files successfully\n", .{processed_files});
    }
}

// ================================
// TESTING
// ================================

const testing = std.testing;

test "word counting" {
    try testing.expectEqual(@as(u64, 0), countWords(""));
    try testing.expectEqual(@as(u64, 1), countWords("hello"));
    try testing.expectEqual(@as(u64, 2), countWords("hello world"));
    try testing.expectEqual(@as(u64, 3), countWords("one two three"));
    try testing.expectEqual(@as(u64, 3), countWords("  one   two   three  "));
    try testing.expectEqual(@as(u64, 4), countWords("line1\nline2 word\tword"));
}

test "argument parsing - help flag" {
    var args = [_][:0]u8{ "wordcount", "--help" };
    var cli_args = try CliArgs.parse(testing.allocator, &args);
    defer cli_args.deinit();

    try testing.expect(cli_args.help);
}

test "argument parsing - verbose flag" {
    var args = [_][:0]u8{ "wordcount", "-v", "file.txt" };
    var cli_args = try CliArgs.parse(testing.allocator, &args);
    defer cli_args.deinit();

    try testing.expect(cli_args.verbose);
    try testing.expectEqual(@as(usize, 1), cli_args.files.items.len);
}

test "argument parsing - format option" {
    var args = [_][:0]u8{ "wordcount", "--format", "json", "file.txt" };
    var cli_args = try CliArgs.parse(testing.allocator, &args);
    defer cli_args.deinit();

    try testing.expectEqual(CliArgs.OutputFormat.json, cli_args.output_format);
}

test "argument parsing - multiple files" {
    var args = [_][:0]u8{ "wordcount", "file1.txt", "file2.txt", "file3.txt" };
    var cli_args = try CliArgs.parse(testing.allocator, &args);
    defer cli_args.deinit();

    try testing.expectEqual(@as(usize, 3), cli_args.files.items.len);
}

// ================================
// DEMO AND EXAMPLES
// ================================

/// Create sample files for demonstration
fn createSampleFiles(allocator: Allocator) !void {
    // Create sample text file
    const sample1 =
        \\Hello, World!
        \\This is a sample text file for testing our word counter.
        \\It has multiple lines and various punctuation marks.
        \\
        \\Let's see how many words, lines, and characters it contains!
    ;

    const sample2 =
        \\# Markdown Example
        \\
        \\This is a **markdown** file with:
        \\- Lists
        \\- *Italic* text
        \\- `Code snippets`
        \\
        \\## Section 2
        \\
        \\More content here with different formatting.
    ;

    try std.fs.cwd().writeFile("sample1.txt", sample1);
    try std.fs.cwd().writeFile("sample2.md", sample2);

    _ = allocator; // Suppress unused parameter warning
}

/// Demonstrate the CLI tool functionality
pub fn runDemo() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    print("=== CLI Tool Demo ===\n\n");

    // Create sample files
    try createSampleFiles(allocator);
    defer {
        std.fs.cwd().deleteFile("sample1.txt") catch {};
        std.fs.cwd().deleteFile("sample2.md") catch {};
    }

    print("Created sample files: sample1.txt, sample2.md\n\n");

    // Demo 1: Basic usage
    print("1. Basic word counting:\n");
    const stats1 = try FileStats.analyze(allocator, "sample1.txt");
    stats1.print(.human, .{ .words = true, .lines = true, .chars = true });

    print("\n2. JSON output format:\n");
    stats1.print(.json, .{ .words = true, .lines = true, .chars = true });

    print("\n3. CSV output format:\n");
    print("filename,words,lines,characters\n");
    stats1.print(.csv, .{ .words = true, .lines = true, .chars = true });

    print("\n4. Only word count:\n");
    stats1.print(.human, .{ .words = true, .lines = false, .chars = false });

    print("\nDemo completed! Try running with different arguments:\n");
    print("  zig run 01_cli_tool.zig -- --help\n");
    print("  zig run 01_cli_tool.zig -- sample1.txt\n");
    print("  zig run 01_cli_tool.zig -- --format json sample*.txt\n");
}

//! Building and Running:
//!
//! 1. Compile and run:
//!    zig run 01_cli_tool.zig
//!
//! 2. Build executable:
//!    zig build-exe 01_cli_tool.zig
//!    ./01_cli_tool --help
//!
//! 3. Run tests:
//!    zig test 01_cli_tool.zig
//!
//! 4. Example usage:
//!    ./wordcount file.txt
//!    ./wordcount --format json *.txt
//!    ./wordcount -l -c document.md
//!
//! Key Features Demonstrated:
//! - Command-line argument parsing
//! - File I/O operations
//! - Error handling and reporting
//! - Multiple output formats
//! - Memory management with allocators
//! - Testing CLI applications
//! - Real-world application structure
//!
//! This example shows how Zig's features work together in a practical application:
//! - Strong type safety prevents common bugs
//! - Explicit error handling makes failures visible
//! - Manual memory management gives control over resources
//! - Comptime features enable flexible, performant code
//! - Built-in testing framework ensures code quality
