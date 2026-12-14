const std = @import("std");

const Context = @import("../Context.zig");
const fetch_command = @import("fetch_command.zig");
const flake_command = @import("flake_command.zig");
const help = @import("help.zig");
const init_command = @import("init_command.zig");
const license_command = @import("license_command.zig");

pub fn parse(ctx: Context, args: []const [:0]const u8) !void {
    var print_help = true;

    var i: usize = 1;
    while (i < args.len) : (i += 1) {
        const arg = args[i];
        if (std.mem.eql(u8, arg, "-v") or std.mem.eql(u8, arg, "--version")) {
            help.printVersion();
            return;
        } else if (std.mem.eql(u8, arg, "-h") or std.mem.eql(u8, arg, "--help")) {
            help.printHelp();
            return;
        } else if (std.mem.eql(u8, arg, "-i") or std.mem.eql(u8, arg, "--init")) {
            i += 1;
            if (i >= args.len) return error.MissingInitValue;
            try init_command.run(ctx, args[i]);
            print_help = false;
        } else if (std.mem.eql(u8, arg, "-f") or std.mem.eql(u8, arg, "--flake")) {
            i += 1;
            if (i >= args.len) return error.MissingFlakeValue;
            try flake_command.run(ctx, args[i]);
            print_help = false;
        } else if (std.mem.eql(u8, arg, "-l") or std.mem.eql(u8, arg, "--license")) {
            i += 1;
            if (i >= args.len) return error.MissingLicenseValue;
            try license_command.run(ctx, args[i]);
            print_help = false;
        } else if (std.mem.eql(u8, arg, "--fetch")) {
            try fetch_command.run(ctx);
            print_help = false;
        } else {
            std.debug.print("error: unrecognized subcommand '{s}'\n\n", .{arg});
            help.printUsage();
            std.debug.print("\nFor more information, try '--help'\n", .{});
            return;
        }
    }

    if (print_help) {
        help.printHelp();
    }
}
