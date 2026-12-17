//! The README's code examples, run as tests so that the README cannot drift from the code.
//! Generated from the same snippets as the README. They import the package as a user would.

const std = @import("std");
const id = @import("mexico_clave_unica_de_registro_de_poblacion");

// README: 1. Validate what the user typed
test "validate what the user typed" {
    const typed = "GODE561231HDFRRN00";
    if (id.validate(typed)) |kind| {
        // A rule is broken: `kind` names it, and `kind.description()` describes it.
        std.debug.print("rejected: {s}\n", .{kind.description()});
        return error.TestUnexpectedResult;
    }
    // No rule is broken: accept the value.
    try std.testing.expect(id.isValid(typed));
}

// README: 2. Tell the user what is wrong
fn message(kind: id.ErrorKind) []const u8 {
    return switch (kind) {
        .characters => "This number contains characters that are not allowed.",
        .length => "This number has the wrong number of characters.",
        .checksum => "This number looks mistyped: its check digit does not match.",
        .date => "The date of birth in this number is not a real date.",
        .structure => "This number does not follow the issuing rules.",
    };
}

test "tell the user what is wrong" {
    const kind = id.validate("§ODE561231HDFRRN00") orelse return error.TestUnexpectedResult;
    try std.testing.expectEqualStrings("This number contains characters that are not allowed.", message(kind));
}

// README: 3. Keep the validated value
test "keep the validated value" {
    const parsed = try id.Identifier.parse("GODE561231HDFRRN00");
    try std.testing.expectEqualStrings("GODE561231HDFRRN00", parsed.value());
    try std.testing.expectEqual(18, parsed.value().len);
}

// README: 4. Normalize before storing
test "normalize before storing" {
    const typed = "GODE561231HDFRRN00";
    var buffer: [id.compactBufferLen(typed.len)]u8 = undefined;
    try std.testing.expectEqualStrings("GODE561231HDFRRN00", id.compact(typed, &buffer));

    // Or let an allocator size the buffer.
    const owned = try id.compactAlloc(std.testing.allocator, typed);
    defer std.testing.allocator.free(owned);
    try std.testing.expectEqualStrings("GODE561231HDFRRN00", owned);
}

// README: 5. Check many values at once
test "check many values at once" {
    const inputs = [_][]const u8{ "GODE561231HDFRRN00", "§ODE561231HDFRRN00", "" };
    var accepted: usize = 0;
    var problems: usize = 0;
    for (inputs) |input| {
        if (id.isValid(input)) {
            accepted += 1;
        } else {
            problems += 1;
        }
    }
    try std.testing.expectEqual(1, accepted);
    try std.testing.expectEqual(2, problems);
}

// README: 6. Catch an invalid value
test "catch an invalid value" {
    if (id.Identifier.parse("§ODE561231HDFRRN00")) |_| {
        return error.TestUnexpectedResult;
    } else |err| {
        try std.testing.expectEqual(error.Characters, err);
        const kind = id.ErrorKind.fromError(err);
        try std.testing.expectEqual(id.ErrorKind.characters, kind);
        try std.testing.expectEqualStrings("characters that cannot appear in this identifier", kind.description());
    }
}
