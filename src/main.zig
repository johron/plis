const std = @import("std");

const Context = @import("Context.zig");
const commands = @import("commands/commands.zig");

pub fn main(init: std.process.Init) !void {
    const base_allocator = init.arena.allocator();

    const ctx = Context{
        .io = init.io,
        .base_allocator = base_allocator,
    };

    const args = try init.minimal.args.toSlice(init.arena.allocator());
    try commands.parse(ctx, args);
}
