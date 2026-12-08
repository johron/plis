const Context = @import("../Context.zig");

const config = @import("../config.zig");

pub fn run(ctx: Context, value: []const u8) !void {
    _ = value; // autofix

    _ = try config.get(ctx);

    return error.TODO;
}
