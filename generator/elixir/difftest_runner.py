"""difftest_langs.py plugin for the Elixir packages.

run(crates, work, root) compiles every present package's lib file into one ebin directory with
elixirc (the module names are unique), writes an Elixir script that answers the line protocol
("crate<TAB>input" in, "Result<TAB>compact" out, both escaped as \\u{hex} for every character
other than an ASCII letter or digit), and returns the command that runs it.
"""

import shutil
import subprocess

RUNNER = r'''
defmodule DifftestRunner do
  @modules %{
__MODULES__
  }

  @kinds %{characters: "Characters", length: "Length", checksum: "Checksum", date: "Date", structure: "Structure"}

  def unescape(s), do: unescape(s, [])

  defp unescape(<<"\\u{", rest::binary>>, acc) do
    [hex, rest] = :binary.split(rest, "}")
    cp = String.to_integer(hex, 16)
    # A lone surrogate cannot be UTF-8; write U+FFFD as the other runners do.
    ch = if cp in 0xD800..0xDFFF, do: <<0xFFFD::utf8>>, else: <<cp::utf8>>
    unescape(rest, [acc, ch])
  end

  defp unescape(<<b, rest::binary>>, acc), do: unescape(rest, [acc, b])
  defp unescape(<<>>, acc), do: IO.iodata_to_binary(acc)

  def escape(s), do: escape(s, [])

  defp escape(<<c::utf8, rest::binary>>, acc) when c in ?0..?9 or c in ?a..?z or c in ?A..?Z,
    do: escape(rest, [acc, c])

  defp escape(<<c::utf8, rest::binary>>, acc),
    do: escape(rest, [acc, "\\u{", Integer.to_string(c, 16) |> String.downcase(), "}"])

  defp escape(<<b, rest::binary>>, acc),
    do: escape(rest, [acc, "\\u{", Integer.to_string(b, 16) |> String.downcase(), "}"])

  defp escape(<<>>, acc), do: acc

  def answer(line) do
    [krate, input] = :binary.split(String.trim_trailing(line, "\n"), "\t")
    input = unescape(input)
    mod = Map.fetch!(@modules, krate)

    try do
      result =
        case mod.validate(input) do
          :ok -> "Ok"
          {:error, kind} -> Map.fetch!(@kinds, kind)
        end

      [result, "\t", escape(mod.compact(input)), "\n"]
    rescue
      e -> ["RAISED ", inspect(e.__struct__), "\t\n"]
    end
  end

  def main do
    :stdio
    |> IO.binstream(:line)
    |> Stream.map(&answer/1)
    |> Stream.chunk_every(2000)
    |> Enum.each(&IO.binwrite(:stdio, &1))
  end
end

DifftestRunner.main()
'''


def run(crates, work, root):
    work.mkdir(parents=True, exist_ok=True)
    present = [c for c in crates if (root / c / "implementations" / "elixir").exists()]
    ebin = work / "ebin"
    shutil.rmtree(ebin, ignore_errors=True)
    ebin.mkdir()
    sources = [str(root / c / "implementations" / "elixir" / "lib" / f"{c.replace('-', '_')}.ex") for c in present]
    subprocess.run(["elixirc", "--ignore-module-conflict", "-o", str(ebin), *sources], check=True,
                   stdout=subprocess.DEVNULL)
    mods = []
    for c in present:
        ty = "".join(w.capitalize() for w in c.split("-"))
        mods.append(f'    "{c}" => PublicProjects.{ty}')
    script = work / "runner.exs"
    script.write_text(RUNNER.replace("__MODULES__", ",\n".join(mods)), encoding="utf-8")
    return present, ["elixir", "-pa", str(ebin), str(script)]
