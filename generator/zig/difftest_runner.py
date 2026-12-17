"""Zig runner for generator/difftest_langs.py (see plugin_runners() there).

One throwaway Zig program imports every generated package's src/root.zig as a named module and
answers the line protocol: "crate<TAB>input" in, "Result<TAB>compact" out, with every character
other than an ASCII letter or digit written as \\u{hex}. It also checks that Identifier.parse
agrees with validate and compact, and answers "PARSE-DISAGREES" when it does not. It is built
once per run, in ReleaseSafe, so integer overflow and out-of-bounds access still panic.
"""

import os
import subprocess

MAIN = r'''const std = @import("std");

__IMPORTS__

const libs = .{
__TABLE__
};

/// Each character other than an ASCII letter or digit as \u{hex} of its code point. A byte
/// that does not decode as UTF-8 is written as INVALID-UTF8 so that it cannot match.
fn escape(w: *std.Io.Writer, s: []const u8) !void {
    var i: usize = 0;
    while (i < s.len) {
        const b = s[i];
        if (std.ascii.isAlphanumeric(b)) {
            try w.writeByte(b);
            i += 1;
            continue;
        }
        const n = std.unicode.utf8ByteSequenceLength(b) catch {
            try w.writeAll("INVALID-UTF8");
            i += 1;
            continue;
        };
        if (i + n > s.len) {
            try w.writeAll("INVALID-UTF8");
            i += 1;
            continue;
        }
        const cp = std.unicode.utf8Decode(s[i .. i + n]) catch {
            try w.writeAll("INVALID-UTF8");
            i += 1;
            continue;
        };
        try w.print("\\u{{{x}}}", .{cp});
        i += n;
    }
}

fn unescape(out: []u8, s: []const u8) []u8 {
    var n: usize = 0;
    var i: usize = 0;
    while (i < s.len) {
        if (std.mem.startsWith(u8, s[i..], "\\u{")) {
            const end = std.mem.indexOfScalarPos(u8, s, i, '}').?;
            const cp = std.fmt.parseInt(u21, s[i + 3 .. end], 16) catch unreachable;
            n += std.unicode.utf8Encode(cp, out[n..]) catch unreachable;
            i = end + 1;
        } else {
            out[n] = s[i];
            n += 1;
            i += 1;
        }
    }
    return out[0..n];
}

fn kindName(tag: []const u8) []const u8 {
    if (std.mem.eql(u8, tag, "characters")) return "Characters";
    if (std.mem.eql(u8, tag, "length")) return "Length";
    if (std.mem.eql(u8, tag, "checksum")) return "Checksum";
    if (std.mem.eql(u8, tag, "date")) return "Date";
    if (std.mem.eql(u8, tag, "structure")) return "Structure";
    return "UNKNOWN";
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.arena.allocator();
    var in_buffer: [1 << 20]u8 = undefined;
    var reader: std.Io.File.Reader = .init(.stdin(), io, &in_buffer);
    var out_buffer: [1 << 16]u8 = undefined;
    var writer: std.Io.File.Writer = .init(.stdout(), io, &out_buffer);
    const w = &writer.interface;
    var input_buffer: [1 << 20]u8 = undefined;
    while (try reader.interface.takeDelimiter('\n')) |line| {
        const tab = std.mem.indexOfScalar(u8, line, '\t').?;
        const crate = line[0..tab];
        const input = unescape(&input_buffer, line[tab + 1 ..]);
        var found = false;
        inline for (libs) |entry| {
            if (!found and std.mem.eql(u8, crate, entry[0])) {
                found = true;
                const lib = entry[1];
                const result = lib.validate(input);
                const compacted = try lib.compactAlloc(gpa, input);
                defer gpa.free(compacted);
                var agrees = lib.isValid(input) == (result == null);
                if (lib.Identifier.parse(input)) |parsed| {
                    agrees = agrees and result == null and std.mem.eql(u8, parsed.value(), compacted);
                } else |err| {
                    agrees = agrees and result != null and lib.ErrorKind.fromError(err) == result.?;
                }
                if (!agrees) {
                    try w.writeAll("PARSE-DISAGREES");
                } else if (result) |kind| {
                    try w.writeAll(kindName(@tagName(kind)));
                } else {
                    try w.writeAll("Ok");
                }
                try w.writeByte('\t');
                try escape(w, compacted);
                try w.writeByte('\n');
            }
        }
        if (!found) {
            try w.writeAll("UNKNOWN-CRATE\t\n");
        }
    }
    try w.flush();
}
'''


def run(crates, work, root):
    work.mkdir(parents=True, exist_ok=True)
    present = [c for c in crates if (root / c / "implementations" / "zig").exists()]
    libs = [(c, c.replace("-", "_")) for c in present]
    imports = "\n".join(f'const {lib} = @import("{lib}");' for _, lib in libs)
    table = "\n".join(f'    .{{ "{c}", {lib} }},' for c, lib in libs)
    src = work / "runner.zig"
    src.write_text(MAIN.replace("__IMPORTS__", imports).replace("__TABLE__", table), encoding="utf-8")
    args = ["zig", "build-exe", "-OReleaseSafe", "--name", "runner"]
    args += [a for _, lib in libs for a in ("--dep", lib)]
    args.append(f"-Mroot={src}")
    for c, lib in libs:
        args.append(f"-M{lib}={root / c / 'implementations' / 'zig' / 'src' / 'root.zig'}")
    env = dict(os.environ)
    env.setdefault("ZIG_GLOBAL_CACHE_DIR", str(work / "zig-global-cache"))
    subprocess.run(args + ["--cache-dir", str(work / "zig-cache")], check=True, cwd=work, env=env)
    return present, [str(work / "runner")]
