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

pub const ULIError = error{
    InvalidProtocol,
    OutOfMemory,
    OutOfCapacity,
};

/// Note: ULI is not URI, which have more restrict format requirement.
/// For ULI, we only need to handle this format:
/// ULI don't handle the escape characters now. It is a feature in plan.
/// scheme://path
/// scheme allows from 0 to 9, a to z, A to Z, -, length greater than 0
/// scheme will be convert to lowercase in parse()
/// path allow any character
pub const ULI = struct {
    protocol: usize,
    path: []u8,

    pub fn parse(allocator: std.mem.Allocator, pool: *aslib.pool.StringPoolUnmanaged, uli: []const u8) ULIError!ULI {
        const position = std.mem.indexOfScalar(u8, uli, ':') orelse return error.InvalidProtocol;
        if (position == 0 or position + 2 >= uli.len or uli[position + 1] != '/' or uli[position + 2] != '/') {
            return error.InvalidProtocol;
        }

        const protocol_string = try allocator.dupe(u8, uli[0..position]);
        for (protocol_string) |*char| {
            switch (char.*) {
                '0'...'9', 'a'...'z', 'A'...'Z', '-' => {},
                else => return error.InvalidProtocol,
            }

            char.* = std.ascii.toLower(char.*);
        }

        const protocol = try pool.putToOwn(allocator, protocol_string);
        // pool.putToOwn owns the ownership.
        const path = try allocator.dupe(u8, uli[position + 3 ..]);
        errdefer allocator.free(path);

        return ULI{
            .protocol = protocol,
            .path = path,
        };
    }
};

fn testULI(allocator: std.mem.Allocator, pool: *aslib.pool.StringPoolUnmanaged, uli: []const u8, protocol: []const u8, path: []const u8) !void {
    const result = try ULI.parse(allocator, pool, uli);
    defer allocator.free(result.path);
    try std.testing.expectEqual(pool.find(protocol) orelse unreachable, result.protocol);
    try std.testing.expectEqualStrings(path, result.path);
}

test "ULI.parse()" {
    const allocator = std.testing.allocator;
    var pool = try aslib.pool.StringPoolUnmanaged.init(allocator, 8192);
    defer pool.deinit(allocator);

    try testULI(allocator, &pool, "https://", "https", "");

    testULI(allocator, &pool, "://", "", "") catch |e| switch (e) {
        error.InvalidProtocol => {},
        else => |err| {
            return err;
        },
    };

    testULI(allocator, &pool, "://a", "", "a") catch |e| switch (e) {
        error.InvalidProtocol => {},
        else => |err| {
            return err;
        },
    };

    try testULI(allocator, &pool, "https://a", "https", "a");
    try testULI(allocator, &pool, "https://aaaaaaaaaaaa:a", "https", "aaaaaaaaaaaa:a");
    try testULI(allocator, &pool, "htTps://aaaaaaaaaaaa:a", "https", "aaaaaaaaaaaa:a");
    try testULI(allocator, &pool, "htTps://aAaaaaaaaaaa:a", "https", "aAaaaaaaaaaa:a");
}
