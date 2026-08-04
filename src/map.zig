// aslibrary
// Copyright (C) 2026 asAsadwS
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the Lesser GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// Lesser GNU General Public License for more details.
//
// You should have received a copy of the Lesser GNU General Public License
// along with this program.  If not, see <https://www.gnu.org/licenses/>.

const std = @import("std");
// const array = @import("array.zig");

pub fn SlotMapUnmanaged(T: type) type {
    return struct {
        slot: []Slot,
        first_free: u32,
        used: u32,
        default_value: T,

        const Slot = struct {
            slot: union {
                value: T,
                next_free: u32,
            },
            version: u32,
        };

        const Self = @This();
        const Key = packed struct {
            position: u32,
            version: u32,
        };

        const Iterator = struct {
            map: *const Self,
            index: ?u32,
            free: u32,

            pub fn next(iter: *Iterator) ?T {
                if (iter.index) |index| {
                    for (index..iter.map.slot.len) |i| {
                        if (i != iter.free) {
                            iter.index = @truncate(i + 1);
                            return iter.map.slot[i].slot.value;
                        } else {
                            iter.free += iter.map.slot[i].slot.next_free;
                        }
                    }
                } else {
                    iter.free = iter.map.first_free;
                    for (0..iter.map.slot.len) |i| {
                        if (i != iter.free) {
                            iter.index = @truncate(i + 1);
                            return iter.map.slot[i].slot.value;
                        } else {
                            iter.free += iter.map.slot[i].slot.next_free;
                        }
                    }
                }

                return null;
            }
        };

        pub fn init(allocator: std.mem.Allocator, size: u32, default_value: T) error{OutOfMemory}!Self {
            const slot = try allocator.alloc(Slot, size);

            const empty_slot = Slot{
                .slot = .{
                    .next_free = 1,
                },
                .version = 0,
            };

            @memset(slot, empty_slot);

            return Self{
                .slot = slot,
                .first_free = 0,
                .used = 0,
                .default_value = default_value,
            };
        }

        pub fn deinit(self: *Self, allocator: std.mem.Allocator) void {
            allocator.free(self.slot);
            self.* = Self{
                .first_free = undefined,
                .slot = undefined,
                .used = undefined,
                .default_value = undefined,
            };
        }

        // pub fn alloc(self: *Self) error{OutOfMemory}!u64 {
        pub fn alloc(self: *Self) error{OutOfCapacity}!u64 {
            if (self.first_free < self.slot.len) {
                self.slot[self.first_free].version += 1;

                const next_free = self.slot[self.first_free].slot.next_free;
                defer self.first_free = self.first_free + next_free;
                self.slot[self.first_free].slot = .{ .value = self.default_value };

                return @as(u64, @bitCast(Key{
                    .position = self.first_free,
                    .version = self.slot[self.first_free].version,
                }));
            } else {
                // return error.OutOfMemory;
                return error.OutOfCapacity;
            }
        }

        pub fn free(self: *Self, key_val: u64) error{InvalidKey}!void {
            const key = @as(Key, @bitCast(key_val));
            if (self.slot.len <= key.position or self.slot[key.position].version != key.version) {
                return error.InvalidKey;
            }

            // These codew have a bug. Dont use
            // if (self.first_free >= self.slot.len) {
            //     self.slot[key.position].slot = .{
            //         .next_free = @truncate(self.slot.len),
            //     };
            //     self.slot[key.position].version +%= 1;
            //     self.first_free = key.position;
            // } else if (self.first_free < key.position) {
            //     self.slot[self.first_free].slot = .{
            //         .next_free = key.position - self.first_free,
            //     };
            //     self.slot[key.position].slot = .{
            //         .next_free = self.first_free - key.position,
            //     };
            //     self.slot[key.position].version +%= 1;
            // } else {
            //     self.slot[key.position].slot = .{
            //         .next_free = self.first_free - key.position,
            //     };
            //     self.slot[key.position].version +%= 1;
            //     self.first_free = key.position;
            // }

            var prev_free: u32 = self.first_free;
            while (prev_free < self.slot.len) {
                if (self.slot[prev_free].slot.next_free + prev_free > key.position) {
                    break;
                }
                prev_free += self.slot[prev_free].slot.next_free;
            }

            if (prev_free >= self.slot.len) {
                self.slot[key.position].slot = .{ .next_free = @truncate(self.slot.len - key.position) };
                self.first_free = key.position;
            } else if (prev_free < key.position) {
                self.slot[key.position].slot = .{ .next_free = self.slot[prev_free].slot.next_free - (key.position - prev_free) };
                self.slot[prev_free].slot = .{ .next_free = key.position - prev_free };
            } else if (prev_free > key.position) {
                self.slot[key.position].slot = .{ .next_free = prev_free - key.position };
                self.first_free = key.position;
            }

            self.slot[key.position].version +%= 1;
        }

        pub fn set(self: *Self, key_val: u64, value: T) error{InvalidKey}!void {
            const key = @as(Key, @bitCast(key_val));
            if (self.slot.len <= key.position or self.slot[key.position].version != key.version) {
                return error.InvalidKey;
            }

            self.slot[key.position].slot = .{
                .value = value,
            };
        }

        pub fn get(self: *const Self, key_val: u64) error{InvalidKey}!T {
            const key = @as(Key, @bitCast(key_val));
            if (self.slot.len <= key.position or self.slot[key.position].version != key.version) {
                return error.InvalidKey;
            }

            return self.slot[key.position].slot.value;
        }

        pub fn iterator(self: *const Self) Iterator {
            return Iterator{
                .free = 0,
                .index = null,
                .map = self,
            };
        }
    };
}

pub fn SlotMapManaged(T: type) type {
    return struct {
        map: Map,
        allocator: std.mem.Allocator,

        const Self = @This();
        const Map = SlotMapUnmanaged(T);

        const Iterator = struct {
            iterator: Map.Iterator,

            pub fn next(iter: *Iterator) ?T {
                return iter.iterator.next();
            }
        };

        pub fn init(allocator: std.mem.Allocator, size: u32, default_value: T) error{OutOfMemory}!Self {
            return Self{
                .allocator = allocator,
                .map = try Map.init(allocator, size, default_value),
            };
        }

        pub fn deinit(self: *Self) void {
            self.map.deinit(self.allocator);
        }

        // pub fn alloc(self: *Self) error{OutOfMemory}!u64 {
        pub fn alloc(self: *Self) error{OutOfCapacity}!u64 {
            return self.map.alloc();
        }

        pub fn free(self: *Self, key: u64) error{InvalidKey}!void {
            return self.map.free(key);
        }

        pub fn set(self: *Self, key: u64, value: T) error{InvalidKey}!void {
            return self.map.set(key, value);
        }

        pub fn get(self: *const Self, key: u64) error{InvalidKey}!T {
            return self.map.get(key);
        }

        pub fn iterator(self: *const Self) Iterator {
            return Iterator{
                .iterator = self.map.iterator(),
            };
        }
    };
}

test "SlotMapManaged(u32)" {
    const Map = SlotMapManaged(u32);
    var map = try Map.init(std.testing.allocator, 1024, 0);
    defer map.deinit();
    const a = try map.alloc();
    try map.set(a, 1024);
    try std.testing.expectEqual(1024, try map.get(a));

    const b = try map.alloc();
    try map.set(b, 1025);
    try std.testing.expectEqual(1025, try map.get(b));

    try map.free(a);
    const c = try map.alloc();

    _ = c;

    if (100 != map.get(a) catch 100) {
        unreachable;
    }

    var iter = map.iterator();

    try std.testing.expectEqual(0, iter.next());
    try std.testing.expectEqual(1025, iter.next());
    try std.testing.expectEqual(null, iter.next());
}

// pub fn DenseSlotMapUnmanaged(T: type) type {
//     return struct {
//         bitmap: array.BitmapUnmanaged,
//         value: []T,
//         version:
//     };
// }

// TODO: Change to u64 for better performence
pub const BitmapUnmanaged = struct {
    array: []u8,

    pub fn init(allocator: std.mem.Allocator, size: usize) error{OutOfMemory}!BitmapUnmanaged {
        const array = try allocator.alignedAlloc(u8, std.mem.Alignment.of(usize), size);
        @memset(array, 0);
        return BitmapUnmanaged{
            .array = array,
        };
    }

    pub fn deinit(self: *BitmapUnmanaged, allocator: std.mem.Allocator) void {
        allocator.free(self.array);
        self.* = BitmapUnmanaged{
            .array = undefined,
        };
    }

    pub fn set(self: *BitmapUnmanaged, index: usize, bit: bool) error{OutOfRange}!void {
        const pos = index / 8;
        if (pos >= self.array.len) {
            return error.OutOfRange;
        }
        const offset = index % 8;

        const mask: u8 = @as(u8, 0b1) << offset;

        if (bit ^ (self.array[pos] & mask)) {
            self.array[pos] ^= mask;
        }
    }

    pub fn get(self: *const BitmapUnmanaged, index: usize) bool {
        const pos = index / 8;
        if (pos >= self.array.len) {
            return error.OutOfRange;
        }
        const offset = index % 8;

        const mask: u8 = @as(u8, 0b1) << offset;

        return self.array[pos] & mask != 0;
    }

    pub fn fill(self: *BitmapUnmanaged, from: usize, to: usize, bit: bool) error{OutOfRange}!void {
        if (from >= self.array.len * 8 or to >= self.array.len * 8 or from > to) {
            return error.OutOfRange;
        }

        const from_byte = from / 8;
        const to_byte = to / 8;

        if (from_byte == to_byte) {
            for (from..to + 1) |i| {
                try self.set(i, bit);
            }
        } else {
            const fill_mask: u8 = if (bit) 0b11111111 else 0b00000000;

            for (from % 8..8) |i| {
                try self.set(from_byte * 8 + i, bit);
            }

            for (0..to % 8 + 1) |i| {
                try self.set(to_byte * 8 + i, bit);
            }

            for (self.array[from_byte .. to_byte + 1]) |*byte| {
                byte.* = fill_mask;
            }
        }
    }

    pub fn findFirst(self: *const BitmapUnmanaged, bit: bool) ?usize {
        for (self.array, 0..) |byte, offset| {
            for (0..8) |i| {
                const mask: u8 = 0b1 << i;
                if (byte & mask and bit) {
                    return offset * 8 + i;
                }
            }
        }
        return null;
    }

    pub fn findFirstFrom(self: *const BitmapUnmanaged, bit: bool, from: usize) ?usize {
        const from_byte_position = from / 8;
        const from_byte_bit = from % 8;

        for (from_byte_bit..8) |i| {
            const mask: u8 = 0b1 << i;
            if (self.array[from_byte_position] & mask and bit) {
                return from_byte_position * 8 + i;
            }
        }

        if (from_byte_position + 1 >= self.array.len) {
            return null;
        }
        for (self.array[from_byte_position + 1 ..], from_byte_position..) |byte, offset| {
            for (0..8) |i| {
                const mask: u8 = 0b1 << i;
                if (byte & mask and bit) {
                    return offset * 8 + i;
                }
            }
        }
    }

    pub fn clear(self: *BitmapUnmanaged, bit: bool) void {
        const fill_byte: u8 = if (bit) 0b11111111 else 0b00000000;
        @memset(self.array, fill_byte);
    }
};

// This could be improved. Please use std.hash_map now.
pub const KeyPairHashMapUnmanaged = struct {
    const Entry = struct {
        key: u64,
        data: u64,
    };

    pair: []Entry,
    used: BitmapUnmanaged,

    pub fn init(allocator: std.mem.Allocator, init_size: u64) KeyPairHashMapUnmanaged {
        const pair = try allocator.alloc(Entry, init_size);
        errdefer allocator.free(pair);

        const bitmap = try BitmapUnmanaged.init(allocator, init_size);
        errdefer bitmap.deinit(allocator);

        bitmap.clear(false);

        return KeyPairHashMapUnmanaged{
            .pair = pair,
            .used = bitmap,
        };
    }

    // pub fn put(self: *KeyPairHashMapUnmanaged, key: u64, value: u64) error{OutOfMemory}!void {
    pub fn put(self: *KeyPairHashMapUnmanaged, key: u64, value: u64) error{OutOfCapacity}!void {
        const hashed_key = hash(key);
        const position = hashed_key % self.pair.len;

        const is_exist = self.findFrom(key, position, true);
        if (is_exist) |exist| {
            self.pair[exist].data = value;
        }

        const usable_position = self.used.findFirstFrom(false, position);
        if (usable_position) |usable| {
            self.used.set(usable, true) catch unreachable;
            self.pair[usable_position] = Entry{
                .key = key,
                .data = value,
            };
        }

        // return error.OutOfMemory;
        return error.OutOfCapacity;
    }

    pub fn get(self: *const KeyPairHashMapUnmanaged, key: u64) ?u64 {
        const hashed_key = hash(key);
        const position = hashed_key % self.pair.len;

        const correct_position = self.findFrom(key, position, true);
        if (correct_position) |correct| {
            return self.pair[correct].data;
        }

        return null;
    }

    fn hash(key: u64) u64 {
        const key_bytes: [8]u8 = @bitCast(key);

        return std.hash.Wyhash.hash(0, key_bytes);
    }

    fn findFrom(self: *const KeyPairHashMapUnmanaged, key: u64, from: u64, exist: bool) ?u64 {
        for (from..self.pair.len) |i| {
            if (self.pair[i].key == key and self.used.get(i) == exist) {
                return i;
            }
        }
        for (0..from) |i| {
            if (self.pair[i].key == key and self.used.get(i) == exist) {
                return i;
            }
        }

        return null;
    }
};

// This could be improved. Please use std.hash_map.String now.
pub fn StringHashMapUnmanaged(T: type) type {
    return struct {
        const Self = @This();

        hashed: []u64,
        string: []?[]const u8,
        data: []T,

        pub fn init(allocator: std.mem.Allocator, init_size: usize) error{OutOfMemory}!Self {
            const hashed = try allocator.alloc(u64, init_size);
            errdefer allocator.free(hashed);

            const string = try allocator.alloc(?[]const u8, init_size);
            errdefer allocator.free(string);

            const data = try allocator.alloc(T, init_size);
            errdefer allocator.free(data);

            @memset(string, null);
            @memset(hashed, 0);

            return Self{
                .hashed = hashed,
                .string = string,
                .data = data,
            };
        }

        pub fn deinit(self: *Self, allocator: std.mem.Allocator) void {
            allocator.free(self.hashed);
            allocator.free(self.string);
            allocator.free(self.data);

            self.* = Self{
                .string = undefined,
                .hashed = undefined,
                .data = undefined,
            };
        }

        // pub fn put(self: *Self, string: []const u8, data: T) error{OutOfMemory}!u64 {
        pub fn put(self: *Self, string: []const u8, data: T) error{OutOfCapacity}!u64 {
            const key = hash(string);
            const position = key % self.string.len;

            const is_exist = self.findFrom(key, position);
            if (is_exist) |exist| {
                return exist;
            }

            const usable_position = self.findNullFrom(position);
            if (usable_position) |usable| {
                self.hashed[usable] = key;
                self.string[usable] = string;
                self.data[usable] = data;

                return usable;
            }

            // return error.OutOfMemory;
            return error.OutOfCapacity;
        }

        pub fn get(self: *const Self, string: []const u8) ?T {
            const key = hash(string);
            const position = key % self.string.len;

            const is_exist = self.findFrom(key, position);
            if (is_exist) |exist| {
                return self.data[exist];
            }
            return null;
        }

        fn hash(string: []const u8) u64 {
            return std.hash.Wyhash.hash(0, string);
        }

        fn findNullFrom(self: *const Self, from: u64) ?u64 {
            for (from..self.string.len) |i| {
                if (self.string[i] == null) {
                    return i;
                }
            }
            for (0..from) |i| {
                if (self.string[i] == null) {
                    return i;
                }
            }

            return null;
        }

        fn findFrom(self: *const Self, hashed: u64, from: u64) ?u64 {
            for (from..self.string.len) |i| {
                if (self.hashed[i] == hashed) {
                    return i;
                }
            }
            for (0..from) |i| {
                if (self.hashed[i] == hashed) {
                    return i;
                }
            }

            return null;
        }
    };
}
