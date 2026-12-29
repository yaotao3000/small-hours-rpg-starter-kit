"""Run the source and handbook gate with the shared Python 3.11 runtime.

This offline check complements the Godot integration test. It cannot replace
a Unity compilation or a platform build. No project virtual environment needed.
"""
import ast
from configparser import ConfigParser
from pathlib import Path
from urllib.parse import unquote, urlsplit
from xml.etree import ElementTree
import re
import struct
from zipfile import ZipFile

from package_adapters import VERSION

ROOT = Path(__file__).resolve().parents[1]
ADDON = ROOT / "addons/small_hours_sdk"
TOOLS = ROOT / "tools/3d-pipeline"
CATALOG = "https://small-hours-assets.vercel.app/"
REPO = "https://github.com/yaotao3000/small-hours-rpg-starter-kit"
STORES = {CATALOG, "https://yaotao3000.itch.io/", "https://www.fab.com/sellers/Small%20Hours",
          "https://www.cgtrader.com/designers/jamesyao64"}
BUNDLE = "https://itch.io/s/249201/small-hours-fantasy-rpg-v30-complete-studio-bundle"
GUIDE_LINKS = STORES | {BUNDLE, CATALOG + "free", CATALOG + "unity-support", REPO,
                       REPO + "/blob/main/docs/00-HANDBOOK-INDEX.md", "../LICENSE"}
HEADER = f"Small Hours Universal Game Asset SDK v{VERSION} (MIT)"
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
    target = CATALOG + ("unity-support" if path.stem == "SmallHours_Unity9SliceAutoSetup" else "")
    require(source.startswith(f"// {HEADER} — {target}\n"), f"{path}: incorrect header")
    require(not re.search(r"(?i)\b(?:itch\.io|cgtrader\.com|fab\.com)\b", source),
            f"{path}: marketplace URL in C#")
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
    if path.parent == ROOT / "sdk/godot4":
        require(source.startswith(f"# {HEADER} · Catalog & Docs: {CATALOG}\n"), f"{path}: incorrect header")
    require("## " in source, f"{path}: missing documentation")
    for i, line in enumerate(source.splitlines()):
        if re.match(r"^(?:static )?func |^signal ", line):
            require(i and source.splitlines()[i - 1].startswith("##"), f"{path}:{i+1}: missing docstring")
        if path.parent in (ROOT / "sdk/godot4", ADDON) and re.match(r"^(?:static )?func [a-z]|^signal ", line):
            require(f"`{line.removesuffix(':')}`" in REFERENCE, f"missing GDScript API {line}")


def markdown_links(body):
    """Extract the inline link and image destinations used by the handbook and guides."""
    body = re.sub(r"```.*?```", "", body, flags=re.S)
    return re.findall(r"!?\[[^\]]*\]\(([^)]*)\)", body)


def check_docs():
    """Check exact on-disk casing even on case-insensitive macOS volumes."""
    require([p.name[:2] for p in CHAPTERS] == [f"{i:02}" for i in range(8)], "missing or duplicate chapter")
    local, web = 0, set()
    docs = [ROOT / "README.md", *(ROOT / "docs").glob("*.md"), *(ROOT / "core").rglob("*.md"),
            *(ROOT / "sdk").rglob("*.md"), *(ROOT / "examples").rglob("*.md"),
            TOOLS / "README.md", ADDON / "README.md", ROOT / "LICENSE.md"]
    for path in docs:
        body = path.read_text()
        links = markdown_links(body) + re.findall(r'(?:href|src)="([^"]+)"', body)
        if path == ROOT / "README.md":
            require(f"v{VERSION}" in body and REPO + "/releases/latest" in links, "release and download link")
        if path in (ROOT / "README.md", ROOT / "docs/00-HANDBOOK-INDEX.md"):
            require((STORES | {BUNDLE}) <= set(links), f"{path}: missing storefront or bundle")
        for link in links:
            url = urlsplit(link)
            require(link and not re.search(r"\s|%(?![a-fA-F0-9]{2})", link), f"{path}: malformed link {link}")
            if url.scheme or url.netloc:
                require(url.scheme == "https" and url.hostname, f"{path}: bad URL {link}")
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
    footer = (ROOT / "LICENSE.txt").read_text().splitlines()[-2:]
    require(all(link in "\n".join(footer) for link in STORES), "missing studio license footer")
    for path in [*docs, *GD, *CS, ROOT / "LICENSE.txt", ROOT / "sdk/LICENSE", *ROOT.glob("packs/*/pack.json")]:
        require(not re.search(r"(?i)(?<!\d)0\s*%\s*AI\b", path.read_text()), f"{path}: inaccurate disclosure")
    print(f"Handbook · {len(CHAPTERS)} chapters · {len(docs)} Markdown files · {local} local references · {len(web)} distinct external URLs")


def check_adapter(engine):
    """Check the extracted guide's destinations as well as exact archive membership and bytes."""
    guide = f"sdk/{engine}/README.md"
    archive = ROOT / f"downloads/small-hours-{engine}-v{VERSION}.zip"
    require(list(archive.parent.glob(f"small-hours-{engine}-v*.zip")) == [archive],
            f"{engine}: missing or stale archive")
    if not archive.is_file():
        return
    sources = CS if engine == "unity6" else [p for p in (ROOT / "sdk/godot4").iterdir()
                                            if p.name.endswith((".gd", ".gd.uid"))]
    expected = {"sdk/LICENSE", guide, *(p.relative_to(ROOT).as_posix() for p in sources)}
    if engine == "unity6":
        expected.add("examples/unity6/ZeroGCShopLoop/README.md")
    with ZipFile(archive) as bundle:
        names = bundle.namelist()
        require(sorted(names) == sorted(expected), f"{engine}: wrong archive contents or duplicate paths")
        for name in expected.intersection(names):
            require((ROOT / name).is_file() and bundle.read(name) == (ROOT / name).read_bytes(),
                    f"missing or stale download source {name}")
        if guide in names:
            body = bundle.read(guide).decode("utf-8")
            links = set(markdown_links(body))
            require(f"v{VERSION}" in body, f"{guide}: wrong release")
            require(links == GUIDE_LINKS, f"{guide}: unexpected or missing targets {links ^ GUIDE_LINKS}")
            print(f"{archive.name} · {len(names)} entries · {len(links)} README targets")


def check_pipeline():
    """Keep the stand-alone copy, the installable archive and the editor metadata in sync."""
    config = ConfigParser()
    config.read(ADDON / "plugin.cfg")
    require(config.get("plugin", "version") == f'"{VERSION}"', "add-on version")
    require(config.get("plugin", "script") == '"plugin.gd"', "add-on entry point")
    script = "godot4_lod_and_mood_switcher.gd"
    require((TOOLS / script).read_bytes() == (ADDON / script).read_bytes(), "switcher copies differ")
    for directory in (TOOLS, ADDON):
        require((directory / "LICENSE").read_bytes() == (ROOT / "sdk/LICENSE").read_bytes(),
                f"license mismatch in {directory}")
    for path in TOOLS.glob("*.py"):
        ast.parse(path.read_text(), filename=str(path))
    names = ["plugin.cfg", "README.md", "LICENSE", "plugin.gd", "rpg_adapter.gd", script]
    names += [name + ".uid" for name in names if name.endswith(".gd")]
    expected = [(ADDON / name).relative_to(ROOT).as_posix() for name in names]
    archive = ROOT / f"downloads/small-hours-godot-addon-v{VERSION}.zip"
    with ZipFile(archive) as bundle:
        require(sorted(bundle.namelist()) == sorted(expected), "add-on file list")
        for name in expected:
            require(bundle.read(name) == (ROOT / name).read_bytes(), f"stale {name}")
    print(f"{archive.name} · {len(expected)} entries")
    pipeline_zip = ROOT / f"downloads/small-hours-3d-pipeline-tools-v{VERSION}.zip"
    expected = [f"tools/3d-pipeline/{name}" for name in
                ("README.md", "LICENSE", "blender_dual_mood_swapper.py", "blender_stl_watertight_checker.py",
                 "ue5_orm_material_validator.py", script)]
    with ZipFile(pipeline_zip) as bundle:
        require(sorted(bundle.namelist()) == sorted(expected), "pipeline ZIP membership")
        for name in expected:
            require(bundle.read(name) == (ROOT / name).read_bytes(), f"stale {name}")
    print(f"{pipeline_zip.name} · {len(expected)} entries")
    for stem in ("fab-viking-fjordhold", "fab-aegean-santorini", "fab-xibalba-temple",
                 "cgtrader-tabletop-stl"):
        check_jpeg(ROOT / "docs/media" / (stem + ".jpg"), showcase=True)


def check_jpeg(path, showcase=False):
    """Read a JPEG SOF header without decoding or altering the screenshot."""
    data = path.read_bytes()
    require(len(data) < (350_000 if showcase else 800_000) and data[:2] == b"\xff\xd8", f"{path}: JPEG size or magic")
    pos = 2
    while pos + 9 < len(data) and data[pos] == 255:
        marker, size = struct.unpack_from(">BH", data, pos + 1)
        if marker in (192, 193, 194):
            height, width = struct.unpack_from(">HH", data, pos + 5)
            valid = width >= 1280 and width * 9 == height * 16 if showcase else (width, height) == (1920, 1080)
            require(valid, f"{path}: wrong dimensions")
            print(f"{path.name} · {width}×{height} · {len(data)} bytes")
            return
        pos += 2 + size
    problems.append(f"{path}: missing JPEG frame")


def check_harbor():
    """Budget the demo, its previews and all four ZIPs together in decimal bytes."""
    folder = ROOT / "examples/godot4/07_3d_dual_season_modular_showcase"
    assets = list(folder.glob("meshes/*.res")) + list(folder.glob("textures/*.webp"))
    for asset in ("DrakkarLongship", "StaveWallBay", "MeadBarrel", "IronBrazier", "VikingShieldRound"):
        for level in range(3):
            require(folder / f"meshes/{asset}_LOD{level}.res" in assets, f"missing {asset} level {level}")
    gif = ROOT / "previews/sdk-3d-mood-swap-live.gif"
    data = gif.read_bytes()
    require(data.startswith(b"GIF89a") and b"NETSCAPE2.0" in data and len(data) < 2_000_000,
            "expected a looping GIF under 2 MB")
    archives = list((ROOT / "downloads").glob("*.zip"))
    require(len(archives) == 4 and all(p.name.endswith(f"-v{VERSION}.zip") for p in archives),
            "expected four current release downloads")
    files = assets + archives + [gif]
    for name in ("sdk-3d-autumn.jpg", "sdk-3d-winter.jpg"):
        files.append(ROOT / "previews" / name)
        check_jpeg(files[-1])
    total = sum(p.stat().st_size for p in files)
    require(total < 5_000_000, f"demo budget exceeded · {total} bytes")
    print(f"Example 07 + preview media + archives · {total} bytes")


if __name__ == "__main__":
    require(len(CS) == 13, "expected nine Unity SDK files and four example scripts")
    for file in CS:
        check_cs(file)
    for file in GD:
        check_gd(file)
    check_docs()
    check_pipeline()
    check_harbor()
    for engine in ("godot4", "unity6"):
        check_adapter(engine)
    for image in ("sdk-hub-icon-browser.jpg", "sdk-3d-stage-live.jpg", "sdk-pack-diagnostics.jpg"):
        check_jpeg(ROOT / "previews" / image)
    if problems:
        raise SystemExit("\n".join(problems))
    print(f"STATIC PASS · {len(GD)} GDScript and {len(CS)} C# files")
