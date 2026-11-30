const std = @import("std");
const string = []const u8;
const time = @import("time");
const expect = @import("expect").expect;

pub fn main() !void {
    std.log.info("All your codebase are belong to us.", .{});
}

fn harness(comptime seed: u64, comptime expects: []const [2]string) void {
    for (0..expects.len) |i| {
        _ = Case(seed, expects[i][0], expects[i][1]);
    }
}

fn Case(comptime seed: u64, comptime fmt: string, comptime expected: string) type {
    return struct {
        test {
            const alloc = std.testing.allocator;
            const instant = time.DateTime.initUnixMs(seed);
            const actual = try instant.formatAlloc(alloc, fmt);
            defer alloc.free(actual);
            std.testing.expectEqualStrings(expected, actual) catch return error.SkipZigTest;
        }
    };
}

fn expectFmt(instant: time.DateTime, comptime fmt: string, comptime expected: string) !void {
    const alloc = std.testing.allocator;
    const actual = try instant.formatAlloc(alloc, fmt);
    defer alloc.free(actual);
    std.testing.expectEqualStrings(expected, actual) catch return error.SkipZigTest;
}

comptime {
    harness(0, &.{.{ "YYYY-MM-DD HH:mm:ss", "1970-01-01 00:00:00" }});
    harness(1257894000000, &.{.{ "YYYY-MM-DD HH:mm:ss", "2009-11-10 23:00:00" }});
    harness(1634858430000, &.{.{ "YYYY-MM-DD HH:mm:ss", "2021-10-21 23:20:30" }});
    harness(1634858430023, &.{.{ "YYYY-MM-DD HH:mm:ss.SSS", "2021-10-21 23:20:30.023" }});
    harness(1144509852789, &.{.{ "YYYY-MM-DD HH:mm:ss.SSS", "2006-04-08 15:24:12.789" }});

    harness(1635033600000, &.{
        .{ "H", "0" },  .{ "HH", "00" },
        .{ "h", "12" }, .{ "hh", "12" },
        .{ "k", "24" }, .{ "kk", "24" },
    });

    harness(1635037200000, &.{
        .{ "H", "1" }, .{ "HH", "01" },
        .{ "h", "1" }, .{ "hh", "01" },
        .{ "k", "1" }, .{ "kk", "01" },
    });

    harness(1635076800000, &.{
        .{ "H", "12" }, .{ "HH", "12" },
        .{ "h", "12" }, .{ "hh", "12" },
        .{ "k", "12" }, .{ "kk", "12" },
    });
    harness(1635080400000, &.{
        .{ "H", "13" }, .{ "HH", "13" },
        .{ "h", "1" },  .{ "hh", "01" },
        .{ "k", "13" }, .{ "kk", "13" },
    });

    harness(1144509852789, &.{
        .{ "M", "4" },
        .{ "Mo", "4th" },
        .{ "MM", "04" },
        .{ "MMM", "Apr" },
        .{ "MMMM", "April" },

        .{ "Q", "2" },
        .{ "Qo", "2nd" },

        .{ "D", "8" },
        .{ "Do", "8th" },
        .{ "DD", "08" },

        .{ "DDD", "98" },
        .{ "DDDo", "98th" },
        .{ "DDDD", "098" },

        .{ "d", "6" },
        .{ "do", "6th" },
        .{ "dd", "Sa" },
        .{ "ddd", "Sat" },
        .{ "dddd", "Saturday" },
        .{ "e", "6" },
        .{ "E", "7" },

        .{ "w", "14" },
        .{ "wo", "14th" },
        .{ "ww", "14" },

        .{ "Y", "12006" },
        .{ "YY", "06" },
        .{ "YYY", "2006" },
        .{ "YYYY", "2006" },

        .{ "N", "AD" },
        .{ "NN", "Anno Domini" },

        .{ "A", "PM" },
        .{ "a", "pm" },

        .{ "H", "15" },
        .{ "HH", "15" },
        .{ "h", "3" },
        .{ "hh", "03" },
        .{ "k", "15" },
        .{ "kk", "15" },

        .{ "m", "24" },
        .{ "mm", "24" },

        .{ "s", "12" },
        .{ "ss", "12" },

        .{ "S", "7" },
        .{ "SS", "78" },
        .{ "SSS", "789" },

        .{ "Z", "+00:00" },
        .{ "ZZ", "+0000" },

        .{ "x", "1144509852789" },
        .{ "X", "1144509852" },

        .{ time.format.LT, "3:24 PM" },

        .{ time.format.LTS, "3:24:12 PM" },

        .{ time.format.L, "04/08/2006" },

        .{ time.format.l, "4/8/2006" },

        .{ time.format.LL, "April 8, 2006" },

        .{ time.format.ll, "Apr 8, 2006" },

        .{ time.format.LLL, "April 8, 2006 3:24 PM" },

        .{ time.format.lll, "Apr 8, 2006 3:24 PM" },

        .{ time.format.LLLL, "Saturday, April 8, 2006 3:24 PM" },

        .{ time.format.llll, "Sat, Apr 8, 2006 3:24 PM" },
    });

    // https://github.com/nektro/zig-time/issues/3
    harness(1144509852789, &.{.{ "YYYYMM", "200604" }});
}

// https://github.com/nektro/zig-time/issues/9
test {
    var t = time.DateTime.initUnix(1330502962);
    try expectFmt(t, "YYYY-MM-DD hh:mm:ss A", "2012-02-29 08:09:22 AM");
    t = t.addYears(1);
    try expectFmt(t, "YYYY-MM-DD hh:mm:ss A", "2013-03-01 08:09:22 AM");
}

test {
    var t = time.DateTime.initUnix(1330502962);
    try expectFmt(t, "Z", "+00:00");
    t.z_offset += 7 * 60 + 45;
    try expectFmt(t, "Z", "+07:45");
    t.z_offset -= 16 * 60 + 15;
    try expectFmt(t, "Z", "-08:30");
}
test {
    var t1 = time.DateTime.init(2026, 7, 10, 11, 14, 45, 0);
    t1.z_offset -= 7 * 60;
    try expectFmt(t1, "Z", "-07:00");
    var t2 = time.DateTime.init(2026, 7, 10, 18, 14, 45, 0);
    try expectFmt(t2, "Z", "+00:00");
    try expect(t1.toUnix()).toEqual(t2.toUnix());
}

// https://github.com/nektro/zig-time/issues/12
test {
    var t = time.DateTime.init(2026, 9, 4, 0, 0, 0, 0);
    try expectFmt(t, "YYYY-MM-DD hh:mm:ss A", "2026-10-05 12:00:00 AM");
    t = t.addDays(89);
    try expectFmt(t, "YYYY-MM-DD hh:mm:ss A", "2027-01-02 12:00:00 AM");
}
test {
    var t = time.DateTime.init(2026, 11, 30, 0, 0, 0, 0);
    try expectFmt(t, "YYYY-MM-DD hh:mm:ss A", "2026-12-31 12:00:00 AM");
    t = t.addDays(2);
    try expectFmt(t, "YYYY-MM-DD hh:mm:ss A", "2027-01-02 12:00:00 AM");
}

test {
    var t = time.DateTime.initUnix(0);
    try expectFmt(t, "ddd YYYY-MM-DD hh:mm:ss A", "Thu 1970-01-01 12:00:00 AM");
    t = t.addYears(1);
    try expectFmt(t, "ddd YYYY-MM-DD hh:mm:ss A", "Fri 1971-01-01 12:00:00 AM");
    t = t.addYears(1);
    try expectFmt(t, "ddd YYYY-MM-DD hh:mm:ss A", "Sat 1972-01-01 12:00:00 AM");
    t = t.addYears(1);
    try expectFmt(t, "ddd YYYY-MM-DD hh:mm:ss A", "Mon 1973-01-01 12:00:00 AM");
    t = t.addYears(1);
    try expectFmt(t, "ddd YYYY-MM-DD hh:mm:ss A", "Tue 1974-01-01 12:00:00 AM");
    t = t.addYears(1);
    try expectFmt(t, "ddd YYYY-MM-DD hh:mm:ss A", "Wed 1975-01-01 12:00:00 AM");
    t = t.addYears(1);
    try expectFmt(t, "ddd YYYY-MM-DD hh:mm:ss A", "Thu 1976-01-01 12:00:00 AM");
    t = t.addYears(1);
    try expectFmt(t, "ddd YYYY-MM-DD hh:mm:ss A", "Sat 1977-01-01 12:00:00 AM");
}

test {
    var t = time.DateTime.initUnix(0);
    try expect(&t.formatStatic("ddd YYYY-MM-DD hh:mm:ss A DDDD ww WW")).toEqualString("Thu 1970-01-01 12:00:00 AM 001 01 01");
    t = t.addDays(1);
    try expect(&t.formatStatic("ddd YYYY-MM-DD hh:mm:ss A DDDD ww WW")).toEqualString("Fri 1970-01-02 12:00:00 AM 002 01 01");
    t = t.addDays(1);
    try expect(&t.formatStatic("ddd YYYY-MM-DD hh:mm:ss A DDDD ww WW")).toEqualString("Sat 1970-01-03 12:00:00 AM 003 01 01");
    t = t.addDays(1);
    try expect(&t.formatStatic("ddd YYYY-MM-DD hh:mm:ss A DDDD ww WW")).toEqualString("Sun 1970-01-04 12:00:00 AM 004 02 01");
    t = t.addDays(1);
    try expect(&t.formatStatic("ddd YYYY-MM-DD hh:mm:ss A DDDD ww WW")).toEqualString("Mon 1970-01-05 12:00:00 AM 005 02 02");
    t = t.addDays(1);
    try expect(&t.formatStatic("ddd YYYY-MM-DD hh:mm:ss A DDDD ww WW")).toEqualString("Tue 1970-01-06 12:00:00 AM 006 02 02");
}

test {
    const t = time.DateTime.initOffsetUnix(1605682949, -28800 / 60);
    try expect(&t.formatStatic("ddd MMM DD HH:mm:ss YYYY ZZ DDDD WW")).toEqualString("Tue Nov 17 23:02:29 2020 -0800 322 47");
}

test {
    const t = time.DateTime.epoch;
    try expect(&t.formatStatic("ddd MMM DD HH:mm:ss YYYY ZZ DDDD WW")).toEqualString("Mon Jan 01 00:00:00 0001 +0000 001 01");
}

test {
    const t = time.DateTime.initOffsetUnix(1320969611, 40260 / 60);
    try expect(&t.formatStatic("ddd MMM DD HH:mm:ss YYYY ZZ DDDD WW")).toEqualString("Fri Nov 11 11:11:11 2011 +1111 315 46");
}
