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

pub const Window = u32;
pub const Pixmap = u32;
pub const Cursor = u32;
pub const Font = u32;
pub const GContext = u32;
pub const Colormap = u32;
pub const Drawable = u32; // Window or Pixmap
pub const Fontable = u32; // Font or GContext
pub const Atom = u32;
pub const VisualID = u32;
pub const Timestamp = u32;
const Gravity = enum {
    forget,
    static,
    north_west,
    north,
    north_east,
    west,
    center,
    east,
    south_west,
    south,
    south_east,
};

pub const BitGravity = Gravity;
pub const WinGravity = Gravity;

pub const PointerEvent = enum {
    butten_press,
    butten_release,
    enter_window,
    leave_window,
    pointer_motion,
    pointer_motion_hint,
    butten_1_motion,
    butten_2_motion,
    butten_3_motion,
    butten_4_motion,
    butten_5_motion,
    butten_motion,
    keymap_state,
};

pub const DeviceEvent = enum {
    key_press,
    key_release,
    butten_press,
    butten_release,
    pointer_motion,
    butten_1_motion,
    butten_2_motion,
    butten_3_motion,
    butten_4_motion,
    butten_5_motion,
    butten_motion,
};

pub const Event = enum {
    key_press,
    key_release,
    owner_grab_butten,
    butten_press,
    butten_release,
    enter_window,
    leave_window,
    pointer_motion,
    pointer_motion_hint,
    butten_1_motion,
    butten_2_motion,
    butten_3_motion,
    butten_4_motion,
    butten_5_motion,
    butten_motion,
    exposure,
    visibility_change,
    structure_notify,
    resize_redirect,
    substructure_notify,
    substructure_redirect,
    focus_change,
    property_change,
    colormap_change,
    keymap_state,
};

pub const KeySym = u32;
pub const KeyCode = u8;
pub const Butten = u8;
pub const KeyMask = enum {
    shift,
    lock,
    control,
    mod1,
    mod2,
    mod3,
    mod4,
    mod5,
};

pub const ButtenMask = enum {
    butten1,
    butten2,
    butten3,
    butten4,
    butten5,
};

pub const KeyButtenMask = u16; // KeyMask or ButtenMask
pub const String8 = [*]u8;
pub const String16 = [*]u16;

pub const Point = extern struct {
    x: i16,
    y: i16,
};

pub const Rectangle = extern struct {
    x: i16,
    y: i16,
    width: u16,
    height: u16,
};

pub const Arc = extern struct {
    x: i16,
    y: i16,
    width: u16,
    height: u16,
    angle1: i16,
    angle2: i16,
};

const Request = packed struct {
    major_opcode: u8,
    length: u16,
    data: u8,

    pub const Raw = [*]u32;
};

const Reply = packed struct {
    length: u32,

    pub const Raw = [*]u32;
};

const Error = struct {
    const Common = packed struct {
        err: u8,
        code: u8,
        sequence_number: u16,
        padding1: u32 = 0,
        padding2: u64 = 0,
        padding3: u64 = 0,
        padding4: u64 = 0,
    };

    const Request = packed struct {
        pub const CreateWindow = packed struct {};
    };
};

pub const Connection = struct {
    pub const ClientPrefix = packed struct {
        byteOrder: enum(u8) {
            little_endian = 'B',
            big_endian = 'l',
        },
        major_version: u16,
        minor_version: u16,
        // auth_protocol_name: []const u8
        // auth_protocol_data: []const u8
    };

    pub const ServerPrefix = packed struct {
        success: enum(u8) {
            failed,
            success,
            authenticate,
        },
        data: packed union {
            failed: packed struct {
                major_version: u16,
                minor_version: u16,
                // reason: [:0]const u8
            },
            authenticate: packed struct {
                // reason: [:0]const u8
            },
            success: packed struct {
                major_version: u16,
                minor_version: u16,
                // vendor: [:0]const u8
                release_number: u32,
                resource_id_base: u32,
                resource_id_mask: u32,
                image_byte_order: enum(u8) {
                    lsb_first,
                    msb_first,
                },
                bitmap_scanline_unit: enum(u8) {
                    @"8" = 8,
                    @"16" = 16,
                    @"32" = 32,
                },
                bitmap_scanline_pad: enum(u8) {
                    @"8" = 8,
                    @"16" = 16,
                    @"32" = 32,
                },
                bitmap_bit_order: enum(u8) {
                    least_significant,
                    most_significant,
                },
                // pixmap_formats: []Format
                // 

                const Format = packed struct {
                    depth: u8,
                    bits_per_pixel: enum(u8) {
                        @"1" = 1,
                        @"4" = 4,
                        @"8" = 8,
                        @"16" = 16,
                        @"24" = 24,
                        @"32" = 32,
                    },
                    scanline_pad: enum(u8) {
                        @"8" = 8,
                        @"16" = 16,
                        @"32" = 32,
                    },
                };
            },
        },
    };
};
