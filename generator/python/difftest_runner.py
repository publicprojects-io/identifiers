"""difftest_langs.py plugin for the Python packages.

run(crates, work, root) writes one throwaway Python program that imports every generated package
from its src directory (each has a unique module name, publicprojects_<lib>, so they coexist in
one process) and answers difftest_langs.py's line protocol: it reads "crate<TAB>input" and
writes "Result<TAB>compact", where Result is "Ok" or the Rust Error variant name (the
ErrorKind member's value), and both strings use the protocol's escaping. Test tooling only.
"""

import sys
from pathlib import Path

RUNNER = r'''import importlib
import sys

PACKAGES = __PACKAGES__

for src in PACKAGES.values():
    sys.path.insert(0, src[0])
MODULES = {crate: importlib.import_module(name) for crate, (_, name) in PACKAGES.items()}


def escape(s):
    return "".join(ch if ch.isascii() and ch.isalnum() else "\\u{%x}" % ord(ch) for ch in s)


def unescape(s):
    out = []
    i = 0
    while i < len(s):
        if s.startswith("\\u{", i):
            end = s.index("}", i)
            out.append(chr(int(s[i + 3 : end], 16)))
            i = end + 1
        else:
            out.append(s[i])
            i += 1
    return "".join(out)


def main():
    out = []
    for line in sys.stdin.buffer.read().decode("utf-8").splitlines():
        krate, _, raw = line.partition("\t")
        value = unescape(raw)
        module = MODULES[krate]
        try:
            kind = module.validate(value)
            result = "Ok" if kind is None else kind.value
            compact = module.compact(value)
        except Exception as e:  # reported as a mismatch
            result, compact = "THREW " + type(e).__name__, ""
        out.append(result + "\t" + escape(compact) + "\n")
    sys.stdout.buffer.write("".join(out).encode("utf-8"))


main()
'''


def run(crates, work, root):
    work = Path(work)
    work.mkdir(parents=True, exist_ok=True)
    present, packages = [], {}
    for c in crates:
        pkg = Path(root) / c / "implementations" / "python"
        if pkg.exists():
            present.append(c)
            packages[c] = (str(pkg / "src"), "publicprojects_" + c.replace("-", "_"))
    program = work / "runner.py"
    program.write_text(RUNNER.replace("__PACKAGES__", repr(packages)), encoding="utf-8")
    return present, [sys.executable, "-I", "-B", str(program)]
