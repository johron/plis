const std = @import("std");

const commands = @import("commands/commands.zig");
const config_system = @import("config.zig");
const Context = @import("Context.zig");

pub fn main(init: std.process.Init) !void {
    const base_allocator = init.gpa;

    var ctx = Context{
        .io = init.io,
        .env = init.environ_map,
        .base_allocator = base_allocator,
        .config = undefined,
    };

    ctx.config = try config_system.get(ctx);
    defer base_allocator.free(ctx.config.repo);

    const args = try init.minimal.args.toSlice(init.arena.allocator());
    try commands.parse(ctx, args);
}
