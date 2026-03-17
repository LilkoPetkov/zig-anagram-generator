const std = @import("std");
const print = std.debug.print;
const Allocator = std.mem.Allocator;
const generate_anagrams = @import("generate_anagrams");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const args: [][:0]u8 = try parse_args(allocator);
    defer std.process.argsFree(allocator, args);
    const anagram_source: [:0]u8 = args[1];

    if (anagram_source.len <= 6) return error.NameTooShort;

    const buf: []u8 = try allocator.alloc(u8, anagram_source.len);
    defer allocator.free(buf);

    const anagram_source_lower: []u8 = std.ascii.lowerString(buf, anagram_source);

    var arr: std.ArrayList(u8) = try .initCapacity(allocator, anagram_source_lower.len - 1);
    defer arr.deinit(allocator);

    try remove_white_spaces(allocator, anagram_source_lower, &arr);

    var prng: std.Random.DefaultPrng = .init(blk: {
        var seed: u8 = undefined;
        try std.posix.getrandom(std.mem.asBytes(&seed));
        break :blk seed;
    });

    const first_name_length = prng.random().intRangeLessThanBiased(usize, 3, arr.items.len - 3);

    var names: [2]std.ArrayList(u8) = try shuffle(allocator, &arr, first_name_length, &prng);

    const first_name = names[0].items;
    const last_name = names[1].items;

    defer names[0].deinit(allocator);
    defer names[1].deinit(allocator);

    const stdout_buf: []u8 = try allocator.alloc(u8, first_name.len + last_name.len + 1);
    defer allocator.free(stdout_buf);

    var writer = std.fs.File.stdout().writer(stdout_buf);
    var stdout = &writer.interface;

    try stdout.print("{s} {s}", .{ first_name, last_name });
    try stdout.flush();
}

pub fn parse_args(allocator: Allocator) ![][:0]u8 {
    const all_args: [][:0]u8 = try std.process.argsAlloc(allocator);

    switch (all_args.len) {
        1 => {
            std.process.argsFree(allocator, all_args);
            return error.TooFewArguments;
        },
        2 => return all_args,
        else => {
            std.process.argsFree(allocator, all_args);
            return error.TooManyArguments;
        },
    }
}

fn remove_white_spaces(allocator: Allocator, anagram_source_lower: []const u8, arr: *std.ArrayList(u8)) !void {
    var idx: u8 = 0;

    while (idx < anagram_source_lower.len) {
        if (!(anagram_source_lower[idx] == 32)) {
            try arr.append(allocator, anagram_source_lower[idx]);
        }

        idx += 1;
    }
}

fn shuffle(allocator: Allocator, arr: *std.ArrayList(u8), first_name_length: usize, prng: *std.Random.DefaultPrng) ![2]std.ArrayList(u8) {
    const tmp = try allocator.dupe(u8, arr.items);
    defer allocator.free(tmp);

    var tmp_idx: u8 = 0;

    var first_name: std.ArrayList(u8) = try .initCapacity(allocator, first_name_length);
    var last_name: std.ArrayList(u8) = try .initCapacity(allocator, arr.items.len - first_name_length);

    while (tmp_idx < tmp.len) {
        const rnd = prng.random().intRangeLessThanBiased(usize, 0, arr.items.len);
        const element: u8 = arr.orderedRemove(rnd);

        if (first_name.items.len < first_name_length) {
            try first_name.append(allocator, element);
        } else {
            try last_name.append(allocator, element);
        }

        tmp_idx += 1;
    }

    first_name.items[0] = std.ascii.toUpper(first_name.items[0]);
    last_name.items[0] = std.ascii.toUpper(last_name.items[0]);

    return .{ first_name, last_name };
}
