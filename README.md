# aslibrary
This is a toy library written in zig. It may have some hidden mistakes and ugly code lines. 

## Usage
```zig
// Use zig fetch --save git+https://github.com/asasadws/aslibrary.git in your project
// Add these in your build.zig
const aslibrary = b.dependency("aslibrary", .{
    .target = target,
    .optimize = optimize,
});

exe.root_module.addImport("aslib", aslibrary.module("aslibrary"));
// Use aslib to access this library
```

## License
This library use LGPL 3. You can pick newer version as your wish.
