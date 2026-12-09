const Context = @import("Context.zig");
const config = @import("config.zig");

pub fn ensureRepo(ctx: Context) !void {
    try config.ensure_directory();

    _ = ctx; // autofix
    return error.TODO;
}

pub fn getFlake(ctx: Context, lang: []const u8, specimen: []const u8) ![]const u8 {
    _ = lang; // autofix
    _ = specimen; // autofix
    _ = ctx; // autofix
}

pub fn getGitignore(ctx: Context, lang: []const u8, specimen: []const u8) ![]const u8 {
    _ = lang; // autofix
    _ = specimen; // autofix
    _ = ctx; // autofix
}

pub fn cpTemplateFiles(ctx: Context, path: []const u8, lang: []const u8, specimen: []const u8) !void {
    _ = ctx; // autofix
    _ = path; // autofix
    _ = lang; // autofix
    _ = specimen; // autofix
}

pub fn getLicense(ctx: Context) ![]const u8 {
    _ = ctx; // autofix
}
