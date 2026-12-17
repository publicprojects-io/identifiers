"""difftest_langs.py plugin for the C packages.

Builds one throwaway C program that compiles in the source of every present package (the
packages' public symbols all carry their own prefix, so they link together) and answers the line
protocol of difftest_langs.plugin_runners(): "crate<TAB>input" in, "Result<TAB>compact" out, both
strings written with every character other than an ASCII letter or digit as \\u{hex}.
"""

import subprocess

MAIN = r'''#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

__INCLUDES__

static const char *const NAMES[] = {"Ok", "Characters", "Length", "Checksum", "Date", "Structure"};

static const char *name_of(int result) {
    return result >= 0 && result < 6 ? NAMES[result] : "UNKNOWN";
}

/* Decodes \u{hex} escapes into UTF-8, in place; returns the decoded length (NULs included). */
static size_t unescape(char *s) {
    char *start = s;
    char *out = s;
    while (*s) {
        if (s[0] == '\\' && s[1] == 'u' && s[2] == '{') {
            char *end;
            unsigned long cp = strtoul(s + 3, &end, 16);
            s = end + 1;
            if (cp < 0x80) {
                *out++ = (char)cp;
            } else if (cp < 0x800) {
                *out++ = (char)(0xC0 | (cp >> 6));
                *out++ = (char)(0x80 | (cp & 0x3F));
            } else if (cp < 0x10000) {
                *out++ = (char)(0xE0 | (cp >> 12));
                *out++ = (char)(0x80 | ((cp >> 6) & 0x3F));
                *out++ = (char)(0x80 | (cp & 0x3F));
            } else {
                *out++ = (char)(0xF0 | (cp >> 18));
                *out++ = (char)(0x80 | ((cp >> 12) & 0x3F));
                *out++ = (char)(0x80 | ((cp >> 6) & 0x3F));
                *out++ = (char)(0x80 | (cp & 0x3F));
            }
        } else {
            *out++ = *s++;
        }
    }
    *out = '\0';
    return (size_t)(out - start);
}

/* Writes s escaped: ASCII letters and digits as is, every other code point as \u{hex}. */
static void escape(FILE *f, const char *s, size_t n) {
    size_t i = 0;
    while (i < n) {
        unsigned char b = (unsigned char)s[i];
        if ((b >= '0' && b <= '9') || (b >= 'a' && b <= 'z') || (b >= 'A' && b <= 'Z')) {
            fputc(b, f);
            i++;
            continue;
        }
        unsigned long cp = b;
        size_t len = 1;
        if (b >= 0xF0) { cp = b & 0x07; len = 4; }
        else if (b >= 0xE0) { cp = b & 0x0F; len = 3; }
        else if (b >= 0xC0) { cp = b & 0x1F; len = 2; }
        for (size_t k = 1; k < len && i + k < n; k++) {
            cp = (cp << 6) | ((unsigned char)s[i + k] & 0x3F);
        }
        fprintf(f, "\\u{%lx}", cp);
        i += len;
    }
}

static char line[1 << 20];
static char compact[1 << 20];

int main(void) {
    while (fgets(line, sizeof line, stdin)) {
        size_t len = strlen(line);
        if (len && line[len - 1] == '\n') {
            line[--len] = '\0';
        }
        char *tab = strchr(line, '\t');
        *tab = '\0';
        const char *krate = line;
        char *input = tab + 1;
        size_t length = unescape(input);
        int result = -1;
        size_t n = 0;
        if (0) {
        }
__ARMS__
        else {
            fprintf(stderr, "unknown crate %s\n", krate);
            return 1;
        }
        fputs(name_of(result), stdout);
        fputc('\t', stdout);
        escape(stdout, compact, n < sizeof compact ? n : sizeof compact - 1);
        fputc('\n', stdout);
    }
    return 0;
}
'''


def run(crates, work, root):
    work.mkdir(parents=True, exist_ok=True)
    present = [c for c in crates if (root / c / "implementations" / "c").exists()]
    includes, arms, sources, flags = [], [], [], []
    for c in present:
        lib = c.replace("-", "_")
        pkg = root / c / "implementations" / "c"
        includes.append(f'#include "{pkg}/include/{lib}.h"')
        arms.append(f'        else if (strcmp(krate, "{c}") == 0) {{\n'
                    f'            result = (int){lib}_validate_n(input, length);\n'
                    f'            n = {lib}_compact_n(input, length, compact, sizeof compact);\n'
                    f'        }}')
        sources.append(str(pkg / "src" / f"{lib}.c"))
        flags.append(f"-I{pkg}/include")
    main = work / "runner.c"
    main.write_text(MAIN.replace("__INCLUDES__", "\n".join(includes)).replace("__ARMS__", "\n".join(arms)),
                    encoding="utf-8")
    exe = work / "runner"
    subprocess.run(["cc", "-std=c11", "-O2", "-w", *flags, "-o", str(exe), str(main), *sources], check=True)
    return present, [str(exe)]
