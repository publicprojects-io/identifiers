"""C++ runner for generator/difftest_langs.py (see plugin_runners() there).

One throwaway C++ program includes every generated header (their namespaces keep them apart)
and answers the line protocol: "crate<TAB>input" in, "Result<TAB>compact" out, with every
character other than an ASCII letter or digit written as \\u{hex}. It is built once per run,
with -O1 because it is large.
"""

import os
import subprocess

MAIN = r'''#include <cstdint>
#include <cstdio>
#include <exception>
#include <iostream>
#include <optional>
#include <stdexcept>
#include <string>
#include <string_view>
#include <utility>

__INCLUDES__

namespace {

// Each character other than an ASCII letter or digit as \u{hex} of its code point. The input
// is UTF-8; a byte that does not decode is written as INVALID-UTF8 so that it cannot match.
std::string escape(std::string_view s) {
    std::string out;
    std::size_t i = 0;
    while (i < s.size()) {
        const auto b = static_cast<unsigned char>(s[i]);
        if ((b >= '0' && b <= '9') || (b >= 'a' && b <= 'z') || (b >= 'A' && b <= 'Z')) {
            out.push_back(static_cast<char>(b));
            ++i;
            continue;
        }
        std::uint32_t cp = 0;
        std::size_t n = 0;
        if (b < 0x80) { cp = b; n = 1; }
        else if ((b & 0xE0) == 0xC0) { cp = b & 0x1Fu; n = 2; }
        else if ((b & 0xF0) == 0xE0) { cp = b & 0x0Fu; n = 3; }
        else if ((b & 0xF8) == 0xF0) { cp = b & 0x07u; n = 4; }
        if (n == 0 || i + n > s.size()) {
            out += "INVALID-UTF8";
            ++i;
            continue;
        }
        bool ok = true;
        for (std::size_t k = 1; k < n; ++k) {
            const auto c = static_cast<unsigned char>(s[i + k]);
            if ((c & 0xC0) != 0x80) { ok = false; break; }
            cp = (cp << 6) | (c & 0x3Fu);
        }
        if (!ok) {
            out += "INVALID-UTF8";
            ++i;
            continue;
        }
        char buf[16];
        std::snprintf(buf, sizeof buf, "\\u{%x}", static_cast<unsigned>(cp));
        out += buf;
        i += n;
    }
    return out;
}

void put_utf8(std::string& out, std::uint32_t cp) {
    if (cp < 0x80) {
        out.push_back(static_cast<char>(cp));
    } else if (cp < 0x800) {
        out.push_back(static_cast<char>(0xC0 | (cp >> 6)));
        out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
    } else if (cp < 0x10000) {
        out.push_back(static_cast<char>(0xE0 | (cp >> 12)));
        out.push_back(static_cast<char>(0x80 | ((cp >> 6) & 0x3F)));
        out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
    } else {
        out.push_back(static_cast<char>(0xF0 | (cp >> 18)));
        out.push_back(static_cast<char>(0x80 | ((cp >> 12) & 0x3F)));
        out.push_back(static_cast<char>(0x80 | ((cp >> 6) & 0x3F)));
        out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
    }
}

std::string unescape(std::string_view s) {
    std::string out;
    std::size_t i = 0;
    while (i < s.size()) {
        if (s.substr(i, 3) == "\\u{") {
            const std::size_t end = s.find('}', i);
            put_utf8(out, static_cast<std::uint32_t>(std::stoul(std::string(s.substr(i + 3, end - i - 3)), nullptr, 16)));
            i = end + 1;
        } else {
            out.push_back(s[i]);
            ++i;
        }
    }
    return out;
}

template <typename K>
std::string kind(const std::optional<K>& k) {
    if (!k) {
        return "Ok";
    }
    switch (static_cast<int>(*k)) {
    case 0: return "Characters";
    case 1: return "Length";
    case 2: return "Checksum";
    case 3: return "Date";
    case 4: return "Structure";
    }
    return "UNKNOWN";
}

std::pair<std::string, std::string> run(const std::string& krate, const std::string& input) {
__ARMS__
    throw std::runtime_error("unknown crate " + krate);
}

}  // namespace

int main() {
    std::ios::sync_with_stdio(false);
    std::string line;
    std::string out;
    while (std::getline(std::cin, line)) {
        const std::size_t tab = line.find('\t');
        std::string result, compact;
        try {
            auto r = run(line.substr(0, tab), unescape(std::string_view(line).substr(tab + 1)));
            result = std::move(r.first);
            compact = escape(r.second);
        } catch (const std::exception& e) {
            result = std::string("THREW ") + e.what();
        }
        out += result;
        out += '\t';
        out += compact;
        out += '\n';
        if (out.size() > (1 << 16)) {
            std::cout << out;
            out.clear();
        }
    }
    std::cout << out << std::flush;
}
'''


def run(crates, work, root):
    work.mkdir(parents=True, exist_ok=True)
    present = [c for c in crates if (root / c / "implementations" / "cpp").exists()]
    libs = [(c, c.replace("-", "_")) for c in present]
    includes = "\n".join(f"#include <publicprojects/{lib}.hpp>" for _, lib in libs)
    arms = "\n".join(
        f'    if (krate == "{c}") {{\n        return {{kind(publicprojects::{lib}::validate(input)), publicprojects::{lib}::compact(input)}};\n    }}'
        for c, lib in libs)
    src = work / "runner.cpp"
    src.write_text(MAIN.replace("__INCLUDES__", includes).replace("__ARMS__", arms), encoding="utf-8")
    flags = []
    for c in present:
        flags += ["-I", str(root / c / "implementations" / "cpp" / "include")]
    cxx = os.environ.get("CXX", "c++")
    subprocess.run([cxx, "-std=c++17", "-O1", "-w", *flags, str(src), "-o", str(work / "runner")], check=True)
    return present, [str(work / "runner")]
