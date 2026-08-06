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

//! This is a single gate trit implement. Use compare to build the whole Trit world.
const std = @import("std");

pub const TriAddress = Trword;
pub const TriAddressEqual = i15;

pub const Trit = enum(u2) {
    neg = 0b00,
    zero = 0b01,
    pos = 0b10,

    pub fn compare(a: Trit, b: Trit) Trit {
        const truth_table = [3][3]Trit{
            [_]Trit{ .zero, .neg, .neg },
            [_]Trit{ .pos, .zero, .neg },
            [_]Trit{ .pos, .pos, .zero },
        };

        const a_int: u2 = @intFromEnum(a);
        const b_int: u2 = @intFromEnum(b);

        return truth_table[a_int][b_int];
    }

    pub fn toBinary(trit: Trit) i2 {
        switch (trit) {
            .neg => return -1,
            .zero => return 0,
            .pos => return 1,
        }
    }

    pub fn fromBinary(binary: i2) Trit {
        switch (binary) {
            1 => return .pos,
            0 => return .zero,
            -1 => return .neg,
            _ => unreachable,
        }
    }

    pub fn reverse(value: Trit) Trit {
        return Trit.compare(.zero, value);
    }

    pub fn equal(a: Trit, b: Trit) Trit {
        const t1 = a.reverse();
        const t2 = b.reverse();
        const t3 = t1.compare(t2);
        const t4 = t3.compare(t2);
        const t5 = b.compare(a);
        const t6 = t5.compare(a);
        const t7 = t4.compare(t6);
        return t7;
    }

    pub fn combine(a: Trit, b: Trit) Trit {
        const t1 = b.reverse();
        const t2 = a.compare(t1);
        return t2;
    }

    const AddResult = struct {
        sum: Trit,
        carry: Trit,
    };

    const MultiplyResult = struct {
        result: Trit,
        carry: Trit,
    };

    pub fn halfAdd(a: Trit, b: Trit) AddResult {
        const carry = a.equal(b);
        const t1 = b.reverse();
        const t2 = a.compare(t1);
        const t3 = t2.compare(carry);
        const t4 = carry.compare(t3);
        const t5 = t4.reverse();

        return AddResult{
            .sum = t5,
            .carry = carry,
        };
    }

    pub fn fullAdd(a: Trit, b: Trit, s: Trit) AddResult {
        const t1 = a.halfAdd(b);
        const t2 = t1.sum;
        const t3 = t1.carry;
        const t4 = t2.halfAdd(s);
        const t5 = t4.sum;
        const t6 = t3.equal(s);
        return AddResult{
            .sum = t5,
            .carry = t6,
        };
    }

    // Just for prove, there are some better ways.
    pub fn halfMultiply(a: Trit, b: Trit) MultiplyResult {
        const internal = struct {
            pub fn internal(ai: Trit, bi: Trit) Trit {
                const t1 = ai.equal(bi);
                const t2 = ai.combine(bi);
                const t3 = t2.reverse();

                const t4 = t1.combine(t3);
                const t5 = t1.combine(t4);

                const t6 = t5.halfAdd(.pos);
                const t7 = t6.sum.compare(.pos);
                const t8 = t1.combine(t7);
                const t9 = t1.combine(t8);
                const t10 = t9.compare(t8);
                return t10;
            }
        }.internal;

        const t1 = internal(a, b);
        const t2 = internal(a.reverse(), b);
        const t3 = internal(a, b.reverse());
        const t4 = internal(a.reverse(), b.reverse());
        const t5 = t1.combine(t4);
        const t6 = t2.combine(t3);
        const t7 = t6.reverse();
        const t8 = t5.combine(t7);
        return MultiplyResult{
            .result = t8,
            .carry = .zero,
        };
    }
};

pub const Tryte = enum(u6) {
    NNN = 0b000000,
    NNZ = 0b000001,
    NNP = 0b000010,
    NZN = 0b000100,
    NZZ = 0b000101,
    NZP = 0b000110,
    NPN = 0b001000,
    NPZ = 0b001001,
    NPP = 0b001010,
    ZNN = 0b010000,
    ZNZ = 0b010001,
    ZNP = 0b010010,
    ZZN = 0b010100,
    ZZZ = 0b010101,
    ZZP = 0b010110,
    ZPN = 0b011000,
    ZPZ = 0b011001,
    ZPP = 0b011010,
    PNN = 0b100000,
    PNZ = 0b100001,
    PNP = 0b100010,
    PZN = 0b100100,
    PZZ = 0b100101,
    PZP = 0b100110,
    PPN = 0b101000,
    PPZ = 0b101001,
    PPP = 0b101010,

    const packed_trit = packed struct {
        a: Trit,
        b: Trit,
        c: Trit,
    };

    const packed_tryte = packed struct {
        tryte: Tryte,
    };

    pub fn fromTrit(a: Trit, b: Trit, c: Trit) Tryte {
        const trit = packed_trit{
            .a = a,
            .b = b,
            .c = c,
        };

        const tryte: packed_tryte = @bitCast(trit);

        return tryte.tryte;
    }

    pub fn toTrit(tryte: Tryte) struct { Trit, Trit, Trit } {
        const _tryte = packed_tryte{
            .tryte = tryte,
        };

        const trit: packed_trit = @bitCast(_tryte);

        return .{ trit.a, trit.b, trit.c };
    }

    pub fn compare(a: Tryte, b: Tryte) Tryte {
        const a_trit = a.toTrit();
        const b_trit = b.toTrit();

        return fromTrit(Trit.compare(a_trit[0], b_trit[0]), Trit.compare(a_trit[1], b_trit[1]), Trit.compare(a_trit[2], b_trit[2]));
    }

    pub fn toBinary(tryte: Tryte) i5 {
        const trit = tryte.toTrit();
        const result: i5 = @as(i5, trit[0].toBinary()) + @as(i5, trit[1].toBinary()) * 3 + @as(i5, trit[2].toBinary()) * 9;
        return result;
    }

    pub fn fromBinary(binary: i5) Tryte {
        const index: isize = @as(isize, @intCast(binary)) + 13;
        switch (index) {
            0 => return .NNN,
            1 => return .NNZ,
            2 => return .NNP,
            3 => return .NZN,
            4 => return .NZZ,
            5 => return .NZP,
            6 => return .NPN,
            7 => return .NPZ,
            8 => return .NPP,
            9 => return .ZNN,
            10 => return .ZNZ,
            11 => return .ZNP,
            12 => return .ZZN,
            13 => return .ZZZ,
            14 => return .ZZP,
            15 => return .ZPN,
            16 => return .ZPZ,
            17 => return .ZPP,
            18 => return .PNN,
            19 => return .PNZ,
            20 => return .PNP,
            21 => return .PZN,
            22 => return .PZZ,
            23 => return .PZP,
            24 => return .PPN,
            25 => return .PPZ,
            26 => return .PPP,
            else => unreachable,
        }
    }
};

pub const Trword = enum(u18) {
    _,

    const packed_tryte = packed struct {
        a: Tryte,
        b: Tryte,
        c: Tryte,
    };

    const packed_trword = packed struct {
        trword: Trword,
    };

    pub fn fromTryte(a: Tryte, b: Tryte, c: Tryte) Trword {
        const tryte = packed_tryte{
            .a = a,
            .b = b,
            .c = c,
        };

        const trword: packed_trword = @bitCast(tryte);

        return trword.trword;
    }

    pub fn toTryte(trword: Trword) struct { Tryte, Tryte, Tryte } {
        const _trword = packed_trword{
            .trword = trword,
        };

        const tryte: packed_tryte = @bitCast(_trword);

        return .{ tryte.a, tryte.b, tryte.c };
    }

    pub fn compare(a: Trword, b: Trword) Trword {
        const a_tryte = a.toTryte();
        const b_tryte = b.toTryte();

        return fromTryte(Tryte.compare(a_tryte[0], b_tryte[0]), Tryte.compare(a_tryte[1], b_tryte[1]), Tryte.compare(a_tryte[2], b_tryte[2]));
    }

    pub fn fromBinary(value: i15) Trword {
        const a = Tryte.fromBinary(@intCast(@mod(value, 27)));
        const b = Tryte.fromBinary(@intCast(@mod(@divTrunc(value, 27), 27)));
        const c = Tryte.fromBinary(@intCast(@mod(@divTrunc(value, 729), 27)));
        return fromTryte(a, b, c);
    }

    pub fn toBinary(trword: Trword) i15 {
        const _trword = packed_trword{
            .trword = trword,
        };

        const tryte: packed_tryte = @bitCast(_trword);
        const result: i15 = @as(i15, tryte.a.toBinary()) + @as(i15, tryte.b.toBinary()) * 27 + @as(i15, tryte.c.toBinary()) * 729;
        return result;
    }
};

pub const TritMemoryUnmanaged = struct {
    const TritByte = packed struct {
        a: Trit,
        b: Trit,
        c: Trit,
        d: Trit,
    };

    trit: []TritByte,

    pub fn init(allocator: std.mem.Allocator, init_size: u64) error{OutOfMemory}!TritMemoryUnmanaged {
        const allocated_count = (init_size + 3) / 4;

        const trit = try allocator.alloc(TritByte, allocated_count);
        errdefer allocator.free(trit);

        const zero_byte = TritByte{
            .a = .zero,
            .b = .zero,
            .c = .zero,
            .d = .zero,
        };

        @memset(trit, zero_byte);

        return TritMemoryUnmanaged{
            .trit = trit,
        };
    }

    pub fn deinit(self: *TritMemoryUnmanaged, allocator: std.mem.Allocator) void {
        allocator.free(self.trit);
        self.* = TritMemoryUnmanaged{
            .trit = undefined,
        };
    }

    pub fn setTritFromBinary(self: *TritMemoryUnmanaged, address: TriAddressEqual, data: Trit) error{OutOfRange}!void {
        var trit_position: usize = undefined;
        const length = self.trit.len * 4;
        if (@abs(address) > length / 2) {
            return error.OutOfRange;
        }
        if (address == 0) {
            // Ignore address 0. Address 0 always .zero
            return;
        }
        if (address < 0) {
            trit_position = length - @abs(address);
        } else {
            trit_position = @intCast(address);
        }
        const byte_position = trit_position / 4;
        const trit_offset = trit_position % 4;
        switch (trit_offset) {
            0 => self.trit[byte_position].a = data,
            1 => self.trit[byte_position].b = data,
            2 => self.trit[byte_position].c = data,
            3 => self.trit[byte_position].d = data,
            else => unreachable,
        }
    }

    pub fn setTrit(self: *TritMemoryUnmanaged, address: TriAddress, data: Trit) error{OutOfRange}!void {
        return self.setTritFromBinary(address.toBinary(), data);
    }

    pub fn setTryteFromBinary(self: *TritMemoryUnmanaged, address: TriAddressEqual, data: Tryte) error{OutOfRange}!void {
        const trit = data.toTrit();
        try self.setTritFromBinary(address - 1, trit[0]);
        try self.setTritFromBinary(address, trit[1]);
        try self.setTritFromBinary(address + 1, trit[2]);
    }

    pub fn setTryte(self: *TritMemoryUnmanaged, address: TriAddress, data: Tryte) error{OutOfRange}!void {
        return self.setTryteFromBinary(address.toBinary(), data);
    }

    pub fn setTrwordFromBinary(self: *TritMemoryUnmanaged, address: TriAddressEqual, data: Trword) error{OutOfRange}!void {
        const tryte = data.toTryte();
        try self.setTryteFromBinary(address - 3, tryte[0]);
        try self.setTryteFromBinary(address, tryte[1]);
        try self.setTryteFromBinary(address + 3, tryte[2]);
    }

    pub fn setTrword(self: *TritMemoryUnmanaged, address: TriAddress, data: Trword) error{OutOfRange}!void {
        return self.setTrwordFromBinary(address.toBinary(), data);
    }

    pub fn getTrit(self: *const TritMemoryUnmanaged, address: TriAddress) error{OutOfRange}!Trit {
        const binary_address = address.toBinary();
        return self.getTritFromBinary(binary_address);
    }

    pub fn getTritFromBinary(self: *const TritMemoryUnmanaged, address: TriAddressEqual) error{OutOfRange}!Trit {
        var trit_position: usize = undefined;
        const length = self.trit.len * 4;
        if (@abs(address) > length / 2) {
            return error.OutOfRange;
        }

        if (address == 0) {
            // Address 0 is always .zero.
            return .zero;
        }

        if (address < 0) {
            trit_position = length - @abs(address);
        } else {
            trit_position = @intCast(address);
        }
        const byte_position = trit_position / 4;
        const trit_offset = trit_position % 4;
        return switch (trit_offset) {
            0 => self.trit[byte_position].a,
            1 => self.trit[byte_position].b,
            2 => self.trit[byte_position].c,
            3 => self.trit[byte_position].d,
            else => unreachable,
        };
    }

    pub fn getTryte(self: *const TritMemoryUnmanaged, address: TriAddress) error{OutOfRange}!Tryte {
        const binary_address = address.toBinary();
        return self.getTryteFromBinary(binary_address);
    }

    pub fn getTryteFromBinary(self: *const TritMemoryUnmanaged, address: TriAddressEqual) error{OutOfRange}!Tryte {
        return Tryte.fromTrit(try self.getTritFromBinary(address - 1), try self.getTritFromBinary(address), try self.getTritFromBinary(address + 1));
    }

    pub fn getTrword(self: *const TritMemoryUnmanaged, address: TriAddress) error{OutOfRange}!Trword {
        const binary_address = address.toBinary();
        return self.getTrwordFromBinary(binary_address);
    }

    fn getTrwordFromBinary(self: *const TritMemoryUnmanaged, address: TriAddressEqual) error{OutOfRange}!Trword {
        return Trword.fromTryte(try self.getTryteFromBinary(address - 3), try self.getTryteFromBinary(address), try self.getTryteFromBinary(address + 3));
    }
};

const Alignment = enum(u4) {
    trit = 1,
    tryte = 3,
    trword = 9,
};

pub fn AlignForwardsInBinary(address: TriAddressEqual, comptime alignment: Alignment) TriAddressEqual {
    return @divTrunc(address, @intFromEnum(alignment)) * @intFromEnum(alignment);
}

pub fn AlignBackwardsInBinary(address: TriAddressEqual, comptime alignment: Alignment) TriAddressEqual {
    return @divTrunc(address + @intFromEnum(alignment) - 1, @intFromEnum(alignment)) * @intFromEnum(alignment);
}

pub fn AlignForward(address: TriAddress) TriAddress {
    return TriAddress.fromBinary(AlignForwardsInBinary(address.toBinary()));
}

pub fn AlignBackwards(address: TriAddress) TriAddress {
    return TriAddress.fromBinary(AlignBackwardsInBinary(address.toBinary()));
}

test "Trit" {
    const expectEqual = std.testing.expectEqual;

    try expectEqual(Trit.neg, Trit.compare(.zero, .pos));
    try expectEqual(Trit.neg, Trit.compare(.neg, .pos));
    try expectEqual(Trit.neg, Trit.compare(.neg, .zero));
    try expectEqual(Trit.zero, Trit.compare(.neg, .neg));
    try expectEqual(Trit.zero, Trit.compare(.zero, .zero));
    try expectEqual(Trit.zero, Trit.compare(.pos, .pos));
    try expectEqual(Trit.pos, Trit.compare(.pos, .neg));
    try expectEqual(Trit.pos, Trit.compare(.pos, .zero));
    try expectEqual(Trit.pos, Trit.compare(.zero, .neg));
    try expectEqual(-1, Trit.neg.toBinary());
    try expectEqual(0, Trit.zero.toBinary());
    try expectEqual(1, Trit.pos.toBinary());

    const equal_truth_table = [3][3]Trit{
        [_]Trit{ .neg, .zero, .zero },
        [_]Trit{ .zero, .zero, .zero },
        [_]Trit{ .zero, .zero, .pos },
    };

    for ([_]Trit{ .neg, .zero, .pos }) |a| {
        for ([_]Trit{ .neg, .zero, .pos }) |b| {
            try expectEqual(equal_truth_table[@intFromEnum(a)][@intFromEnum(b)], a.equal(b));
        }
    }

    const combine_truth_table = [3][3]Trit{
        [_]Trit{ .neg, .neg, .zero },
        [_]Trit{ .neg, .zero, .pos },
        [_]Trit{ .zero, .pos, .pos },
    };

    for ([_]Trit{ .neg, .zero, .pos }) |a| {
        for ([_]Trit{ .neg, .zero, .pos }) |b| {
            try expectEqual(combine_truth_table[@intFromEnum(a)][@intFromEnum(b)], a.combine(b));
        }
    }

    const half_add_sum_truth_table = [3][3]Trit{
        [_]Trit{ .pos, .neg, .zero },
        [_]Trit{ .neg, .zero, .pos },
        [_]Trit{ .zero, .pos, .neg },
    };

    const half_add_carry_truth_table = [3][3]Trit{
        [_]Trit{ .neg, .zero, .zero },
        [_]Trit{ .zero, .zero, .zero },
        [_]Trit{ .zero, .zero, .pos },
    };

    for ([_]Trit{ .neg, .zero, .pos }) |a| {
        for ([_]Trit{ .neg, .zero, .pos }) |b| {
            const result = a.halfAdd(b);
            try expectEqual(half_add_sum_truth_table[@intFromEnum(a)][@intFromEnum(b)], result.sum);
            try expectEqual(half_add_carry_truth_table[@intFromEnum(a)][@intFromEnum(b)], result.carry);
        }
    }

    const half_multiply_truth_table = [3][3]Trit{
        [_]Trit{ .pos, .zero, .neg },
        [_]Trit{ .zero, .zero, .zero },
        [_]Trit{ .neg, .zero, .pos },
    };

    for ([_]Trit{ .neg, .zero, .pos }) |a| {
        for ([_]Trit{ .neg, .zero, .pos }) |b| {
            try expectEqual(half_multiply_truth_table[@intFromEnum(a)][@intFromEnum(b)], a.halfMultiply(b).result);
        }
    }
}

test "Tryte" {
    const expectEqual = std.testing.expectEqual;

    try expectEqual(Tryte.ZZZ, Tryte.fromTrit(.zero, .zero, .zero));
    try expectEqual(struct { Trit, Trit, Trit }{ .zero, .zero, .zero }, Tryte.toTrit(.ZZZ));
    try expectEqual(Tryte.ZZZ, Tryte.compare(.PPP, .PPP));

    try expectEqual(9, Tryte.PZZ.toBinary());
    try expectEqual(8, Tryte.PZN.toBinary());
    try expectEqual(7, Tryte.PNP.toBinary());
    try expectEqual(6, Tryte.PNZ.toBinary());
    try expectEqual(5, Tryte.PNN.toBinary());
    try expectEqual(4, Tryte.ZPP.toBinary());
    try expectEqual(3, Tryte.ZPZ.toBinary());
}

test "Trword" {
    const expectEqual = std.testing.expectEqual;

    try expectEqual(0 + 3 + 9 + 0 + 81 + 0 + 729, Trword.fromTryte(.PPZ, .ZPZ, .ZZP).toBinary());
    try expectEqual(Trword.fromTryte(.PPZ, .ZPZ, .ZZP), Trword.fromBinary(0 + 3 + 9 + 0 + 81 + 0 + 729));
}

test "TritMemoryUnmanaged" {
    const allocator = std.testing.allocator;
    const expectEqual = std.testing.expectEqual;

    var memory = try TritMemoryUnmanaged.init(allocator, 2187);
    defer memory.deinit(allocator);

    try memory.setTritFromBinary(1, .pos);
    try memory.setTritFromBinary(-1, .neg);
    try expectEqual(.PZN, try memory.getTryteFromBinary(0));
}
