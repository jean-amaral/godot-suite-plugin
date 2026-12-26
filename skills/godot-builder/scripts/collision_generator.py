import sys, os; sys.path.append(os.path.dirname(__file__))
from base import GodotBase
import argparse


def main():
    parser = argparse.ArgumentParser(description="Generate 2D CollisionPolygon2D from a Texture2D alpha mask")
    parser.add_argument("project", help="Path to project")
    parser.add_argument("texture", help="Texture2D resource path (res://...)")
    parser.add_argument("out", help="Output .tscn path (res://...)")
    parser.add_argument("--epsilon", type=float, default=2.0, help="Polygon simplification epsilon (default: 2.0)")
    args = parser.parse_args()

    gb = GodotBase()
    code = f"""extends SceneTree
func _initialize():
    var img := Image.new()
    var abs_path := ProjectSettings.globalize_path("{args.texture}")
    var load_err := img.load(abs_path)
    if load_err != OK:
        var tex := load("{args.texture}") as Texture2D
        if tex:
            img = tex.get_image()
    if img == null or img.is_empty():
        push_error("Could not load image or Texture2D: {args.texture}")
        quit(1)
        return
    var bitmap := BitMap.new()
    bitmap.create_from_image_alpha(img, 0.1)
    var polys: Array[PackedVector2Array] = bitmap.opaque_to_polygons(Rect2i(Vector2i.ZERO, bitmap.get_size()), {args.epsilon})
    var body := StaticBody2D.new()
    body.name = "GeneratedCollider2D"
    var offset := Vector2(bitmap.get_size()) * 0.5
    for poly_points in polys:
        var shifted := PackedVector2Array()
        for p in poly_points:
            shifted.append(p - offset)
        var col := CollisionPolygon2D.new()
        col.polygon = shifted
        body.add_child(col)
        col.owner = body
    var packed := PackedScene.new()
    var err := packed.pack(body)
    body.free()
    if err != OK:
        push_error("Failed to pack StaticBody2D: %s" % error_string(err))
        quit(1)
        return
    err = ResourceSaver.save(packed, "{args.out}")
    if err == OK:
        print("Saved 2D collision scene: {args.out}")
        quit(0)
    else:
        push_error("Failed to save scene: %s" % error_string(err))
        quit(1)
"""
    res = gb.run_temp_script(args.project, code)
    if res.stdout:
        print(res.stdout, end="")
    if res.stderr:
        print(res.stderr, end="", file=sys.stderr)
    sys.exit(res.returncode)


if __name__ == "__main__":
    main()

# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_bitmap.html
# - https://docs.godotengine.org/en/stable/classes/class_collisionpolygon2d.html
# - https://docs.godotengine.org/en/stable/classes/class_staticbody2d.html
# - https://docs.godotengine.org/en/stable/classes/class_resourcesaver.html
# Related skills:
# - godot-2d-physics — collision layers, masks, and polygon vs primitive shapes
# - godot-builder — headless 2D scene & collision automation
# =============================================================================
