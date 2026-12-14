const std = @import("std");

const Context = @import("../Context.zig");
const repo = @import("../repo.zig");

pub fn run(ctx: Context, path: []const u8) !void {
    var arena = std.heap.ArenaAllocator.init(ctx.base_allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    var list: std.ArrayList(u8) = .empty;
    defer list.deinit(alloc);

    try list.appendSlice(alloc, "license/");
    try list.appendSlice(alloc, path);

    try repo.cpRepoFile(ctx, list.items, "LICENSE");
}
