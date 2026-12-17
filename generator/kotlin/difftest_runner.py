"""difftest_langs.py plugin for the Kotlin packages.

kotlinc is not assumed to be installed, so the runner is a throwaway Maven project in the work
directory whose Kotlin source roots are every package's src/main/kotlin plus the runner itself.
The packages are in distinct Kotlin packages, so they compile together. It is built once and run
with `java -cp classes:kotlin-stdlib.jar RunnerKt` (test tooling only; the packages share nothing).
"""

import os
import shutil
import subprocess
from pathlib import Path

KOTLIN = "2.2.20"

RUNNER = r'''import java.io.BufferedReader
import java.io.InputStreamReader
import java.io.PrintWriter
import java.io.BufferedWriter
import java.io.OutputStreamWriter

fun escape(s: String): String {
    val sb = StringBuilder()
    s.codePoints().forEach { cp ->
        if (cp < 128 && Character.isLetterOrDigit(cp)) sb.appendCodePoint(cp) else sb.append("\\u{").append(Integer.toHexString(cp)).append('}')
    }
    return sb.toString()
}

fun unescape(s: String): String {
    val sb = StringBuilder()
    var i = 0
    while (i < s.length) {
        if (s.startsWith("\\u{", i)) {
            val end = s.indexOf('}', i)
            sb.appendCodePoint(Integer.parseInt(s.substring(i + 3, end), 16))
            i = end + 1
        } else {
            sb.append(s[i])
            i++
        }
    }
    return sb.toString()
}

fun kind(k: Enum<*>?): String = if (k == null) "Ok" else k.name[0] + k.name.substring(1).lowercase()

fun run(krate: String, input: String): Pair<String, String> = when (krate) {
__ARMS__
    else -> throw IllegalStateException(krate)
}

fun main() {
    val input = BufferedReader(InputStreamReader(System.`in`, Charsets.UTF_8))
    val out = PrintWriter(BufferedWriter(OutputStreamWriter(System.out, Charsets.UTF_8)))
    while (true) {
        val line = input.readLine() ?: break
        val tab = line.indexOf('\t')
        val (result, compact) = try {
            run(line.substring(0, tab), unescape(line.substring(tab + 1)))
        } catch (e: RuntimeException) {
            "THREW " + e.javaClass.simpleName to ""
        }
        out.print(result)
        out.print('\t')
        out.print(escape(compact))
        out.print('\n')
    }
    out.flush()
}
'''

POM = '''<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0">
  <modelVersion>4.0.0</modelVersion>
  <groupId>io.publicprojects</groupId>
  <artifactId>difftest-kotlin-runner</artifactId>
  <version>0</version>
  <properties>
    <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
  </properties>
  <dependencies>
    <dependency>
      <groupId>org.jetbrains.kotlin</groupId>
      <artifactId>kotlin-stdlib</artifactId>
      <version>__KOTLIN__</version>
    </dependency>
  </dependencies>
  <build>
    <plugins>
      <plugin>
        <groupId>org.jetbrains.kotlin</groupId>
        <artifactId>kotlin-maven-plugin</artifactId>
        <version>__KOTLIN__</version>
        <configuration>
          <jvmTarget>17</jvmTarget>
          <sourceDirs>
__DIRS__
          </sourceDirs>
        </configuration>
        <executions>
          <execution>
            <id>compile</id>
            <goals><goal>compile</goal></goals>
          </execution>
        </executions>
      </plugin>
      <plugin>
        <groupId>org.apache.maven.plugins</groupId>
        <artifactId>maven-compiler-plugin</artifactId>
        <version>3.13.0</version>
      </plugin>
      <plugin>
        <groupId>org.apache.maven.plugins</groupId>
        <artifactId>maven-resources-plugin</artifactId>
        <version>3.3.1</version>
      </plugin>
    </plugins>
  </build>
</project>
'''


def pascal(crate):
    return "".join(part[:1].upper() + part[1:] for part in crate.split("-"))


def run(crates, work, root):
    work = Path(work)
    (work / "src").mkdir(parents=True, exist_ok=True)
    present = [c for c in crates if (root / c / "implementations" / "kotlin").exists()]
    arms = []
    for c in present:
        q = f"io.publicprojects.{c.replace('-', '_')}.{pascal(c)}"
        arms.append(f'    "{c}" -> kind({q}.validate(input)) to {q}.compact(input)')
    (work / "src" / "Runner.kt").write_text(RUNNER.replace("__ARMS__", "\n".join(arms)), encoding="utf-8")
    java_home = os.environ.get("JAVA_HOME", "")
    env = dict(os.environ)
    java_cmd = "java"
    sdkman = os.path.expanduser("~/.sdkman/candidates/java/current")
    if os.access(os.path.join(java_home, "bin", "javac"), os.X_OK):
        env["JAVA_HOME"] = java_home
        java_cmd = os.path.join(java_home, "bin", "java")
    elif os.access(os.path.join(sdkman, "bin", "javac"), os.X_OK):
        env["JAVA_HOME"] = sdkman
        java_cmd = os.path.join(sdkman, "bin", "java")
    kotlinc_bin = shutil.which("kotlinc")
    if kotlinc_bin and os.environ.get("KOTLIN_USE_MAVEN") != "1":
        sources = [str(work / "src" / "Runner.kt")]
        for c in present:
            sources.extend(sorted(str(p) for p in (root / c / "implementations" / "kotlin" / "src" / "main" / "kotlin").rglob("*.kt")))
        sources_file = work / "sources.txt"
        sources_file.write_text("\n".join(sources) + "\n", encoding="utf-8")
        jar_path = work / "runner.jar"
        subprocess.run(
            [kotlinc_bin, "-nowarn", "-include-runtime", "-d", str(jar_path), f"@{sources_file}"],
            cwd=work,
            check=True,
            env=env,
        )
        return present, [java_cmd, "-jar", str(jar_path)]
    dirs = [str(work / "src")] + [str(root / c / "implementations" / "kotlin" / "src" / "main" / "kotlin") for c in present]
    (work / "pom.xml").write_text(
        POM.replace("__KOTLIN__", KOTLIN).replace("__DIRS__", "\n".join(f"            <dir>{d}</dir>" for d in dirs)),
        encoding="utf-8")
    subprocess.run(["mvn", "-q", "-B", "compile"], cwd=work, check=True, env=env)
    stdlib = Path.home() / ".m2" / "repository" / "org" / "jetbrains" / "kotlin" / "kotlin-stdlib" / KOTLIN / f"kotlin-stdlib-{KOTLIN}.jar"
    classpath = os.pathsep.join([str(work / "target" / "classes"), str(stdlib)])
    return present, [java_cmd, "-cp", classpath, "RunnerKt"]
