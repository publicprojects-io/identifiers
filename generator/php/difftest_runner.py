"""PHP plugin for generator/difftest_langs.py: one PHP script, run in a php:8.3-cli container
with ROOT mounted at its own path, that loads every package's src files and answers the line
protocol ("crate<TAB>input" in, "Result<TAB>compact" out, both escaped as \\u{hex} for every
character other than an ASCII letter or digit). Any PHP warning or notice is turned into an
exception and reported as "THREW", so it shows up as a mismatch."""

import os
import shutil
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from lang_common import rs  # noqa: E402

RUNNER = r'''<?php
declare(strict_types=1);

set_error_handler(static function (int $no, string $message, string $file, int $line): bool {
    throw new ErrorException($message, 0, $no, $file, $line);
});

foreach (__FILES__ as $file) {
    require $file;
}

function utf8(int $cp): string
{
    if ($cp < 0x80) {
        return chr($cp);
    }
    if ($cp < 0x800) {
        return chr(0xC0 | ($cp >> 6)) . chr(0x80 | ($cp & 0x3F));
    }
    if ($cp < 0x10000) {
        return chr(0xE0 | ($cp >> 12)) . chr(0x80 | (($cp >> 6) & 0x3F)) . chr(0x80 | ($cp & 0x3F));
    }
    return chr(0xF0 | ($cp >> 18)) . chr(0x80 | (($cp >> 12) & 0x3F)) . chr(0x80 | (($cp >> 6) & 0x3F)) . chr(0x80 | ($cp & 0x3F));
}

function unescape(string $s): string
{
    return (string) preg_replace_callback('/\\\\u\{([0-9a-f]+)\}/', static fn (array $m): string => utf8((int) hexdec($m[1])), $s);
}

function escape(string $s): string
{
    $out = '';
    $n = strlen($s);
    $i = 0;
    while ($i < $n) {
        $b = ord($s[$i]);
        if ($b < 0x80) {
            $out .= ctype_alnum($s[$i]) ? $s[$i] : sprintf('\\u{%x}', $b);
            $i++;
            continue;
        }
        $len = $b >= 0xF0 ? 4 : ($b >= 0xE0 ? 3 : ($b >= 0xC0 ? 2 : 1));
        $valid = true;
        if ($len > 1) {
            if ($i + $len > $n) {
                $valid = false;
            } else {
                for ($k = 1; $k < $len; $k++) {
                    if ((ord($s[$i + $k]) & 0xC0) !== 0x80) {
                        $valid = false;
                        break;
                    }
                }
            }
        }
        if (!$valid) {
            $len = 1;
        }
        $cp = $len === 1 ? $b : $b & (0xFF >> ($len + 1));
        for ($k = 1; $k < $len; $k++) {
            $cp = ($cp << 6) | (ord($s[$i + $k]) & 0x3F);
        }
        $out .= sprintf('\\u{%x}', $cp);
        $i += $len;
    }
    return $out;
}

$classes = __CLASSES__;
$in = fopen('php://stdin', 'rb');
$out = fopen('php://stdout', 'wb');
while (($line = fgets($in)) !== false) {
    $line = rtrim($line, "\n");
    [$crate, $escaped] = explode("\t", $line, 2);
    $input = unescape($escaped);
    try {
        $class = $classes[$crate];
        $error = $class::validate($input);
        $result = $error === null ? 'Ok' : $error->name;
        $compact = $class::compact($input);
    } catch (Throwable $e) {
        $result = 'THREW ' . get_class($e) . ' ' . str_replace(["\t", "\n"], ' ', $e->getMessage());
        $compact = '';
    }
    fwrite($out, $result . "\t" . escape($compact) . "\n");
}
'''


def php_list(items):
    return "[" + ", ".join("'" + i.replace("\\", "\\\\").replace("'", "\\'") + "'" for i in items) + "]"


def run(crates, work, root):
    work = Path(work)
    work.mkdir(parents=True, exist_ok=True)
    present = [c for c in crates if (root / c / "implementations" / "php").exists()]
    files, classes = [], []
    for c in present:
        files += [str(p) for p in sorted((root / c / "implementations" / "php" / "src").glob("*.php"))]
        ty = rs.pascal(c)
        classes.append(f"'{c}' => '\\\\PublicProjects\\\\{ty}\\\\{ty}'")
    script = RUNNER.replace("__FILES__", php_list(files)).replace("__CLASSES__", "[" + ", ".join(classes) + "]")
    (work / "runner.php").write_text(script, encoding="utf-8")
    work_real = work.resolve()
    php_bin = shutil.which("php")
    if php_bin and os.environ.get("PHP_USE_DOCKER") != "1":
        return present, [php_bin, "-d", "memory_limit=-1", "-d", "error_reporting=-1", str(work_real / "runner.php")]
    docker = os.environ.get("DOCKER", "docker")
    image = os.environ.get("PHP_IMAGE", "php:8.3-cli")
    root_real = root.resolve()
    mounts = ["-v", f"{root_real}:{root_real}"]
    if root_real not in work_real.parents and work_real != root_real:
        mounts += ["-v", f"{work_real}:{work_real}"]
    return present, [docker, "run", "--rm", "-i", *mounts, image,
                     "php", "-d", "memory_limit=-1", "-d", "error_reporting=-1", str(work_real / "runner.php")]
