"""difftest_langs.py plugin for the Ruby gems.

run(crates, work, root) writes one throwaway Ruby program that puts every generated gem's lib
directory on the load path, requires each gem (each defines its own module, PublicProjects::<Ty>,
so they coexist in one process), and answers difftest_langs.py's line protocol: it reads
"crate<TAB>input" and writes "Result<TAB>compact", where Result is "Ok" or the Rust Error variant
name (the kind symbol capitalized), and both strings use the protocol's escaping. Test tooling
only.
"""

import re
import shutil
from pathlib import Path

RUNNER = r'''# frozen_string_literal: true

PACKAGES = {
__PACKAGES__
}.freeze

PACKAGES.each_value { |lib, _, _| $LOAD_PATH.unshift(lib) }
MODULES = PACKAGES.transform_values do |_, path, name|
  require path
  PublicProjects.const_get(name)
end

def escape(s)
  s.each_char.map { |ch| ch.match?(/\A[A-Za-z0-9]\z/) ? ch : format("\\u{%x}", ch.ord) }.join
end

def unescape(s)
  s.gsub(/\\u\{(\h+)\}/) { Regexp.last_match(1).hex.chr(Encoding::UTF_8) }
end

out = []
$stdin.binmode.read.force_encoding(Encoding::UTF_8).each_line(chomp: true) do |line|
  krate, raw = line.split("\t", 2)
  value = unescape(raw || "")
  mod = MODULES.fetch(krate)
  begin
    kind = mod.validate(value)
    result = kind.nil? ? "Ok" : kind.to_s.capitalize
    compact = mod.compact(value)
  rescue StandardError => e
    result = "THREW #{e.class}"
    compact = ""
  end
  out << "#{result}\t#{escape(compact)}\n"
end
$stdout.binmode.write(out.join)
'''


def run(crates, work, root):
    work = Path(work)
    work.mkdir(parents=True, exist_ok=True)
    present, rows = [], []
    for c in crates:
        pkg = Path(root) / c / "implementations" / "ruby"
        libs = sorted((pkg / "lib" / "publicprojects").glob("*.rb")) if pkg.exists() else []
        if not libs:
            continue
        lib = libs[0]
        name = re.search(r"^  module (\w+)$", lib.read_text(encoding="utf-8"), flags=re.M).group(1)
        present.append(c)
        rows.append(f'  "{c}" => ["{pkg / "lib"}", "publicprojects/{lib.stem}", :{name}]')
    program = work / "runner.rb"
    program.write_text(RUNNER.replace("__PACKAGES__", ",\n".join(rows)), encoding="utf-8")
    return present, [shutil.which("ruby") or "ruby", "--disable-gems", str(program)]
