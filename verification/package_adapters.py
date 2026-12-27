"""Rebuild the two code-only downloads from a reviewed source tree."""
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parents[1]


def build(engine):
    """Include license and code only. Never collect art from a private expansion folder."""
    files = [ROOT / "sdk/LICENSE"]
    if engine == "godot4":
        files.extend((ROOT / "sdk/godot4").glob("*.gd"))
        files.extend((ROOT / "sdk/godot4").glob("*.gd.uid"))
    elif engine == "unity6":
        files.extend((ROOT / "sdk/unity6").rglob("*.cs"))
        files.extend((ROOT / "examples/unity6").glob("*.cs"))
    else:
        raise ValueError(engine)
    output = ROOT / f"downloads/small-hours-{engine}-v2.0.0.zip"
    output.parent.mkdir(exist_ok=True)
    with ZipFile(output, "w") as archive:
        for source in sorted(files):
            # Suppress build-machine paths and timestamps for repeatable downloads.
            name = source.relative_to(ROOT).as_posix()
            info = ZipInfo(name)
            info.external_attr = 0o100644 << 16
            archive.writestr(info, source.read_bytes(), compress_type=ZIP_DEFLATED)
    print(output.name, len(files), "entries")


if __name__ == "__main__":
    for target in ("godot4", "unity6"):
        build(target)
