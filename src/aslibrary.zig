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

//! All aslibrary data structures without annotation are constant capacity.
//!

const std = @import("std");
pub const log = @import("log.zig");
pub const array = @import("array.zig");
pub const stack = @import("stack.zig");
pub const pool = @import("pool.zig");
pub const map = @import("map.zig");
pub const uli = @import("uli.zig");
pub const trit = @import("trit.zig");

const Self = @This();

test {
    _ = log;
    _ = array;
    _ = pool;
    _ = map;
    _ = uli;
    _ = stack;
    _ = trit;
}
