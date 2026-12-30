# Cozy 2D water and wind

Two small sprite shaders for Godot 4 and Unity 6 URP. Trees bend above a pinned root. A horizontal pond reflects the bank with stepped ripples, glints and a foam line. Each shader works independently with engine features alone.

**Try it in Godot.** Copy `godot4/` anywhere inside a project. Open `pond_preview.tscn` and press **F6**. Press **1** to toggle wind and **2** to toggle water. The optional preview draws its own tiny landscape. Your game only needs the shader files you use.

## Godot 4

1. Give a `Sprite2D` a new **ShaderMaterial** and load `cozy_2d_wind_foliage.gdshader`. Use a single full texture with transparent space on each side at least as wide as the maximum sway. Start with 3 texels of sway and 0.14 root lock. Choose Nearest filtering for pixel art.
2. Draw the far bank first. Put a white, unrotated `ColorRect` directly below it and attach `cozy_2d_pixel_water.gdshader` in a second **ShaderMaterial**. The rectangle's top edge is the mirror line. Set `grid` to its size in art pixels. Draw foreground reeds last.
3. If another screen-reading shader has already copied the scene, put a `BackBufferCopy` in Viewport mode immediately before the pond. Keep the reflected part of the bank on screen.

With children named `Tree` and `Pond`, paste this into their parent’s script after assigning the materials.

```gdscript
extends Node2D

func _ready() -> void:
    var foliage := $Tree.material as ShaderMaterial
    var pond := $Pond.material as ShaderMaterial
    foliage.set_shader_parameter("sway_px", 5.0)
    pond.set_shader_parameter("grid", Vector2(240, 88))
    pond.set_shader_parameter("reflection", 0.67)
    pond.set_shader_parameter("ripple_px", 2.0)
    pond.set_shader_parameter("foam_px", 2.0)
```

## Unity 6 URP

1. Copy the two `.shader` files into `Assets/`. Create materials using **Small Hours → Cozy 2D → Wind Foliage** and **Pixel Water**. Assign them to SpriteRenderers. Use single sprites, Full Rect meshes, Point filtering and Clamp wrapping. Keep them out of sprite atlases. Give foliage transparent side padding.
2. Use a white rectangular sprite for the pond. Set **Pixel grid** to its art resolution. For a moving reflection enable **Camera Sorting Layer Texture** on the 2D Renderer Data asset. Choose the bank as **Foremost Sorting Layer**, then draw the water on a later sorting layer. Enable **Mirror Camera Sorting Layer Texture** on the material and set **Reflection strength** to 0.65.
3. For a fixed reflection, disable that toggle and assign an upright crop of the opposite bank to **Upright bank image**. Its bottom edge touches the water. Leave strength at zero if neither source is present.
4. For 2D lighting enable **Receive 2D Lights** and add a Global Light 2D affecting the sprite’s sorting layer. The default and Universal Forward path are unlit. These effects assume ordinary, unrotated sprite UVs and a horizontal shore.

To adjust two assigned materials from an existing C# component, call this method with your materials.

```csharp
static void SetBreeze(UnityEngine.Material tree, UnityEngine.Material pond)
{
    tree.SetFloat("_SwayPx", 5f);
    pond.SetVector("_Grid", new UnityEngine.Vector4(240, 88, 0, 0));
    pond.SetFloat("_RipplePx", 2f);
    pond.SetFloat("_FoamPx", 2f);
}
```

The example changes shared materials. Duplicate a material before editing it to isolate one plant. Keep the foam width near 1–2 pixels for small ponds. Increase the root lock if a trunk appears to slide.

[MIT license](LICENSE) · [Small Hours](https://small-hours-assets.vercel.app) · [2D pixel packs on itch.io](https://yaotao3000.itch.io) · [RPG starter kit](https://github.com/yaotao3000/small-hours-rpg-starter-kit)
