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
const aslib = @import("aslibrary.zig");

pub const StringPoolUnmanaged = struct {
    const Hashmap = aslib.map.StringHashMapUnmanaged(u64);
    const Array = aslib.map.SlotMapUnmanaged(?[]const u8);

    hashmap: Hashmap,
    array: Array,

    pub fn init(allocator: std.mem.Allocator, size: u32) error{OutOfMemory}!StringPoolUnmanaged {
        var hashmap = try Hashmap.init(allocator, size);
        errdefer hashmap.deinit(allocator);
        const array = try Array.init(allocator, size, null);
        errdefer array.deinit(allocator);

        return StringPoolUnmanaged{
            .hashmap = hashmap,
            .array = array,
        };
    }

    pub fn deinit(self: *StringPoolUnmanaged, allocator: std.mem.Allocator) void {
        var iter = self.array.iterator();
        while (iter.next()) |string| {
            if (string) |s| {
                allocator.free(s);
            }
        }

        self.hashmap.deinit(allocator);
        self.array.deinit(allocator);

        self.* = .{
            .array = undefined,
            .hashmap = undefined,
        };
    }

    pub fn put(self: *StringPoolUnmanaged, allocator: std.mem.Allocator, string: []const u8) error{ OutOfMemory, OutOfCapacity }!u64 {
        const index = self.find(string);

        if (index) |i| {
            return i;
        } else {
            const cloned = try allocator.dupe(u8, string);
            errdefer allocator.free(cloned);

            const alloc = try self.array.alloc();
            errdefer self.array.free(alloc) catch unreachable;

            self.array.set(alloc, cloned) catch unreachable;
            _ = try self.hashmap.put(cloned, alloc);
            return alloc;
        }
    }

    pub fn putToOwn(self: *StringPoolUnmanaged, allocator: std.mem.Allocator, string: []const u8) error{OutOfCapacity}!u64 {
        const index = self.find(string);

        if (index) |i| {
            allocator.free(string);
            return i;
        } else {
            const alloc = try self.array.alloc();
            errdefer self.array.free(alloc) catch unreachable;

            self.array.set(alloc, string) catch unreachable;
            _ = try self.hashmap.put(string, alloc);
            return alloc;
        }
    }

    pub fn get(self: *StringPoolUnmanaged, index: u64) error{OutOfRange}![]const u8 {
        return try self.array.get(index);
    }

    pub fn find(self: *StringPoolUnmanaged, string: []const u8) ?u64 {
        return self.hashmap.get(string);
    }
};

pub const StringPoolManaged = struct {
    pool: StringPoolUnmanaged,
    allocator: std.mem.Allocator,
    pub fn init(allocator: std.mem.Allocator, size: u32) error{OutOfMemory}!StringPoolManaged {
        return StringPoolManaged{
            .pool = try StringPoolUnmanaged.init(allocator, size),
            .allocator = allocator,
        };
    }

    pub fn deinit(self: *StringPoolManaged) void {
        self.pool.deinit(self.allocator);
        self.* = .{
            .allocator = undefined,
            .pool = undefined,
        };
    }

    pub fn put(self: *StringPoolManaged, string: []const u8) error{ OutOfMemory, OutOfCapacity }!u64 {
        return try self.pool.put(self.allocator, string);
    }

    pub fn putToOwn(self: *StringPoolManaged, string: []const u8) error{OutOfCapacity}!u64 {
        return try self.pool.putToOwn(self.allocator, string);
    }

    pub fn get(self: *StringPoolManaged, index: u64) error{OutOfRange}![]const u8 {
        return try self.pool.get(index);
    }

    pub fn find(self: *StringPoolManaged, string: []const u8) ?u64 {
        return self.pool.find(string);
    }

    pub fn toUnmanaged(self: *StringPoolManaged) *StringPoolUnmanaged {
        return &self.pool;
    }
};

test "StringPoolManaged" {
    const allocator = std.testing.allocator;

    var sp = try StringPoolManaged.init(allocator, 8192);
    defer sp.deinit();

    const a = try sp.put("AAAAAA");
    const b = try sp.put("AAAAAA");

    try std.testing.expectEqual(a, b);
}
