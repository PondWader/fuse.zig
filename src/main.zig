const std = @import("std");
const fusez = @import("fusez");

const SIG = std.posix.system.SIG;
var fuse: fusez.Fuse = undefined;

pub fn main() !void {
    std.debug.print("Starting...\n", .{});

    var da = std.heap.DebugAllocator(.{}){};
    const allocator = da.allocator();

    // try fusermount3.fusermount3(allocator, "/mnt/test");

    const action: std.posix.Sigaction = .{ 
        .handler = .{ .handler = stop },
        .mask = std.posix.sigemptyset(),
        .flags = std.posix.SA.RESTART,
    };
    std.posix.sigaction(SIG.INT, &action, null);

    fuse = try fusez.Fuse.mount(allocator, "/tmp/fuse/a", .{
        .allow_other = false,
        .fs_name = "my_test_fs",
        .subtype = "fuse_test",
    }, &.{});
    try fuse.start();
}

fn stop(s: i32) callconv(.c) void {
    _ = s;
    fuse.stop() catch unreachable;

    std.process.exit(0);
}
