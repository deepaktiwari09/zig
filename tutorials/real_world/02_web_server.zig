//! Tutorial: Building a Web Server in Zig
//!
//! This tutorial demonstrates building a real-world HTTP server that:
//! - Handles HTTP requests and responses
//! - Serves static files
//! - Implements basic routing
//! - Manages concurrent connections
//! - Uses Zig's networking capabilities
//! - Demonstrates memory management in network applications
//!
//! The server we'll build supports:
//! - GET requests for static files
//! - JSON API endpoints
//! - Basic HTTP status codes
//! - Concurrent client handling
//! - Error handling and logging

const std = @import("std");
const net = std.net;
const print = std.debug.print;
const ArrayList = std.ArrayList;
const Allocator = std.mem.Allocator;
const Thread = std.Thread;

// ================================
// HTTP STRUCTURES
// ================================

const HttpMethod = enum {
    GET,
    POST,
    PUT,
    DELETE,
    HEAD,
    OPTIONS,

    fn fromString(method_str: []const u8) ?HttpMethod {
        if (std.mem.eql(u8, method_str, "GET")) return .GET;
        if (std.mem.eql(u8, method_str, "POST")) return .POST;
        if (std.mem.eql(u8, method_str, "PUT")) return .PUT;
        if (std.mem.eql(u8, method_str, "DELETE")) return .DELETE;
        if (std.mem.eql(u8, method_str, "HEAD")) return .HEAD;
        if (std.mem.eql(u8, method_str, "OPTIONS")) return .OPTIONS;
        return null;
    }

    fn toString(self: HttpMethod) []const u8 {
        return switch (self) {
            .GET => "GET",
            .POST => "POST",
            .PUT => "PUT",
            .DELETE => "DELETE",
            .HEAD => "HEAD",
            .OPTIONS => "OPTIONS",
        };
    }
};

const HttpStatus = enum(u16) {
    OK = 200,
    Created = 201,
    NoContent = 204,
    BadRequest = 400,
    NotFound = 404,
    MethodNotAllowed = 405,
    InternalServerError = 500,

    fn toString(self: HttpStatus) []const u8 {
        return switch (self) {
            .OK => "200 OK",
            .Created => "201 Created",
            .NoContent => "204 No Content",
            .BadRequest => "400 Bad Request",
            .NotFound => "404 Not Found",
            .MethodNotAllowed => "405 Method Not Allowed",
            .InternalServerError => "500 Internal Server Error",
        };
    }
};

const HttpHeaders = struct {
    content_type: []const u8 = "text/plain",
    content_length: ?usize = null,
    connection: []const u8 = "close",

    fn write(self: HttpHeaders, writer: anytype) !void {
        try writer.print("Content-Type: {s}\r\n", .{self.content_type});
        if (self.content_length) |length| {
            try writer.print("Content-Length: {d}\r\n", .{length});
        }
        try writer.print("Connection: {s}\r\n", .{self.connection});
    }
};

const HttpRequest = struct {
    method: HttpMethod,
    path: []const u8,
    version: []const u8,
    headers: std.StringHashMap([]const u8),
    body: []const u8,

    fn init(allocator: Allocator) HttpRequest {
        return HttpRequest{
            .method = .GET,
            .path = "/",
            .version = "HTTP/1.1",
            .headers = std.StringHashMap([]const u8).init(allocator),
            .body = "",
        };
    }

    fn deinit(self: *HttpRequest) void {
        self.headers.deinit();
    }

    fn parse(allocator: Allocator, raw_request: []const u8) !HttpRequest {
        var request = HttpRequest.init(allocator);
        errdefer request.deinit();

        var lines = std.mem.split(u8, raw_request, "\r\n");

        // Parse request line
        const request_line = lines.next() orelse return error.InvalidRequest;
        var parts = std.mem.split(u8, request_line, " ");

        const method_str = parts.next() orelse return error.InvalidRequest;
        request.method = HttpMethod.fromString(method_str) orelse return error.InvalidMethod;

        request.path = parts.next() orelse return error.InvalidRequest;
        request.version = parts.next() orelse return error.InvalidRequest;

        // Parse headers
        while (lines.next()) |line| {
            if (line.len == 0) break; // Empty line marks end of headers

            if (std.mem.indexOf(u8, line, ": ")) |colon_pos| {
                const key = line[0..colon_pos];
                const value = line[colon_pos + 2..];
                try request.headers.put(key, value);
            }
        }

        // Rest is body (simplified - doesn't handle chunked encoding)
        const remaining = lines.rest();
        request.body = remaining;

        return request;
    }
};

const HttpResponse = struct {
    status: HttpStatus,
    headers: HttpHeaders,
    body: []const u8,

    fn init(status: HttpStatus) HttpResponse {
        return HttpResponse{
            .status = status,
            .headers = HttpHeaders{},
            .body = "",
        };
    }

    fn write(self: HttpResponse, writer: anytype) !void {
        // Status line
        try writer.print("HTTP/1.1 {s}\r\n", .{self.status.toString()});

        // Headers
        var headers = self.headers;
        headers.content_length = self.body.len;
        try headers.write(writer);

        // End of headers
        try writer.print("\r\n");

        // Body
        try writer.writeAll(self.body);
    }
};

// ================================
// ROUTE HANDLING
// ================================

const RouteHandler = *const fn (request: *const HttpRequest, allocator: Allocator) anyerror!HttpResponse;

const Route = struct {
    path: []const u8,
    method: HttpMethod,
    handler: RouteHandler,
};

const Router = struct {
    routes: ArrayList(Route),
    allocator: Allocator,

    fn init(allocator: Allocator) Router {
        return Router{
            .routes = ArrayList(Route).init(allocator),
            .allocator = allocator,
        };
    }

    fn deinit(self: *Router) void {
        self.routes.deinit();
    }

    fn addRoute(self: *Router, path: []const u8, method: HttpMethod, handler: RouteHandler) !void {
        try self.routes.append(Route{
            .path = path,
            .method = method,
            .handler = handler,
        });
    }

    fn handleRequest(self: *Router, request: *const HttpRequest) !HttpResponse {
        // Find matching route
        for (self.routes.items) |route| {
            if (route.method == request.method and std.mem.eql(u8, route.path, request.path)) {
                return route.handler(request, self.allocator);
            }
        }

        // Check if path exists with different method
        for (self.routes.items) |route| {
            if (std.mem.eql(u8, route.path, request.path)) {
                var response = HttpResponse.init(.MethodNotAllowed);
                response.body = "Method not allowed for this endpoint";
                return response;
            }
        }

        // No route found
        return try handleNotFound(request, self.allocator);
    }
};

// ================================
// ROUTE HANDLERS
// ================================

fn handleRoot(request: *const HttpRequest, allocator: Allocator) !HttpResponse {
    _ = request;
    _ = allocator;

    var response = HttpResponse.init(.OK);
    response.headers.content_type = "text/html";
    response.body =
        \\<!DOCTYPE html>
        \\<html>
        \\<head>
        \\    <title>Zig Web Server</title>
        \\</head>
        \\<body>
        \\    <h1>Welcome to Zig Web Server!</h1>
        \\    <p>This is a simple HTTP server built with Zig.</p>
        \\    <ul>
        \\        <li><a href="/api/status">API Status</a></li>
        \\        <li><a href="/api/time">Current Time</a></li>
        \\        <li><a href="/api/echo">Echo Test</a></li>
        \\    </ul>
        \\</body>
        \\</html>
    ;
    return response;
}

fn handleApiStatus(request: *const HttpRequest, allocator: Allocator) !HttpResponse {
    _ = request;

    const status_json = try std.fmt.allocPrint(allocator,
        \\{{
        \\    "status": "running",
        \\    "server": "Zig HTTP Server",
        \\    "version": "1.0.0",
        \\    "timestamp": {d}
        \\}}
    , .{std.time.timestamp()});

    var response = HttpResponse.init(.OK);
    response.headers.content_type = "application/json";
    response.body = status_json;
    return response;
}

fn handleApiTime(request: *const HttpRequest, allocator: Allocator) !HttpResponse {
    _ = request;

    const timestamp = std.time.timestamp();
    const time_json = try std.fmt.allocPrint(allocator,
        \\{{
        \\    "timestamp": {d},
        \\    "iso": "Time formatting not implemented yet"
        \\}}
    , .{timestamp});

    var response = HttpResponse.init(.OK);
    response.headers.content_type = "application/json";
    response.body = time_json;
    return response;
}

fn handleApiEcho(request: *const HttpRequest, allocator: Allocator) !HttpResponse {
    const echo_json = try std.fmt.allocPrint(allocator,
        \\{{
        \\    "method": "{s}",
        \\    "path": "{s}",
        \\    "body": "{s}",
        \\    "headers": {{}}
        \\}}
    , .{ request.method.toString(), request.path, request.body });

    var response = HttpResponse.init(.OK);
    response.headers.content_type = "application/json";
    response.body = echo_json;
    return response;
}

fn handleNotFound(request: *const HttpRequest, allocator: Allocator) !HttpResponse {
    const not_found_html = try std.fmt.allocPrint(allocator,
        \\<!DOCTYPE html>
        \\<html>
        \\<head>
        \\    <title>404 Not Found</title>
        \\</head>
        \\<body>
        \\    <h1>404 - Page Not Found</h1>
        \\    <p>The requested path <strong>{s}</strong> was not found on this server.</p>
        \\    <a href="/">Go back to home</a>
        \\</body>
        \\</html>
    , .{request.path});

    var response = HttpResponse.init(.NotFound);
    response.headers.content_type = "text/html";
    response.body = not_found_html;
    return response;
}

// ================================
// SERVER IMPLEMENTATION
// ================================

const Server = struct {
    address: net.Address,
    router: Router,
    allocator: Allocator,
    running: bool,

    fn init(allocator: Allocator, port: u16) !Server {
        const address = try net.Address.parseIp("127.0.0.1", port);
        var router = Router.init(allocator);

        // Set up routes
        try router.addRoute("/", .GET, handleRoot);
        try router.addRoute("/api/status", .GET, handleApiStatus);
        try router.addRoute("/api/time", .GET, handleApiTime);
        try router.addRoute("/api/echo", .GET, handleApiEcho);
        try router.addRoute("/api/echo", .POST, handleApiEcho);

        return Server{
            .address = address,
            .router = router,
            .allocator = allocator,
            .running = false,
        };
    }

    fn deinit(self: *Server) void {
        self.router.deinit();
    }

    fn start(self: *Server) !void {
        self.running = true;

        const listener = try self.address.listen(.{
            .reuse_address = true,
        });
        defer listener.deinit();

        print("Server started on http://{}\n", .{self.address});
        print("Press Ctrl+C to stop\n");

        while (self.running) {
            const connection = listener.accept() catch |err| {
                print("Error accepting connection: {}\n", .{err});
                continue;
            };

            // Handle connection in a separate thread for concurrency
            const thread = try Thread.spawn(.{}, handleConnection, .{ self, connection });
            thread.detach();
        }
    }

    fn stop(self: *Server) void {
        self.running = false;
    }
};

fn handleConnection(server: *Server, connection: net.Server.Connection) void {
    defer connection.stream.close();

    var arena = std.heap.ArenaAllocator.init(server.allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    // Read request
    var buffer: [4096]u8 = undefined;
    const bytes_read = connection.stream.read(&buffer) catch |err| {
        print("Error reading from connection: {}\n", .{err});
        return;
    };

    if (bytes_read == 0) return;

    const raw_request = buffer[0..bytes_read];
    print("Received request ({d} bytes)\n", .{bytes_read});

    // Parse request
    var request = HttpRequest.parse(allocator, raw_request) catch |err| {
        print("Error parsing request: {}\n", .{err});
        const error_response = HttpResponse.init(.BadRequest);
        sendResponse(connection.stream, error_response) catch {};
        return;
    };
    defer request.deinit();

    print("  {} {s}\n", .{ request.method, request.path });

    // Handle request
    const response = server.router.handleRequest(&request) catch |err| {
        print("Error handling request: {}\n", .{err});
        const error_response = HttpResponse.init(.InternalServerError);
        sendResponse(connection.stream, error_response) catch {};
        return;
    };

    // Send response
    sendResponse(connection.stream, response) catch |err| {
        print("Error sending response: {}\n", .{err});
    };
}

fn sendResponse(stream: net.Stream, response: HttpResponse) !void {
    var buffered_writer = std.io.bufferedWriter(stream.writer());
    try response.write(buffered_writer.writer());
    try buffered_writer.flush();
}

// ================================
// MAIN APPLICATION
// ================================

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    // Parse command line arguments
    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);

    var port: u16 = 8080;

    // Simple argument parsing
    if (args.len > 1) {
        port = std.fmt.parseInt(u16, args[1], 10) catch |err| {
            print("Error parsing port: {}\n", .{err});
            print("Usage: {s} [port]\n", .{args[0]});
            std.process.exit(1);
        };
    }

    // Create and start server
    var server = Server.init(allocator, port) catch |err| {
        print("Error creating server: {}\n", .{err});
        std.process.exit(1);
    };
    defer server.deinit();

    // Handle Ctrl+C gracefully
    const Handler = struct {
        var srv: *Server = undefined;

        fn handleSignal(sig: i32) callconv(.C) void {
            _ = sig;
            print("\nShutting down server...\n");
            srv.stop();
        }
    };

    Handler.srv = &server;
    const sigact = std.os.linux.Sigaction{
        .handler = .{ .handler = Handler.handleSignal },
        .mask = std.os.linux.empty_sigset,
        .flags = 0,
    };
    _ = std.os.linux.sigaction(std.os.linux.SIG.INT, &sigact, null);

    // Start server
    server.start() catch |err| {
        print("Server error: {}\n", .{err});
        std.process.exit(1);
    };
}

// ================================
// TESTING
// ================================

const testing = std.testing;

test "HTTP method parsing" {
    try testing.expectEqual(HttpMethod.GET, HttpMethod.fromString("GET").?);
    try testing.expectEqual(HttpMethod.POST, HttpMethod.fromString("POST").?);
    try testing.expect(HttpMethod.fromString("INVALID") == null);
}

test "HTTP status codes" {
    try testing.expectEqualStrings("200 OK", HttpStatus.OK.toString());
    try testing.expectEqualStrings("404 Not Found", HttpStatus.NotFound.toString());
    try testing.expectEqualStrings("500 Internal Server Error", HttpStatus.InternalServerError.toString());
}

test "HTTP request parsing" {
    const raw_request =
        \\GET /api/status HTTP/1.1
        \\Host: localhost:8080
        \\User-Agent: Test
        \\
        \\
    ;

    var request = try HttpRequest.parse(testing.allocator, raw_request);
    defer request.deinit();

    try testing.expectEqual(HttpMethod.GET, request.method);
    try testing.expectEqualStrings("/api/status", request.path);
    try testing.expectEqualStrings("HTTP/1.1", request.version);
    try testing.expectEqualStrings("localhost:8080", request.headers.get("Host").?);
}

test "router functionality" {
    var router = Router.init(testing.allocator);
    defer router.deinit();

    try router.addRoute("/test", .GET, handleRoot);

    var request = HttpRequest.init(testing.allocator);
    defer request.deinit();
    request.method = .GET;
    request.path = "/test";

    const response = try router.handleRequest(&request);
    try testing.expectEqual(HttpStatus.OK, response.status);
}

// ================================
// EXAMPLES AND DEMOS
// ================================

fn runClientExample(allocator: Allocator) !void {
    print("\n=== Client Example ===\n");

    // Simple HTTP client to test our server
    const address = try net.Address.parseIp("127.0.0.1", 8080);
    const stream = net.tcpConnectToAddress(address) catch |err| {
        print("Could not connect to server: {}\n", .{err});
        print("Make sure the server is running first!\n");
        return;
    };
    defer stream.close();

    // Send HTTP request
    const request = "GET /api/status HTTP/1.1\r\nHost: localhost\r\n\r\n";
    try stream.writeAll(request);

    // Read response
    var buffer: [2048]u8 = undefined;
    const bytes_read = try stream.read(&buffer);
    const response = buffer[0..bytes_read];

    print("Response from server:\n");
    print("{s}\n", .{response});

    _ = allocator;
}

//! Building and Running the Server:
//!
//! 1. Build and run the server:
//!    zig run 02_web_server.zig
//!
//! 2. Run on different port:
//!    zig run 02_web_server.zig -- 3000
//!
//! 3. Test the server:
//!    curl http://localhost:8080/
//!    curl http://localhost:8080/api/status
//!    curl -X POST http://localhost:8080/api/echo -d "Hello"
//!
//! 4. Run tests:
//!    zig test 02_web_server.zig
//!
//! Key Features Demonstrated:
//! - TCP server with std.net
//! - HTTP request/response parsing
//! - Routing system with pattern matching
//! - Concurrent connection handling with threads
//! - JSON API endpoints
//! - Static HTML serving
//! - Error handling and status codes
//! - Memory management in network applications
//! - Graceful shutdown handling
//!
//! Advanced Concepts:
//! - Arena allocators for per-request memory management
//! - Thread-based concurrency for multiple clients
//! - Custom HTTP protocol implementation
//! - Structured error handling across network boundaries
//! - Resource cleanup with defer in network code
//!
//! Production Considerations:
//! - Add request size limits and timeouts
//! - Implement proper HTTP/1.1 keep-alive
//! - Add request logging and metrics
//! - Use thread pools instead of spawning unlimited threads
//! - Add HTTPS/TLS support
//! - Implement request body size limits
//! - Add middleware system for authentication, CORS, etc.
