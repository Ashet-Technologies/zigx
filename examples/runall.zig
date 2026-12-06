pub fn main(init: std.process.Init) !u8 {
    const cmdline = try init.minimal.args.toSlice(init.arena.allocator());
    var count: usize = 0;
    for (cmdline[1..]) |exe| {
        const name = std.Io.Dir.path.stem(exe);

        const args1 = .{exe};
        const args2 = .{ exe, "fixed" };
        const args: []const []const u8 = if (std.mem.eql(u8, name, "queryfont")) &args2 else &args1;
        std.log.info("[RUN] {s}", .{exe});
        var child = try std.process.spawn(init.io, .{ .argv = args });
        defer child.kill(init.io);
        const term = try child.wait(init.io);
        if (!term.success()) {
            std.log.err("{s} failed: {f}", .{ name, term });
            return 0xff;
        }
        count += 1;
    }

    std.log.info("Successfully ran all {} examples!", .{count});
    return 0;
}

const std = @import("std");
