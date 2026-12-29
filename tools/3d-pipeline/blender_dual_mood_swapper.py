"""Small Hours · MIT · Blender 4.x / 5.x.

Select objects and choose Run Script in the Text Editor. Use matching file
names in sibling Dry/Wet or Day/Night folders. Run again to switch back.
Only local materials on selected objects are scanned. Shared materials affect
all their users. Make them single-user first if the change should be private.
"""
from pathlib import Path

import bpy

# Change these pairs to match your own texture directory names.
PAIRS = (("Dry", "Wet"), ("Day", "Night"))


def counterpart(path, pairs=PAIRS):
    """Swap the nearest matching folder and preserve the relative path beneath it."""
    for parent in path.parents:
        for a, b in pairs:
            if parent.name in (a, b):
                other = b if parent.name == a else a
                return parent.parent / other / path.relative_to(parent)
    return None


def selected_nodes(objects):
    """Visit each material once even if it occupies several slots or objects."""
    seen = set()
    for obj in objects:
        for slot in obj.material_slots:
            mat = slot.material
            if not mat or mat.library or not mat.node_tree or mat.as_pointer() in seen:
                continue
            seen.add(mat.as_pointer())
            for node in mat.node_tree.nodes:
                if node.type != "TEX_IMAGE":
                    continue
                image = node.image
                if image and not image.library and image.source == "FILE" and not image.packed_file:
                    yield node, image


def image_path(image):
    """Resolve Blender's // prefix against the saved blend file."""
    return Path(bpy.path.abspath(image.filepath, library=image.library)).resolve()


def key_for(image):
    """Never change how an existing image is interpreted by unrelated materials."""
    return image_path(image), image.colorspace_settings.name, image.alpha_mode


def swap(objects=None, pairs=PAIRS):
    """Preflight the entire selection, then change image pointers only."""
    plan = []
    missing = set()
    for node, old in selected_nodes(bpy.context.selected_objects if objects is None else objects):
        path, space, alpha = key_for(old)
        target = counterpart(path, pairs)
        if target is None:
            continue
        if not target.is_file() or not path.is_file():
            missing.add(str(path if not path.is_file() else target))
            continue
        plan.append((node, old, (target, space, alpha)))
    if missing:
        raise FileNotFoundError("No maps switched. Missing files:\n" + "\n".join(sorted(missing)))
    if not plan:
        print("[Small Hours] Select objects with local, unpacked texture pairs.")
        return 0

    # Reuse compatible images across nodes and runs. Load a separate datablock
    # when the same file also serves another role, e.g. sRGB versus Non-Color.
    available = {}
    for image in bpy.data.images:
        if image.source == "FILE" and not (image.library or image.packed_file or image.is_dirty):
            available.setdefault(key_for(image), image)
    created = []
    applied = []
    try:
        for _, old, key in plan:
            if old.is_dirty:
                raise RuntimeError(f"Save edits to {old.name} before switching.")
            if key in available:
                continue
            path, space, alpha = key
            image = bpy.data.images.load(str(path), check_existing=False)
            created.append(image)
            image.colorspace_settings.name = space
            image.alpha_mode = alpha
            if bpy.data.filepath:
                image.filepath = bpy.path.relpath(str(path))
            available[key] = image
        for node, old, key in plan:
            node.image = available[key]
            applied.append((node, old))
    except Exception:
        for node, old in reversed(applied):
            node.image = old
        for image in created:
            if not image.users:
                bpy.data.images.remove(image)
        raise
    print(f"[Small Hours] Switched {len(plan)} texture nodes. Run again to reverse.")
    return len(plan)


if __name__ == "__main__":
    swap()
