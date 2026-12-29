"""Small Hours · MIT · Unreal Engine 5 Content Browser selection audit.

Enable Python Editor Script Plugin. Select imported textures and static meshes,
then choose Tools > Execute Python Script. Read the Output Log before opting in
to fixes. The script never saves assets or changes geometry or material graphs.
"""
from contextlib import nullcontext
import json
import math
from pathlib import Path
import re

import unreal

APPLY_FIXES = False
# For unlabelled normals use "OpenGL" (+Y), "DirectX" (-Y), or None to leave
# the green channel alone. Explicit _NormalGL / _NormalDX suffixes take priority.
NORMAL_SOURCE = None
MANIFEST = Path(__file__).with_name("ASSET_MANIFEST.json")
ROLE = re.compile(
    r"_(ORM|Roughness|NormalGL|NormalDX|Normal|NRM|N)(?:_(?:Dry|Wet|Day|Night))?$",
    re.IGNORECASE,
)


def report(message, warning=False):
    """Keep this batch easy to filter in the Output Log."""
    (unreal.log_warning if warning else unreal.log)("[Small Hours] " + message)


def texture_rules(name, source):
    """Recognize suffixes only. Do not guess the packing of an arbitrary RGB map."""
    match = ROLE.search(name)
    if not match:
        return {}
    role = match[1].lower()
    enum = unreal.TextureCompressionSettings
    if role in {"orm", "roughness"}:
        return {"srgb": False, "compression_settings": enum.TC_MASKS}
    settings = {"srgb": False, "compression_settings": enum.TC_NORMALMAP}
    convention = {"normalgl": "OpenGL", "normaldx": "DirectX"}.get(role, source)
    if convention not in (None, "OpenGL", "DirectX"):
        raise ValueError("NORMAL_SOURCE must be None, OpenGL or DirectX")
    if convention:
        settings["flip_green_channel"] = convention == "OpenGL"
    return settings


def audit_texture(texture, rules, fix):
    """Report actual and expected values. Write absolute settings only on request."""
    before = {key: texture.get_editor_property(key) for key in rules}
    changes = {k: v for k, v in rules.items() if before[k] != v}
    if not changes:
        return "OK"
    detail = ", ".join(f"{k} {before[k]} -> {v}" for k, v in changes.items())
    if not fix:
        return "CHECK " + detail
    texture.modify()
    for key, value in changes.items():
        texture.set_editor_property(key, value)
    for key, value in rules.items():
        if texture.get_editor_property(key) != value:
            raise RuntimeError(f"verify {key} in Texture Editor or undo this batch")
    return "UPDATED " + detail


def expected_cm(spec):
    """Accept explicit X/Y/Z spans in cm or a pair of Z-up bounds in metres."""
    if "size_cm" in spec:
        spans = spec["size_cm"]
    else:
        if len(spec["minimum"]) != 3 or len(spec["maximum"]) != 3:
            raise ValueError("expected three coordinates for each bound")
        spans = [100 * (b - a) for a, b in zip(spec["minimum"], spec["maximum"])]
    if len(spans) != 3 or not all(math.isfinite(v) and v >= 0 for v in spans) or not any(spans):
        raise ValueError("expected three finite nonnegative spans with at least one positive")
    return spans


def matches_scale(actual, expected):
    """Allow XY interchange on import, but preserve Z and check all three axes."""
    def axes(values):
        return [*sorted(values[:2]), values[2]]

    return all(abs(a - e) <= max(0.5, e * 0.01)
               for a, e in zip(axes(actual), axes(expected)))


def audit_mesh(mesh, assets):
    """Measure local mesh bounds in cm. Missing reference data is never a pass."""
    box = mesh.get_bounding_box()
    span = box.max - box.min
    actual = [span.x, span.y, span.z]
    if not all(math.isfinite(d) and d >= 0 for d in actual) or not any(actual):
        raise ValueError("empty or invalid mesh bounds")
    name = mesh.get_name()
    key = re.sub(r"_LOD0$", "", re.sub(r"^SM_", "", name, flags=re.I), flags=re.I)
    spec = assets.get(name, assets.get(key))
    measured = " × ".join(f"{v:.2f}" for v in actual) + " cm"
    if spec is None:
        return f"UNVERIFIED {measured} (no matching reference)"
    expected = expected_cm(spec)
    status = "OK" if matches_scale(actual, expected) else "CHECK import scale"
    return f"{status} | {measured} | expected {expected} cm"


def run(fix=APPLY_FIXES, normal_source=NORMAL_SOURCE, manifest=MANIFEST):
    """Audit each selected asset independently. Return counts for editor automation."""
    assets = {}
    if manifest and Path(manifest).is_file():
        data = json.loads(Path(manifest).read_text(encoding="utf-8"))
        assets = data["assets"]
        if not isinstance(assets, dict):
            raise ValueError("Expected a manifest with an 'assets' object")
    counts = dict.fromkeys(("OK", "CHECK", "UPDATED", "UNVERIFIED", "SKIP", "ERROR"), 0)
    selection = unreal.EditorUtilityLibrary.get_selected_assets()
    if not selection:
        report("Select textures or static meshes in the Content Browser.", True)
        return counts
    transaction = unreal.ScopedEditorTransaction("Small Hours texture settings") if fix else nullcontext()
    with transaction:
        for item in selection:
            name = item.get_name()
            result = "SKIP"
            try:
                if isinstance(item, unreal.Texture2D):
                    rules = texture_rules(name, normal_source)
                    if rules:
                        result = audit_texture(item, rules, fix)
                        normal = rules["compression_settings"] == unreal.TextureCompressionSettings.TC_NORMALMAP
                        if normal and "flip_green_channel" not in rules:
                            if result == "OK":
                                result = "UNVERIFIED"
                            result += " | green channel unverified (unknown normal convention)"
                elif isinstance(item, unreal.StaticMesh):
                    result = audit_mesh(item, assets)
            except Exception as exc:
                result = f"ERROR {exc}"
            status = result.split()[0]
            counts[status] += 1
            report(f"{name} | {result}", status in {"ERROR", "CHECK", "UNVERIFIED"})
    report(f"{counts} | " + ("Review changes before saving." if fix else "Read only."))
    return counts


if __name__ == "__main__":
    run()
