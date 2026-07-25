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

const builtin = @import("builtin");

pub const impl = switch (builtin.cpu.arch) {
    .x86_64 => x86_64,
    .aarch64 => aarch64,
    .arm => arm,
    else => @panic("Unsupported now!"),
};

const x86_64 = struct {
    pub fn syscall0(call_num: usize) usize {
        return asm volatile ("syscall"
            : [ret] "={rax}" (-> usize),
            : [call_num] "{rax}" (call_num),
            : .{ .rcx = true, .r11 = true });
    }

    pub fn syscall1(call_num: usize, a: usize) usize {
        return asm volatile ("syscall"
            : [ret] "={rax}" (-> usize),
            : [call_num] "{rax}" (call_num),
              [a] "{rdi}" (a),
            : .{ .rcx = true, .r11 = true });
    }

    pub fn syscall2(call_num: usize, a: usize, b: usize) usize {
        return asm volatile ("syscall"
            : [ret] "={rax}" (-> usize),
            : [call_num] "{rax}" (call_num),
              [a] "{rdi}" (a),
              [b] "{rsi}" (b),
            : .{ .rcx = true, .r11 = true });
    }

    pub fn syscall3(call_num: usize, a: usize, b: usize, c: usize) usize {
        return asm volatile ("syscall"
            : [ret] "={rax}" (-> usize),
            : [call_num] "{rax}" (call_num),
              [a] "{rdi}" (a),
              [b] "{rsi}" (b),
              [c] "{rdx}" (c),
            : .{ .rcx = true, .r11 = true });
    }

    pub fn syscall4(call_num: usize, a: usize, b: usize, c: usize, d: usize) usize {
        return asm volatile ("syscall"
            : [ret] "={rax}" (-> usize),
            : [call_num] "{rax}" (call_num),
              [a] "{rdi}" (a),
              [b] "{rsi}" (b),
              [c] "{rdx}" (c),
              [d] "{r10}" (d),
            : .{ .rcx = true, .r11 = true });
    }

    pub fn syscall5(call_num: usize, a: usize, b: usize, c: usize, d: usize, e: usize) usize {
        return asm volatile ("syscall"
            : [ret] "={rax}" (-> usize),
            : [call_num] "{rax}" (call_num),
              [a] "{rdi}" (a),
              [b] "{rsi}" (b),
              [c] "{rdx}" (c),
              [d] "{r10}" (d),
              [e] "{r8}" (e),
            : .{ .rcx = true, .r11 = true });
    }

    pub fn syscall6(call_num: usize, a: usize, b: usize, c: usize, d: usize, e: usize, f: usize) usize {
        return asm volatile ("syscall"
            : [ret] "={rax}" (-> usize),
            : [call_num] "{rax}" (call_num),
              [a] "{rdi}" (a),
              [b] "{rsi}" (b),
              [c] "{rdx}" (c),
              [d] "{r10}" (d),
              [e] "{r8}" (e),
              [f] "{r9}" (f),
            : .{ .rcx = true, .r11 = true });
    }
};

const aarch64 = struct {
    pub fn syscall0(call_num: usize) usize {
        return asm volatile ("svc"
            : [ret] "={x0}" (-> usize),
            : [call_num] "{x8}" (call_num),
            : .{});
    }

    pub fn syscall1(call_num: usize, a: usize) usize {
        return asm volatile ("svc"
            : [ret] "={x0}" (-> usize),
            : [call_num] "{x8}" (call_num),
              [a] "{x0}" (a),
            : .{});
    }

    pub fn syscall2(call_num: usize, a: usize, b: usize) usize {
        return asm volatile ("svc"
            : [ret] "={x0}" (-> usize),
            : [call_num] "{x8}" (call_num),
              [a] "{x0}" (a),
              [b] "{x1}" (b),
            : .{});
    }

    pub fn syscall3(call_num: usize, a: usize, b: usize, c: usize) usize {
        return asm volatile ("svc"
            : [ret] "={x0}" (-> usize),
            : [call_num] "{x8}" (call_num),
              [a] "{x0}" (a),
              [b] "{x1}" (b),
              [c] "{x2}" (c),
            : .{});
    }

    pub fn syscall4(call_num: usize, a: usize, b: usize, c: usize, d: usize) usize {
        return asm volatile ("svc"
            : [ret] "={x0}" (-> usize),
            : [call_num] "{x8}" (call_num),
              [a] "{x0}" (a),
              [b] "{x1}" (b),
              [c] "{x2}" (c),
              [d] "{x3}" (d),
            : .{});
    }

    pub fn syscall5(call_num: usize, a: usize, b: usize, c: usize, d: usize, e: usize) usize {
        return asm volatile ("svc"
            : [ret] "={x0}" (-> usize),
            : [call_num] "{x8}" (call_num),
              [a] "{x0}" (a),
              [b] "{x1}" (b),
              [c] "{x2}" (c),
              [d] "{x3}" (d),
              [e] "{x4}" (e),
            : .{});
    }

    pub fn syscall6(call_num: usize, a: usize, b: usize, c: usize, d: usize, e: usize, f: usize) usize {
        return asm volatile ("svc"
            : [ret] "={x0}" (-> usize),
            : [call_num] "{x8}" (call_num),
              [a] "{x0}" (a),
              [b] "{x1}" (b),
              [c] "{x2}" (c),
              [d] "{x3}" (d),
              [e] "{x4}" (e),
              [f] "{x5}" (f),
            : .{});
    }
};

const arm = struct {
    pub fn syscall0(call_num: usize) usize {
        return asm volatile ("svc"
            : [ret] "={r0}" (-> usize),
            : [call_num] "{r7}" (call_num),
            : .{});
    }

    pub fn syscall1(call_num: usize, a: usize) usize {
        return asm volatile ("svc"
            : [ret] "={r0}" (-> usize),
            : [call_num] "{r7}" (call_num),
              [a] "{r0}" (a),
            : .{});
    }

    pub fn syscall2(call_num: usize, a: usize, b: usize) usize {
        return asm volatile ("svc"
            : [ret] "={r0}" (-> usize),
            : [call_num] "{r7}" (call_num),
              [a] "{r0}" (a),
              [b] "{r1}" (b),
            : .{});
    }

    pub fn syscall3(call_num: usize, a: usize, b: usize, c: usize) usize {
        return asm volatile ("svc"
            : [ret] "={r0}" (-> usize),
            : [call_num] "{r7}" (call_num),
              [a] "{r0}" (a),
              [b] "{r1}" (b),
              [c] "{r2}" (c),
            : .{});
    }

    pub fn syscall4(call_num: usize, a: usize, b: usize, c: usize, d: usize) usize {
        return asm volatile ("svc"
            : [ret] "={r0}" (-> usize),
            : [call_num] "{r7}" (call_num),
              [a] "{r0}" (a),
              [b] "{r1}" (b),
              [c] "{r2}" (c),
              [d] "{r3}" (d),
            : .{});
    }

    pub fn syscall5(call_num: usize, a: usize, b: usize, c: usize, d: usize, e: usize) usize {
        return asm volatile ("svc"
            : [ret] "={r0}" (-> usize),
            : [call_num] "{r7}" (call_num),
              [a] "{r0}" (a),
              [b] "{r1}" (b),
              [c] "{r2}" (c),
              [d] "{r3}" (d),
              [e] "{r4}" (e),
            : .{});
    }

    pub fn syscall6(call_num: usize, a: usize, b: usize, c: usize, d: usize, e: usize, f: usize) usize {
        return asm volatile ("svc"
            : [ret] "={r0}" (-> usize),
            : [call_num] "{r7}" (call_num),
              [a] "{r0}" (a),
              [b] "{r1}" (b),
              [c] "{r2}" (c),
              [d] "{r3}" (d),
              [e] "{r4}" (e),
              [f] "{r5}" (f),
            : .{});
    }
};
