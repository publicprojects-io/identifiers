"""Swift plugin for difftest_langs.py: one SwiftPM executable that depends on every generated
Swift package by local path, built once per run in release mode. It reads "crate<TAB>input" lines
and writes "Result<TAB>compact" lines, escaped as difftest_langs.escape() does."""

import subprocess

MAIN = r'''#if canImport(Glibc)
import Glibc
#elseif canImport(Darwin)
import Darwin
#endif
__IMPORTS__

func escape(_ s: String) -> String {
    var out = ""
    for scalar in s.unicodeScalars {
        let v = scalar.value
        if (v >= 48 && v <= 57) || (v >= 65 && v <= 90) || (v >= 97 && v <= 122) {
            out.unicodeScalars.append(scalar)
        } else {
            out += "\\u{" + String(v, radix: 16) + "}"
        }
    }
    return out
}

func unescape(_ s: Substring) -> String {
    var out = String.UnicodeScalarView()
    let scalars = Array(s.unicodeScalars)
    var i = 0
    while i < scalars.count {
        if scalars[i] == "\\", i + 2 < scalars.count, scalars[i + 1] == "u", scalars[i + 2] == "{" {
            var j = i + 3
            var v: UInt32 = 0
            while scalars[j] != "}" {
                v = v * 16 + UInt32(String(scalars[j]), radix: 16)!
                j += 1
            }
            out.append(Unicode.Scalar(v)!)
            i = j + 1
        } else {
            out.append(scalars[i])
            i += 1
        }
    }
    return String(out)
}

func run(_ krate: Substring, _ input: String) -> (String, String) {
    switch krate {
__ARMS__
    default:
        fatalError("unknown crate \(krate)")
    }
}

var out = ""
while let line = readLine(strippingNewline: true) {
    let tab = line.firstIndex(of: "\t")!
    let (result, compact) = run(line[..<tab], unescape(line[line.index(after: tab)...]))
    out += result + "\t" + escape(compact) + "\n"
    if out.utf8.count > 1 << 16 {
        fputs(out, stdout)
        out = ""
    }
}
fputs(out, stdout)
fflush(stdout)
'''


def pascal(crate):
    # The generators' type name (generate.py is importable: difftest_langs.py put it on the path).
    import generate
    return generate.pascal(crate)


def run(crates, work, root):
    present = [c for c in crates if (root / c / "implementations" / "swift").exists()]
    (work / "Sources" / "Runner").mkdir(parents=True, exist_ok=True)
    # SwiftPM names a path dependency after its last path component, and every package is in a
    # directory named "swift"; link each one in under a unique name, <crate>-swift.
    links = work / "packages"
    links.mkdir(exist_ok=True)
    for c in present:
        link = links / f"{c}-swift"
        if not link.is_symlink():
            link.symlink_to(root / c / "implementations" / "swift", target_is_directory=True)
    deps = "\n".join(f'        .package(path: "{links}/{c}-swift"),' for c in present)
    products = "\n".join(
        f'            .product(name: "PublicProjects{pascal(c)}", package: "{c}-swift"),' for c in present)
    (work / "Package.swift").write_text(f'''// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Runner",
    platforms: [.macOS(.v10_15)],
    dependencies: [
{deps}
    ],
    targets: [
        .executableTarget(name: "Runner", dependencies: [
{products}
        ]),
    ]
)
''', encoding="utf-8")
    imports = "\n".join(f"import PublicProjects{pascal(c)}" for c in present)
    arms = "\n".join(
        f'    case "{c}":\n        return (PublicProjects{pascal(c)}.{pascal(c)}.validate(input)?.rawValue ?? "Ok", '
        f'PublicProjects{pascal(c)}.{pascal(c)}.compact(input))' for c in present)
    (work / "Sources" / "Runner" / "main.swift").write_text(
        MAIN.replace("__IMPORTS__", imports).replace("__ARMS__", arms), encoding="utf-8")
    try:
        subprocess.run(["swift", "build", "-c", "release", "-q"], cwd=work, check=True, stderr=subprocess.PIPE)
        return present, [str(work / ".build" / "release" / "Runner")]
    except subprocess.CalledProcessError:
        mod_dir = work / "modules"
        cache_dir = work / "module-cache"
        mod_dir.mkdir(parents=True, exist_ok=True)
        cache_dir.mkdir(parents=True, exist_ok=True)
        objs = []
        for c in present:
            p = pascal(c)
            m = f"PublicProjects{p}"
            src = root / c / "implementations" / "swift" / "Sources" / m / f"{p}.swift"
            obj = mod_dir / f"{m}.o"
            subprocess.run([
                "swiftc", "-O", "-warnings-as-errors", "-parse-as-library", "-emit-module", "-emit-object",
                "-module-name", m, "-emit-module-path", str(mod_dir / f"{m}.swiftmodule"),
                "-module-cache-path", str(cache_dir), "-o", str(obj), str(src),
            ], check=True)
            objs.append(str(obj))
        runner = work / "Runner"
        subprocess.run([
            "swiftc", "-O", "-I", str(mod_dir), "-module-cache-path", str(cache_dir),
            str(work / "Sources" / "Runner" / "main.swift"), *objs, "-o", str(runner),
        ], check=True)
        return present, [str(runner)]
