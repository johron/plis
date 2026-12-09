const std = @import("std");

const Context = @import("Context.zig");
const commands = @import("commands/commands.zig");
const config_system = @import("config.zig");

pub fn main(init: std.process.Init) !void {
    const base_allocator = init.arena.allocator();

    var ctx = Context{
        .io = init.io,
        .env = init.environ_map,
        .base_allocator = base_allocator,
        .config = undefined,
    };

    ctx.config = try config_system.get(ctx);

    const args = try init.minimal.args.toSlice(init.arena.allocator());
    try commands.parse(ctx, args);
}
