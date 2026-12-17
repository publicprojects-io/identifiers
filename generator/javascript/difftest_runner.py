"""difftest_langs.py plugin for the JavaScript packages.

run(crates, work, root) writes a throwaway Node.js script that imports every present package's
src/index.js by file URL (test tooling only; the packages themselves share nothing), and returns
the command that runs it. The script reads lines "crate<TAB>input" and writes lines
"Result<TAB>compact", with the escaping of difftest_langs.escape().
"""

import json
from pathlib import Path

RUNNER = r'''import { readFileSync } from "node:fs";

__IMPORTS__

const PACKAGES = new Map([
__ENTRIES__
]);

function escape(s) {
    let out = "";
    for (const ch of s) {
        out += /^[0-9A-Za-z]$/.test(ch) ? ch : `\\u{${ch.codePointAt(0).toString(16)}}`;
    }
    return out;
}

function unescape(s) {
    return s.replace(/\\u\{([0-9a-f]+)\}/g, (_, hex) => String.fromCodePoint(parseInt(hex, 16)));
}

const input = readFileSync(0, "utf8");
const out = [];
for (const line of input.split("\n")) {
    if (line === "") continue;
    const tab = line.indexOf("\t");
    const pkg = PACKAGES.get(line.slice(0, tab));
    const value = unescape(line.slice(tab + 1));
    let result;
    let compact;
    try {
        const r = pkg.validate(value);
        result = r.valid ? "Ok" : r.error;
        compact = pkg.compact(value);
    } catch (e) {
        result = `THREW ${e && e.name}`;
        compact = "";
    }
    out.push(`${result}\t${escape(compact)}\n`);
}
process.stdout.write(out.join(""));
'''


def run(crates, work, root):
    work = Path(work)
    work.mkdir(parents=True, exist_ok=True)
    present = [c for c in crates if (Path(root) / c / "implementations" / "javascript" / "src" / "index.js").exists()]
    imports = "\n".join(
        f"import * as p{n} from {json.dumps((Path(root) / c / 'implementations' / 'javascript' / 'src' / 'index.js').as_uri())};"
        for n, c in enumerate(present))
    entries = "\n".join(f"    [{json.dumps(c)}, p{n}]," for n, c in enumerate(present))
    script = work / "runner.mjs"
    script.write_text(RUNNER.replace("__IMPORTS__", imports).replace("__ENTRIES__", entries), encoding="utf-8")
    return present, ["node", str(script)]
