#!/usr/bin/env python3
"""Self-tests for generator/, metadata invariants, generated docs, and solution files.

Run from workspace root:
    PYTHONDONTWRITEBYTECODE=1 python3 -I -B generator/test_generators.py
"""

import json
import os
import re
import subprocess
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
sys.path.insert(0, str(HERE))
import generate as rs  # noqa: E402
import lang_common as lc  # noqa: E402


class GeneratorTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.info = rs.load_metadata()
        cls.status = rs.load_status()
        cls.formats = rs.load_formats()
        cls.defs = rs.load_defs()
        cls.vectors = rs.load_vectors()
        cls.helpers, cls.order = rs.load_helpers()
        cls.contexts = {}
        for slug in sorted(cls.info):
            crate = rs.NAME_OVERRIDES.get(slug, slug)
            tsv = cls.status.get(slug, [slug, "", ""])[2]
            vec = cls.vectors.get(tsv, []) if tsv.startswith("validate") else []
            cls.contexts[slug] = rs.Ctx(
                slug,
                crate,
                cls.defs[slug],
                dict(cls.info[slug], slug=slug),
                cls.formats.get(rs.pascal(slug)),
                vec,
                cls.helpers,
                cls.order,
            )

    def test_compact_py_matches_rust_whitespace_and_schemes(self):
        # ASCII separators \x1c..\x1f are NOT Unicode White_Space in Rust's str::trim.
        self.assertEqual(rs.compact_py("costa-rica-cedula-de-identidad", "\x1c1-613-584"), "\x1c1613584")
        self.assertEqual(rs.compact_py("costa-rica-cedula-de-identidad", "1-613-584\x1f"), "1613584\x1f")
        # All 25 Unicode White_Space characters are trimmed for Costa Rica's dashed layout.
        for ch in rs.RUST_WHITESPACE:
            self.assertEqual(
                rs.compact_py("costa-rica-cedula-de-identidad", f"{ch}1-613-584{ch}"),
                "106130584",
                f"failed to trim U+{ord(ch):04X}",
            )
        self.assertEqual(rs.compact_py("hong-kong-identity-card", "A123456(3)"), "A1234563")
        self.assertEqual(rs.compact_py("sverige-personnummer", "900101+0007"), "9001010007")
        self.assertEqual(rs.compact_py("suomi-henkilotunnus", "131052 -308T"), "131052-308T")
        self.assertEqual(rs.compact_py("italia-codice-fiscale", "RSS MRA 62B25 E205I"), "RSSMRA62B25E205I")
        self.assertEqual(
            rs.compact_py("mexico-clave-unica-de-registro-de-poblacion", "A-B"),
            "A-B",
        )
        self.assertEqual(rs.compact_py("zhongguo-jumin-shenfenzheng-haoma", "11 22"), "11 22")

    def test_strip_comments_handles_line_block_and_literals(self):
        src = (
            "// /* this must not start a block comment\n"
            "check_digits(s, 9);\n"
            "/* block // comment\n"
            "   should be stripped(1) */\n"
            'const char *x = "// not a comment /* still literal";\n'
            "char q = '/';\n"
            "number(s);\n"
        )
        stripped = lc.strip_comments(src)
        self.assertIn("check_digits(s, 9);", stripped)
        self.assertIn('"// not a comment /* still literal"', stripped)
        self.assertIn("number(s);", stripped)
        self.assertNotIn("should be stripped(1)", stripped)

    def test_json_str_escapes_controls_and_surrogates(self):
        out = lc.json_str('a\nb\rc\td"\\𝟘')
        self.assertEqual(out, '"a\\nb\\rc\\td\\"\\\\\\ud835\\udfd8"')
        self.assertNotIn("\\u000a", out)
        self.assertNotIn("\\u000d", out)

    def test_all_115_identifiers_cover_ok_and_every_reachable_error_kind(self):
        self.assertEqual(len(self.contexts), 115)
        for slug, c in self.contexts.items():
            self.assertIsNotNone(c.example, slug)
            self.assertEqual(dict(c.examples).get(c.example), "Ok", slug)
            tested_errors = {kind for _, kind in c.examples if kind != "Ok"}
            missing = [err for err in c.errors if err not in tested_errors]
            self.assertEqual(missing, [], f"{slug} missing worked vectors for {missing}")

    def test_tsv_prose_examples_are_valid(self):
        for slug, row in self.info.items():
            m = re.search(r"Example:\s*([A-Za-z0-9./ -]+?)\.", row["description"])
            if m:
                example = m.group(1)
                c = self.contexts[slug]
                results = dict(c.examples)
                self.assertEqual(
                    results.get(example),
                    "Ok",
                    f"{slug} TSV Example {example!r} is not marked Ok in worked examples",
                )

    def test_no_rust_intradoc_links_in_generated_markdown_or_specs(self):
        broken = re.compile(r"\[`[^`]+`\](?!\()")
        self.assertIsNone(broken.search((ROOT / "README.md").read_text(encoding="utf-8")))
        for c in self.contexts.values():
            for pkg in sorted((rs.identifier_dir(c.crate) / "implementations").glob("*")):
                for rel in ("README.md", "spec/index.md"):
                    p = pkg / rel
                    if p.exists():
                        self.assertIsNone(broken.search(p.read_text(encoding="utf-8")), str(p))
            spec_dir = lc.package_dir(c.crate, "specifications")
            for ext in ("*.md", "*.json"):
                for p in spec_dir.rglob(ext):
                    self.assertIsNone(broken.search(p.read_text(encoding="utf-8")), str(p))

    def test_cli_filters_support_slugs_and_crate_overrides(self):
        c_defs = lc.load_sections(None, "c")
        nhs = [c.crate for c, _ in lc.contexts(c_defs, ["england-national-health-service-number", "ukrayina-rnokpp"])]
        self.assertEqual(sorted(nhs), ["england-national-health-service-number", "ukrayina-rnokpp"])
        env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
        r_rust = subprocess.run(
            ["python3", "-I", "-B", str(HERE / "generate.py"), "england-national-health-service-number",
             "cymru-rhif-y-gwasanaeth-iechyd-gwladol", "united-kingdom-national-health-service-number",
             "tuaisceart-eireann-health-and-care-number"],
            cwd=ROOT,
            env=env,
            capture_output=True,
            text=True,
            check=True,
        )
        self.assertIn("generated 4 crates", r_rust.stdout)
        r_ts = subprocess.run(
            ["python3", "-I", "-B", str(HERE / "ts" / "generate_ts.py"), "ukrayina-rnokpp"],
            cwd=ROOT,
            env=env,
            capture_output=True,
            text=True,
            check=True,
        )
        self.assertIn("generated 1 TypeScript packages", r_ts.stdout)

    def test_csharp_uses_sln_not_slnx(self):
        slnx_files = list(ROOT.rglob("*.slnx"))
        self.assertEqual(slnx_files, [], f"stale .slnx files found: {slnx_files}")
        for c in self.contexts.values():
            cs_dir = lc.package_dir(c.crate, "csharp")
            pkg = f"PublicProjects.{c.ty}"
            sln_path = cs_dir / f"{pkg}.sln"
            self.assertTrue(sln_path.is_file(), f"missing {sln_path}")
            content = sln_path.read_text(encoding="utf-8")
            self.assertIn(f"src\\{pkg}\\{pkg}.csproj", content)
            self.assertIn(f"tests\\{pkg}.Tests\\{pkg}.Tests.csproj", content)

    def test_uses_pnpm_not_npm(self):
        npm_cmd = re.compile(r"\bnpm\s+(?:install|test|run)\b")
        check_sh = (HERE / "javascript" / "check.sh").read_text(encoding="utf-8")
        self.assertIn("pnpm add", check_sh)
        self.assertIsNone(npm_cmd.search(check_sh))
        for c in self.contexts.values():
            ts_dir = lc.package_dir(c.crate, "typescript")
            js_dir = lc.package_dir(c.crate, "javascript")
            ts_pkg = (ts_dir / "package.json").read_text(encoding="utf-8")
            ts_readme = (ts_dir / "README.md").read_text(encoding="utf-8")
            ts_ignore = (ts_dir / ".gitignore").read_text(encoding="utf-8")
            js_readme = (js_dir / "README.md").read_text(encoding="utf-8")
            js_ignore = (js_dir / ".gitignore").read_text(encoding="utf-8")
            self.assertIn("pnpm run typecheck && pnpm test && pnpm run build", ts_pkg)
            self.assertIn("pnpm run check", ts_pkg)
            self.assertIn("pnpm add ", ts_readme)
            self.assertIn("pnpm install", ts_readme)
            self.assertIn("/pnpm-lock.yaml", ts_ignore)
            self.assertIn("pnpm add ", js_readme)
            self.assertIn("pnpm test", js_readme)
            self.assertIn("/pnpm-lock.yaml", js_ignore)
            for txt in (ts_pkg, ts_readme, js_readme):
                self.assertIsNone(npm_cmd.search(txt), f"unexpected npm command in {c.crate}")

    def test_every_identifier_directory_has_its_inputs(self):
        dirs = rs.identifier_dirs()
        self.assertEqual(len(dirs), 115)
        for d in dirs:
            data = rs.tomllib.loads((d / "identifier.toml").read_text(encoding="utf-8"))
            self.assertEqual(d.name, data["crate"], str(d))
            self.assertTrue(data.get("owner_team", "").startswith("publicprojects-io/"), str(d))
            for name in list(rs.DEF_FILE.values()) + ["algorithm.md"]:
                self.assertTrue((d / "defs" / name).is_file(), f"missing {d.name}/defs/{name}")

    def test_scheme_tests_ported_across_defs(self):
        rust_with_tests = set()
        for path in rs.def_files("rust.rs"):
            txt = path.read_text(encoding="utf-8")
            for sec in re.split(r"(?=^// ==== )", txt, flags=re.M):
                if sec.startswith("// ==== ") and "\n// TESTS\n" in sec:
                    rust_with_tests.add(sec.splitlines()[0].split()[2])
        self.assertEqual(len(rust_with_tests), 115)
        targets = [
            ("c", "c", "//"),
            ("cpp", "cpp", "//"),
            ("go", "go", "//"),
            ("ruby", "rb", "#"),
            ("zig", "zig", "//"),
            ("csharp", "cs", "//"),
            ("java", "java", "//"),
            ("kotlin", "kt", "//"),
            ("php", "php", "//"),
            ("python", "py", "#"),
            ("elixir", "ex", "#"),
            ("swift", "swift", "//"),
            ("ts", "ts", "//"),
            ("javascript", "js", "//"),
        ]
        for lang, ext, comment in targets:
            found = set()
            for path in rs.def_files(rs.DEF_FILE[ext]):
                txt = path.read_text(encoding="utf-8")
                for sec in re.split(rf"(?=^{re.escape(comment)} ==== )", txt, flags=re.M):
                    if sec.startswith(f"{comment} ==== ") and f"\n{comment} TESTS\n" in sec:
                        found.add(sec.splitlines()[0].split()[2])
            self.assertEqual(found & rust_with_tests, rust_with_tests, f"{lang} missing TESTS for {sorted(rust_with_tests - found)}")

    def test_orchestration_scripts_exist_and_parse(self):
        for name in ("regenerate_all.sh", "check_all.sh", "sync-langs-to-monorepo.sh"):
            script = HERE / name
            self.assertTrue(script.is_file(), f"missing {script}")
            self.assertTrue(os.access(script, os.X_OK), f"not executable: {script}")
            res = subprocess.run(["sh", "-n", str(script)], capture_output=True, text=True)
            self.assertEqual(res.returncode, 0, f"syntax error in {name}: {res.stderr}")

    def test_monorepo_readme_generation(self):
        import generate_readmes as gr
        ctxs = gr.load_contexts()
        md = gr.monorepo_readme(ctxs)
        self.assertIn("# Public Projects", md)
        self.assertIn("115 national personal identifiers", md)
        self.assertIn("15 programming languages", md)
        self.assertIn("1,725", md)
        self.assertIn("1,840", md)
        self.assertNotIn("[`luhn_check_passes`]", md)
        for suffix, _, _, _, _ in gr.LANG_META:
            self.assertIn(f"<identifier>/implementations/{suffix}/", md)
        self.assertIn("<identifier>/specifications/", md)
        for c in ctxs:
            self.assertIn(f"({c.crate}/specifications/spec/index.md)", md)
            self.assertIn(f"({c.crate}/implementations/zig/)", md)

    def test_agents_md_and_ci_workflows(self):
        agents = ROOT / "AGENTS.md"
        root_ci = ROOT / ".github" / "workflows" / "ci.yml"
        self.assertTrue(agents.is_file(), "missing root AGENTS.md")
        self.assertTrue(root_ci.is_file(), "missing root .github/workflows/ci.yml")
        self.assertIn("pnpm", agents.read_text(encoding="utf-8"))
        npm_cmd = re.compile(r"\bnpm\s+(?:install|test|run)\b")
        for c in self.contexts.values():
            workflows = rs.identifier_dir(c.crate) / ".github" / "workflows"
            for suffix, _, _ in lc.LANGUAGES:
                wf = workflows / f"{suffix}.yml"
                self.assertTrue(wf.is_file(), f"missing {wf}")
                txt = wf.read_text(encoding="utf-8")
                self.assertIn(f"name: {suffix}", txt)
                self.assertIn(f'paths: ["implementations/{suffix}/**"', txt)
                self.assertIn(f"working-directory: implementations/{suffix}", txt)
                self.assertIn("steps:", txt)
                self.assertIsNone(npm_cmd.search(txt), f"unexpected npm in {wf}")
                self.assertFalse((lc.package_dir(c.crate, suffix) / ".github").exists(), f"stale workflow in {suffix}")
            spec_wf = workflows / "specifications.yml"
            self.assertTrue(spec_wf.is_file(), f"missing {spec_wf}")
            self.assertIn("working-directory: specifications", spec_wf.read_text(encoding="utf-8"))

    def test_licenses_cc_by_sa_4_0(self):
        self.assertIn("CC-BY-SA-4.0", rs.LICENSE)
        self.assertNotIn("CC-BY-NC-SA-4.0", rs.LICENSE)
        self.assertTrue((ROOT / "LICENSES" / "cc-by-sa-4.0" / "index.md").is_file())
        self.assertFalse((ROOT / "LICENSES" / "cc-by-nc-sa-4.0").exists())
        for c in self.contexts.values():
            for suffix, _, _ in lc.LANGUAGES:
                pkg = lc.package_dir(c.crate, suffix)
                self.assertTrue((pkg / "LICENSES" / "cc-by-sa-4.0" / "index.md").is_file(), f"missing {pkg}/LICENSES/cc-by-sa-4.0")
                self.assertFalse((pkg / "LICENSES" / "cc-by-nc-sa-4.0").exists(), f"stale {pkg}/LICENSES/cc-by-nc-sa-4.0")
            spec_pkg = lc.package_dir(c.crate, "specifications")
            self.assertTrue((rs.identifier_dir(c.crate) / "LICENSES" / "cc-by-sa-4.0" / "index.md").is_file())
            self.assertTrue((spec_pkg / "LICENSES" / "cc-by-sa-4.0" / "index.md").is_file())
            self.assertFalse((spec_pkg / "LICENSES" / "cc-by-nc-sa-4.0").exists())


if __name__ == "__main__":
    unittest.main(verbosity=2)
