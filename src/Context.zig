const std = @import("std");

io: std.Io,
env: *const std.process.Environ.Map,
base_allocator: std.mem.Allocator,
config: @import("config.zig").Config,
