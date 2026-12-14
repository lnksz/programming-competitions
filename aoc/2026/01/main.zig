const std = @import("std");

const MinMax = enum { m, M };
const CountInt = usize;
const KeyVal = struct { k: u32, v: CountInt };


pub fn counter(
    reader: *std.Io.Reader,
    alloc: std.mem.Allocator,
    ) !std.AutoHashMap(u32, CountInt) {
    var counts: std.AutoHashMap(u32, CountInt) = .init(alloc);

    while (try reader.takeDelimiter('\n')) |line| {
        if (line.len == 0) continue;
        const n = std.fmt.parseInt(u32, line, 10)
            catch |err| {
                switch (err) {
                    error.InvalidCharacter => {
                        std.debug.print("Invalid number: {s}\n", .{line});
                        return err;
                    },
                    error.Overflow => return err,
                }
            };
        const kv = try counts.getOrPut(n);

        if (!kv.found_existing) {
            kv.value_ptr.* = 0;
        }

        kv.value_ptr.* += 1;
    }

    return counts;
}

fn orderKeyVal(
    _: void, a: KeyVal, b: KeyVal) std.math.Order {
    return std.math.order(a.v, b.v);
}

fn extrema(
    alloc: std.mem.Allocator,
    counts: std.AutoHashMap(u32, CountInt),
    etyp: MinMax,
) ![3]KeyVal {
    var pq: std.PriorityDequeue(KeyVal, void, orderKeyVal) = .empty;
    defer pq.deinit(alloc);

    // counts.len is known in advance, so we could pre-alloc
    var it = counts.iterator();
    while (it.next()) |count| {
        try pq.push(alloc, .{
            .k = count.key_ptr.*,
            .v = count.value_ptr.*,
        });
    }
    
    if (etyp == MinMax.M) {
        return .{
            pq.popMax().?,
            pq.popMax().?,
            pq.popMax().?,
        };
    }
    else {
        return .{
            pq.popMin().?,
            pq.popMin().?,
            pq.popMin().?,
        };
    }
}

fn t1(
    reader: *std.Io.Reader,
    alloc: std.mem.Allocator,
    etyp: MinMax,
) !usize {
    var counts = try counter(reader, alloc);
    defer counts.deinit();
    const extremas = try extrema(alloc, counts, etyp);
    std.debug.print("Extrema: {any}\n", .{extremas});
    return (
        extremas[0].k *
        extremas[1].k *
        extremas[2].k
    );
}

test "task 1 input" {
    const io = std.testing.io;

    const file = try std.Io.Dir.cwd().openFile(
        io,
        "input",
        .{},
    );
    defer file.close(io);

    var buffer: [32]u8 = undefined;
    var file_reader = file.reader(io, &buffer);

    try std.testing.expectEqual(
        43206436,
        try t1(&file_reader.interface, std.testing.allocator, MinMax.M)
    );
}


test "task 2 input" {
    const io = std.testing.io;

    const file = try std.Io.Dir.cwd().openFile(
        io,
        "input",
        .{},
    );
    defer file.close(io);

    var buffer: [32]u8 = undefined;
    var file_reader = file.reader(io, &buffer);

    try std.testing.expectEqual(
        69086280,
        try t1(&file_reader.interface, std.testing.allocator, MinMax.m)
    );
}
