#!/usr/bin/env python3
"""Generate one self-contained Swift package (SwiftPM) per national identifier.

Each package is the Swift twin of the Rust crate of the same identifier: the same rules, the same
error kinds, the same worked examples. Names, documentation and examples come from the Rust
definitions through generate.py (see lang_common.py); only the validator code and any extra tests
come from generator/swift/defs/*.swift (see FORMAT.md). Packages share no code.

Usage: python3 -I generator/swift/generate_swift.py [slug-or-def-name ...]
Output: <crate>/<crate>-swift/
"""

import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import lang_common as lc  # noqa: E402
from lang_common import rs  # noqa: E402

TOOLS_VERSION = "5.9"
REPO = "https://github.com/publicprojects-io/{name}.git"


def s(v):
    """A Swift string literal; non-ASCII kept as is, control characters escaped."""
    out = []
    for ch in v:
        o = ord(ch)
        if ch == '"':
            out.append('\\"')
        elif ch == "\\":
            out.append("\\\\")
        elif ch == "\n":
            out.append("\\n")
        elif ch == "\t":
            out.append("\\t")
        elif ch == "\r":
            out.append("\\r")
        elif o < 32 or o == 127 or 0x80 <= o < 0xA0:
            out.append(f"\\u{{{o:x}}}")
        else:
            out.append(ch)
    return '"' + "".join(out) + '"'


def module(c):
    return f"PublicProjects{c.ty}"


def case(kind):
    return kind[0].lower() + kind[1:]


def result(r):
    return "nil" if r == "Ok" else "." + case(r)


def indent(text, n=4):
    pad = " " * n
    return "\n".join(pad + line if line.strip() else "" for line in text.split("\n"))


def doc(text, prefix="/// "):
    return lc.wrap(text, prefix)


def tutorial(c):
    """(title, test name, body, expected output)."""
    ty = c.ty
    ex, bad = s(c.example), s(c.bad)
    msgs = "\n".join(f"    case .{case(k)}:\n        return {s(rs.USER_MESSAGES[k])}" for k in lc.KINDS)
    return [
        ("1. Validate what the user typed", "testValidate", f"""let typed = {ex}
if {ty}.validate(typed) == nil {{
    // Accept the value.
    print("accepted")
}}""", "accepted"),
        ("2. Tell the user what is wrong", "testMessage", f"""func message(_ error: ErrorKind) -> String {{
    switch error {{
{msgs}
    }}
}}

if let error = {ty}.validate({bad}) {{
    print(message(error))
}}""", rs.USER_MESSAGES["Characters"]),
        ("3. Keep the validated value", "testParse", f"""let id = try {ty}.parse({ex})
print(id)
print("stored \\(id.value.count) characters")""", f"{c.compact_example}\nstored {len(c.compact_example)} characters"),
        ("4. Normalize before storing", "testCompact", f"""print({ty}.compact({ex}))""", c.compact_example),
        ("5. Check many values at once", "testMany", f"""let inputs = [{ex}, {bad}, ""]
let accepted = inputs.filter {{ {ty}.isValid($0) }}
print(accepted.count, inputs.count - accepted.count)""", "1 2"),
        ("6. Catch an invalid value", "testErrors", f"""do {{
    _ = try {ty}.parse({bad})
}} catch {{
    print(error as? ErrorKind == .characters)
    print(error)
}}""", f"true\n{lc.MESSAGES['Characters']}"),
    ]


def readme_snippet(c, body, output):
    out = "\n".join("// " + l for l in output.split("\n"))
    return f"import {module(c)}\n\n{body}\n// Prints:\n{out}"


def lang(c):
    ty, m = c.ty, module(c)
    return {
        "lang": "Swift",
        "fence": "swift",
        "title": c.pkg,
        "install": f"""Swift Package Manager, in `Package.swift`:

```swift
dependencies: [
    .package(url: "{REPO.format(name=c.crate)}", from: "{rs.VERSION}"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "{m}", package: "{c.pkg}"),
    ]),
]
```""",
        "requirement": f"The package needs Swift {TOOLS_VERSION} or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import {m}`; the module is named `{m}` and the type `{ty}`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.",
        "quick": f"""import {m}

// A well-formed value passes.
{ty}.validate({s(c.example)}) // nil
{ty}.isValid({s(c.example)}) // true

// A malformed value fails with the rule it broke.
{ty}.validate({s(c.bad)}) == .characters // true""",
        "tutorial": [(t, readme_snippet(c, b, o)) for t, _, b, o in tutorial(c)],
        "result": result,
        "kind": lambda k: "." + case(k),
        "api_rows": [
            [f"`{ty}.validate(_ value: String) -> ErrorKind?`", "Check a value; `nil` when valid, otherwise the rule it broke."],
            [f"`{ty}.isValid(_ value: String) -> Bool`", "Check a value when only yes or no matters."],
            [f"`{ty}.compact(_ value: String) -> String`", "The normalized form that is validated and stored."],
            [f"`{ty}.parse(_ value: String) throws -> {ty}`", "Validate and keep the value; throws the `ErrorKind`."],
            [f"`{ty}.init?(_ description: String)`", "Validate and keep the value, or `nil` (`LosslessStringConvertible`)."],
            [f"`{ty}`", "A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded)."],
            ["`ErrorKind`", "`.characters`, `.length`, `.checksum`, `.date`, `.structure`; an `Error`, `CaseIterable` and `Sendable` enum whose `rawValue` is the Rust variant name and whose `description` is the fixed message."],
        ] + ([[f"`{ty}.luhnCheckPasses(_ value: String) -> Bool`", "Advisory Luhn check; a failure does not make the value invalid."]]
             if "pub fn luhn_check_passes" in c.meta["code"] else []),
        "advisory_fn": "luhnCheckPasses",
        "null_note": "Every function is total over strings: none traps or throws anything but an `ErrorKind`. Full documentation is in the Swift doc comments (Quick Help, DocC).",
        "design": [
            "**Strict.** Builds with `-warnings-as-errors`; no Foundation, no dependencies.",
            "**Bytes, not grapheme clusters.** Rules run on the UTF-8 bytes of the string, exactly as the Rust crate's do, so canonical equivalence and grapheme clustering never change a result; equality, hashing and ordering of values compare bytes too.",
        ],
        "development": "swift build -Xswiftc -warnings-as-errors\nswift test   # unit tests, worked examples and the README examples",
        "doc_word": "Swift doc comments",
        "package_id": c.pkg,
        "source": f"Sources/{m}/{ty}.swift",
        "names": {
            "compact_sig": f"{ty}.compact(_ value: String) -> String",
            "null_clause": "; never traps",
            "idempotent": "compact(compact(x)) == compact(x)",
            "validate_sig": f"{ty}.validate(_ value: String) -> ErrorKind?",
            "valid_means": "`nil`",
            "rust_map": "`Ok(())` ↔ `nil`, `Err(Error::K)` ↔ `ErrorKind.k`, whose `rawValue` is `\"K\"`",
        },
        "contract": [
            "`validate` returns either `nil` or an `ErrorKind`.",
            "`isValid(x)` is true exactly when `validate(x)` is `nil`.",
            f"`parse(x)` throws `e` exactly when `validate(x)` returns `e`; otherwise it returns a `{ty}` holding `compact(x)`. `{ty}(x)` is `nil` exactly when `parse(x)` throws.",
            f"`{ty}.value` and `description` give the compact form; encoding writes it as a single string and decoding validates as `parse` does; two values are equal when the UTF-8 bytes of their compact forms are equal, and order by those bytes.",
        ],
    }


def source(c, sdef, helpers, order):
    ty = c.ty
    i = c.info
    code = sdef["code"].replace("__TYPE__", ty)
    if not re.search(r"^private func compactUnchecked\(", code, flags=re.M):
        code += "\n/// Removes separators; see `compact`.\nprivate func compactUnchecked(_ value: [UInt8]) -> [UInt8] {\n    stripSeparators(value)\n}\n"
    helper_code = "\n".join(lc.used_helper_code(code, helpers, order))
    errs = "\n".join(f"/// - ``ErrorKind/{case(k)}``: {rs.ERROR_GUIDE[k]}." for k in c.errors)
    cases = []
    for k, _, _ in rs.ERRORS:
        cases.append(f"{doc(lc.kind_doc(k, c.errors), '    /// ')}\n    case {case(k)} = {s(k)}")
    messages = "\n".join(f"        case .{case(k)}:\n            return {s(t)}" for k, _, t in rs.ERRORS)
    return f'''{doc(f"{ty}: the {i['name_en']} of {i['country_en']} ({i['name']}).", "// ")}
//
{doc(f"This module is the Swift twin of the Rust crate {c.crate}: same rules, same error kinds, same worked examples. The contract is in spec/index.md.", "// ")}

/// Why an identifier failed validation: which rule it broke.
///
/// Its ``description`` never contains any part of the input, so it is safe to log. The kinds are
/// the same in every identifier package of this family, and match the Rust crates' `Error`
/// variants; ``rawValue`` is the variant's name, such as `"Checksum"`.
public enum ErrorKind: String, Error, CaseIterable, Sendable, CustomStringConvertible {{
{(chr(10) + chr(10)).join(cases)}

    /// A short lower-case description of the rule, the same text as the Rust crate's `Display`.
    /// It never contains any part of the input.
    public var description: String {{
        switch self {{
{messages}
        }}
    }}
}}

{doc(f"A {i['name_en']} ({i['country_en']}) that has passed validation, held in its compact form.")}
///
{doc(i['description'])}
///
{doc(rs.md_doc(c.meta['doc'], 'luhnCheckPasses'))}
///
/// The rules are tried in order and the first one broken is reported:
///
{errs}
///
/// Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
/// that passes is well formed; it does not prove that the identifier was issued.
///
/// Make one with ``parse(_:)`` (which throws the ``ErrorKind``) or ``init(_:)`` (which returns
/// `nil`); two spellings of one identifier give equal values. Equality, hashing and ordering
/// compare the UTF-8 bytes of the compact form. Encoded, it is a single string; decoding
/// validates it.
///
/// ```swift
/// {ty}.validate({s(c.example)}) // nil
/// {ty}.validate({s(c.bad)}) // .characters
/// ```
public struct {ty}: Hashable, Comparable, Sendable, CustomStringConvertible, LosslessStringConvertible, Codable {{
    /// The compact form of the identifier, without separators.
    public let value: String

    private init(compact: [UInt8]) {{
        value = String(decoding: compact, as: UTF8.self)
    }}

{doc(f"Validates a {i['name_en']} ({i['country_en']}).", "    /// ")}
    ///
    /// The value is first reduced to its ``compact(_:)`` form; the rules then run in order and
    /// the first one broken is returned. A passing value is well formed; it is not proof that the
    /// identifier was issued.
    ///
    /// - Parameter value: The identifier as typed, with or without separators.
    /// - Returns: `nil` when every rule passes, otherwise the ``ErrorKind`` of the first rule
    ///   broken.
    public static func validate(_ value: String) -> ErrorKind? {{
        // Separators are removed first, then the identifier's own rules run on what remains.
        validateCompact(compactUnchecked(Array(value.utf8)))
    }}

    /// Whether ``validate(_:)`` accepts the identifier.
    ///
    /// - Parameter value: The identifier as typed.
    /// - Returns: `true` exactly when ``validate(_:)`` returns `nil`.
    public static func isValid(_ value: String) -> Bool {{
        validate(value) == nil
    }}

{doc("The form that is validated and stored. " + c.compact_rule, "    /// ")}
    ///
    /// It never fails: validation, not normalization, decides whether a value is acceptable.
    /// Applying it twice gives the same result as applying it once.
    ///
    /// - Parameter value: The identifier as typed.
    /// - Returns: The compact form.
    public static func compact(_ value: String) -> String {{
        String(decoding: compactUnchecked(Array(value.utf8)), as: UTF8.self)
    }}

    /// Validates the identifier and keeps its ``compact(_:)`` form.
    ///
    /// - Parameter value: The identifier as typed.
    /// - Returns: The validated identifier.
    /// - Throws: The ``ErrorKind`` of the first rule broken.
    public static func parse(_ value: String) throws -> {ty} {{
        let compact = compactUnchecked(Array(value.utf8))
        if let error = validateCompact(compact) {{
            throw error
        }}
        return {ty}(compact: compact)
    }}

    /// Validates the identifier as ``parse(_:)`` does, or returns `nil` when it is not valid.
    ///
    /// - Parameter description: The identifier as typed.
    public init?(_ description: String) {{
        guard let parsed = try? {ty}.parse(description) else {{
            return nil
        }}
        self = parsed
    }}

    /// The compact form, without separators.
    public var description: String {{
        value
    }}

    /// Two values are equal when the UTF-8 bytes of their compact forms are equal.
    public static func == (lhs: {ty}, rhs: {ty}) -> Bool {{
        lhs.value.utf8.elementsEqual(rhs.value.utf8)
    }}

    /// Hashes the UTF-8 bytes of the compact form, consistently with `==`.
    public func hash(into hasher: inout Hasher) {{
        hasher.combine(value.utf8.count)
        for byte in value.utf8 {{
            hasher.combine(byte)
        }}
    }}

    /// Orders values by the UTF-8 bytes of their compact forms, as the Rust crate does.
    public static func < (lhs: {ty}, rhs: {ty}) -> Bool {{
        lhs.value.utf8.lexicographicallyPrecedes(rhs.value.utf8)
    }}

    /// Decodes a single string and validates it as ``parse(_:)`` does.
    ///
    /// - Throws: `DecodingError.dataCorrupted`, whose description is the ``ErrorKind``'s fixed
    ///   message (never the input), when the string is not valid.
    public init(from decoder: Decoder) throws {{
        let container = try decoder.singleValueContainer()
        let text = try container.decode(String.self)
        let compact = compactUnchecked(Array(text.utf8))
        if let error = validateCompact(compact) {{
            throw DecodingError.dataCorruptedError(in: container, debugDescription: error.description)
        }}
        self.init(compact: compact)
    }}

    /// Encodes the compact form as a single string.
    public func encode(to encoder: Encoder) throws {{
        var container = encoder.singleValueContainer()
        try container.encode(value)
    }}
}}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the UTF-8 bytes of the compact form and applies the scheme's rules
// in order, returning the first rule broken, or nil when every rule passes. It returns exactly
// what the Rust crate's validator returns for the same input.

{code.rstrip()}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no dependencies.

{helper_code.rstrip()}
'''


def tests(c, sdef):
    ty, m = c.ty, module(c)
    worked = "\n".join(f"        ({s(v)}, {result(r)})," for v, r in c.examples)
    extra = sdef["tests"].replace("__TYPE__", ty)
    ex, bad = s(c.example), s(c.bad)
    extra_block = "" if not extra else "\n\n    // Scheme-specific cases, ported from the Rust crate's tests.\n\n" + indent(extra)
    return f'''import Foundation
import XCTest
import {m}

final class {ty}Tests: XCTestCase {{
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
{worked}
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {{
        XCTAssertEqual({ty}.validate(value), want, "validate(\\(value.debugDescription))", file: file, line: line)
    }}

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {{
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\\(a.debugDescription) != \\(b.debugDescription)", file: file, line: line)
    }}

    func testExampleIsValidAndEveryConstructorAgrees() throws {{
        expect({ex}, nil)
        XCTAssertTrue({ty}.isValid({ex}))
        let id = try {ty}.parse({ex})
        sameBytes(id.value, {ty}.compact({ex}))
        sameBytes(id.value, {s(c.compact_example)})
        sameBytes(id.description, id.value)
        XCTAssertEqual({ty}({ex}), id)
        XCTAssertEqual({ty}(id.description), id)
        XCTAssertEqual(try {ty}.parse({ty}.compact({ex})), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try {ty}.parse({ty}.compact({ex}))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), {s('["' + c.compact_example + '"]')})
        XCTAssertEqual(try JSONDecoder().decode([{ty}].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([{ty}].self, from: Data({s('["' + c.bad + '"]')}.utf8)))
    }}

    func testWorkedExamples() {{
        for (value, want) in worked {{
            expect(value, want)
            XCTAssertEqual({ty}.isValid(value), want == nil, "isValid(\\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual({ty}(value) == nil, want != nil)
            do {{
                let id = try {ty}.parse(value)
                XCTAssertNil(want, "parse(\\(value.debugDescription)) accepted")
                sameBytes(id.value, {ty}.compact(value))
            }} catch {{
                XCTAssertEqual(error as? ErrorKind, want, "parse(\\(value.debugDescription)) threw \\(error)")
            }}
        }}
    }}

    func testCompactIsIdempotent() {{
        for (value, want) in worked {{
            let once = {ty}.compact(value)
            sameBytes({ty}.compact(once), once)
            expect(once, want)
        }}
    }}

    func testValidationIsTotal() {{
        let scalars = Array({ex}.unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\\u{{0}}", "a", "Z", "-", " ", "\\u{{301}}"]
        for i in scalars.indices {{
            for r in replacements {{
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = {ty}.validate(value)
                _ = {ty}.compact(value)
                _ = {ty}(value)
            }}
        }}
        for i in 0..<max(scalars.count - 1, 0) {{
            for r in ["é", "ß", "Ñ", "𝟘", "e\\u{{301}}", "🇬🇧"] {{
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = {ty}.validate(value)
            }}
        }}
        for n in 0..<40 {{
            for c in ["0", "9", "A", "é", "€", "§"] {{
                _ = {ty}.validate(String(repeating: c, count: n))
            }}
        }}
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = {ty}.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }}

    func testErrorsNameTheRuleAndNeverEchoTheInput() {{
        let error = {ty}.validate({bad})
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, {s(lc.MESSAGES['Characters'])})
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }}{extra_block}
}}
'''


def readme_tests(c):
    blocks = []
    for title, name, body, output in tutorial(c):
        blocks.append(f'''    // README: {title}
    func {name}() throws {{
        var output: [String] = []
        func print(_ items: Any...) {{
            output.append(items.map {{ "\\($0)" }}.joined(separator: " "))
        }}

{indent(body, 8)}

        XCTAssertEqual(output.joined(separator: "\\n"), {s(output)})
    }}''')
    return f'''// The README's code examples, run as tests (with checked output) so that the README cannot
// drift from the code. Generated from the same snippets as the README; `print` is captured.
import XCTest
import {module(c)}

final class ReadmeTests: XCTestCase {{
{(chr(10) + chr(10)).join(blocks)}
}}
'''


def package_swift(c, root=""):
    """Package.swift of the package; with root set, the identifier repository's root manifest,
    whose targets point into implementations/swift so SwiftPM can use the repository URL."""
    m = module(c)
    paths = (f'path: "{root}Sources/{m}"', f'path: "{root}Tests/{m}Tests"') if root else ("", "")
    target = f'.target(name: "{m}"{", " + paths[0] if root else ""})'
    test = f'.testTarget(name: "{m}Tests", dependencies: ["{m}"]{", " + paths[1] if root else ""})'
    return f'''// swift-tools-version:{TOOLS_VERSION}
import PackageDescription

let package = Package(
    name: "{c.pkg}",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "{m}", targets: ["{m}"]),
    ],
    targets: [
        {target},
        {test},
    ]
)
'''


def main():
    defs = lc.load_sections(HERE / "defs", "swift")
    helpers, order = lc.load_helpers(HERE / "helpers.swift")
    count = 0
    for c, name in lc.contexts(defs, sys.argv[1:]):
        c.pkg = f"{c.crate}-with-swift"
        out = lc.package_dir(c.crate, "swift")
        m = module(c)
        L = lang(c)
        lc.write(out / "Package.swift", package_swift(c))
        lc.write(lc.identifier_root(out) / "Package.swift", package_swift(c, "implementations/swift/"))
        lc.write(out / "Sources" / m / f"{c.ty}.swift", source(c, defs[name], helpers, order))
        lc.write(out / "Tests" / f"{m}Tests" / f"{c.ty}Tests.swift", tests(c, defs[name]))
        lc.write(out / "Tests" / f"{m}Tests" / "ReadmeTests.swift", readme_tests(c))
        lc.write(out / "README.md", lc.readme(c, L))
        lc.write(out / "spec" / "index.md", lc.spec(c, L))
        lc.write(out / ".gitignore", ".build/\n.swiftpm/\n/Packages/\nPackage.resolved\n*.xcodeproj\nxcuserdata/\n.DS_Store\n")
        lc.write_ci(out, "swift")
        lc.copy_license(out)
        count += 1
    print(f"generated {count} Swift packages")


if __name__ == "__main__":
    main()
