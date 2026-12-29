"""Rebuild the code-only downloads from a reviewed source tree."""
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parents[1]
VERSION = "2.2.0"


def build(engine):
    """Ship the guide, license and scripts without collecting assets from local packs."""
    files = [ROOT / "sdk/LICENSE", ROOT / "sdk" / engine / "README.md"]
    if engine == "godot4":
        files.extend((ROOT / "sdk/godot4").glob("*.gd"))
        files.extend((ROOT / "sdk/godot4").glob("*.gd.uid"))
    elif engine == "godot-addon":
        addon = ROOT / "addons/small_hours_sdk"
        files = [addon / name for name in ("plugin.cfg", "README.md", "LICENSE")]
        for script in ("plugin", "rpg_adapter", "godot4_lod_and_mood_switcher"):
            files.extend(addon / (script + suffix) for suffix in (".gd", ".gd.uid"))
    elif engine == "unity6":
        files.extend((ROOT / "sdk/unity6").rglob("*.cs"))
        files.extend((ROOT / "examples/unity6").glob("*.cs"))
    else:
        raise ValueError(engine)
    output = ROOT / f"downloads/small-hours-{engine}-v{VERSION}.zip"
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
    for target in ("godot4", "unity6", "godot-addon"):
        build(target)
