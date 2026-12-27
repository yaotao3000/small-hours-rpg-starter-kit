"""Run the source and handbook gate with the shared Python 3.11 runtime.

This offline check complements the Godot integration test. It cannot replace
a Unity compilation or a platform build. No project virtual environment needed.
"""
from pathlib import Path
from urllib.parse import unquote, urlsplit
from xml.etree import ElementTree
import re
import struct
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
CHAPTERS = sorted((ROOT / "docs").glob("0[0-7]-*.md"))
REFERENCE = (ROOT / "docs/06-API-REFERENCE.md").read_text()
CS = sorted((ROOT / "sdk/unity6").rglob("*.cs")) + sorted((ROOT / "examples/unity6").rglob("*.cs"))
GD = sorted(p for p in ROOT.rglob("*.gd") if not any(part.startswith(".") for part in p.relative_to(ROOT).parts))
problems = []


def require(condition, message):
    """Accumulate independent failures so one typo does not hide a second broken link."""
    if not condition:
        problems.append(message)


def check_cs(path):
    """Verify declarations, balanced source blocks, XML and coverage of the public API."""
    source = path.read_text()
    require("0% AI" not in source, f"{path}: inaccurate disclosure")
    # Strip comments, strings and character literals before counting structural braces.
    code = re.sub(r'''//[^\n]*|/\*.*?\*/|@"(?:""|[^"])*"|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*' ''',
                  "", source, flags=re.S | re.X)
    require(re.search(r"namespace\s+SmallHours\.StarterKit\s*\{", code), f"{path}: namespace")
    require(re.search(rf"public\s+(?:(?:static|sealed)\s+)?class\s+{path.stem}\s*(?::[^{{]+)?\{{", code),
            f"{path}: class must match filename")
    depth = 0
    for char in code:
        depth += (char == "{") - (char == "}")
        require(depth >= 0, f"{path}: unmatched closing brace")
    require(depth == 0, f"{path}: unmatched opening brace")
    summaries = re.findall(r"(?m)(?:^[ \t]*///[^\n]*\n)+", source)
    require(len(summaries) >= 2, f"{path}: insufficient XML documentation")
    for block in summaries:
        xml = re.sub(r"(?m)^\s*/// ?", "", block)
        try:
            root = ElementTree.fromstring("<doc>" + xml + "</doc>")
            require(len(root.findtext("summary", "").strip()) >= 24, f"{path}: short summary")
        except ElementTree.ParseError as exc:
            problems.append(f"{path}: invalid XML {exc}")
    # Each public method is printed verbatim, including tuple returns and default arguments.
    methods = re.findall(r"(?m)^ +public (?:static )?(?:\([^\n]+?\)|[\w<>]+(?:, \w+>)?) \w+\([^\n)]*\)", source)
    require(methods, f"{path}: missing public methods")
    for decl in methods:
        signature = decl.strip()
        require(f"`{signature}`" in REFERENCE, f"missing C# API {signature}")
        prefix = source.split(decl, 1)[0].rstrip().split("\n")
        while prefix and prefix[-1].strip().startswith("["):
            prefix.pop()
        block = []
        while prefix and prefix[-1].strip().startswith("///"):
            block.append(prefix.pop())
        require("<summary>" in "".join(block), f"{path}: no summary for {signature}")
        for arg in signature.rsplit("(", 1)[1].rstrip(")").split(","):
            if arg.strip():
                name = arg.split("=")[0].split()[-1]
                require(f'param name="{name}"' in "".join(block), f"{path}: undocumented {name}")
    print(f"Inspected · {path.name} · {len(summaries)} XML blocks · {len(methods)} methods")


def check_gd(path):
    """Keep all SDK public signatures and signals synchronized with chapter 06."""
    source = path.read_text()
    require("## " in source, f"{path}: missing documentation")
    for i, line in enumerate(source.splitlines()):
        if re.match(r"^(?:static )?func |^signal ", line):
            require(i and source.splitlines()[i - 1].startswith("##"), f"{path}:{i+1}: missing docstring")
        if "sdk/godot4" in path.as_posix() and re.match(r"^(?:static )?func [a-z]|^signal ", line):
            require(f"`{line.removesuffix(':')}`" in REFERENCE, f"missing GDScript API {line}")


def check_docs():
    """Check exact on-disk casing even on case-insensitive macOS volumes."""
    require([p.name[:2] for p in CHAPTERS] == [f"{i:02}" for i in range(8)], "missing or duplicate chapter")
    local, web = 0, set()
    for path in [ROOT / "README.md", *CHAPTERS]:
        body = re.sub(r"```.*?```", "", path.read_text(), flags=re.S)
        for link in re.findall(r"!?\[[^\]]*\]\(([^)]+)\)", body):
            url = urlsplit(link)
            if url.scheme in ("http", "https"):
                require(bool(url.netloc), f"bad URL {link}")
                web.add(link)
                continue
            local += 1
            target = (path.parent / unquote(url.path)).resolve()
            require(target.exists() and target.is_relative_to(ROOT), f"{path}: unresolved {link}")
            if target.exists() and target.is_relative_to(ROOT):
                here = ROOT
                for part in target.relative_to(ROOT).parts:
                    require(part in {x.name for x in here.iterdir()}, f"{path}: wrong case {link}")
                    here /= part
    print(f"Handbook · {len(CHAPTERS)} chapters · {local} local references · {len(web)} distinct external URLs")


def check_jpeg(path):
    """Read a JPEG SOF header without decoding or altering the screenshot."""
    data = path.read_bytes()
    require(len(data) < 800_000 and data[:2] == b"\xff\xd8", f"{path}: JPEG size or magic")
    pos = 2
    while pos + 9 < len(data) and data[pos] == 255:
        marker, size = struct.unpack_from(">BH", data, pos + 1)
        if marker in (192, 193, 194):
            height, width = struct.unpack_from(">HH", data, pos + 5)
            require((width, height) == (1920, 1080), f"{path}: wrong dimensions")
            print(f"{path.name} · {width}×{height} · {len(data)} bytes")
            return
        pos += 2 + size
    problems.append(f"{path}: missing JPEG frame")


if __name__ == "__main__":
    require(len(CS) == 10, "expected nine Unity SDK files and one example")
    for file in CS:
        check_cs(file)
    for file in GD:
        check_gd(file)
    check_docs()
    for engine in ("godot4", "unity6"):
        with ZipFile(ROOT / f"downloads/small-hours-{engine}-v2.0.0.zip") as bundle:
            expected = {"sdk/LICENSE"}
            expected.update(p.relative_to(ROOT).as_posix() for p in (ROOT / "sdk" / engine).rglob("*")
                            if p.is_file() and p.suffix in (".cs", ".gd", ".uid"))
            if engine == "unity6":
                expected.update(p.relative_to(ROOT).as_posix() for p in CS)
            require(set(bundle.namelist()) == expected, f"{engine}: code-only file list")
            for name in expected:
                require(bundle.read(name) == (ROOT / name).read_bytes(), f"stale download {name}")
    for image in ("sdk-hub-icon-browser.jpg", "sdk-3d-stage-live.jpg"):
        check_jpeg(ROOT / "previews" / image)
    if problems:
        raise SystemExit("\n".join(problems))
    print(f"STATIC PASS · {len(GD)} GDScript and {len(CS)} C# files")
