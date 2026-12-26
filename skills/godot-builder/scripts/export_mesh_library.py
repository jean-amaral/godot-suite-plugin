import sys, os; sys.path.append(os.path.dirname(__file__))
from base import GodotBase
import argparse


def main():
    parser = argparse.ArgumentParser(description="Build a MeshLibrary resource from a 3D scene of MeshInstance3D tiles")
    parser.add_argument("project", help="Path to project")
    parser.add_argument("res", help="Source scene resource path (res://...)")
    parser.add_argument("out", help="Output MeshLibrary resource path (res://...tres)")
    args = parser.parse_args()

    gb = GodotBase()
    code = f"""extends SceneTree

func _extract_shapes(mesh_node: MeshInstance3D) -> Array:
\tvar shapes: Array = []
\tfor child: Node in mesh_node.get_children():
\t\tif child is StaticBody3D:
\t\t\tvar body: StaticBody3D = child as StaticBody3D
\t\t\tfor sub: Node in body.get_children():
\t\t\t\tif sub is CollisionShape3D:
\t\t\t\t\tvar cs: CollisionShape3D = sub as CollisionShape3D
\t\t\t\t\tif cs.shape != null:
\t\t\t\t\t\tshapes.append(cs.shape)
\t\t\t\t\t\tshapes.append(body.transform * cs.transform)
\treturn shapes

func _initialize() -> void:
\tvar packed: PackedScene = load("{args.res}") as PackedScene
\tif not packed:
\t\tpush_error("Could not load scene: {args.res}")
\t\tquit(1)
\t\treturn
\tvar scene: Node = packed.instantiate()
\tvar lib: MeshLibrary = MeshLibrary.new()
\tvar item_id: int = 0
\tfor node: Node in scene.find_children("*", "MeshInstance3D", true, false):
\t\tvar mi: MeshInstance3D = node as MeshInstance3D
\t\tif mi.mesh == null:
\t\t\tcontinue
\t\tlib.create_item(item_id)
\t\tlib.set_item_name(item_id, mi.name)
\t\tlib.set_item_mesh(item_id, mi.mesh)
\t\tlib.set_item_mesh_transform(item_id, Transform3D.IDENTITY)
\t\tvar shapes: Array = _extract_shapes(mi)
\t\tif not shapes.is_empty():
\t\t\tlib.set_item_shapes(item_id, shapes)
\t\titem_id += 1
\tscene.free()
\tif item_id == 0:
\t\tpush_error("No MeshInstance3D items found in {args.res}")
\t\tquit(1)
\t\treturn
\tvar err: Error = ResourceSaver.save(lib, "{args.out}")
\tif err == OK:
\t\tprint("Exported %d MeshLibrary item(s) -> {args.out}" % item_id)
\t\tquit(0)
\telse:
\t\tpush_error("Failed to save MeshLibrary: %s" % error_string(err))
\t\tquit(1)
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
# - https://docs.godotengine.org/en/stable/classes/class_meshlibrary.html
# - https://docs.godotengine.org/en/stable/classes/class_resourcesaver.html
# - https://docs.godotengine.org/en/stable/tutorials/3d/using_gridmaps.html
# Related skills:
# - ../godot-3d-world-building/SKILL.md — MeshLibrary items for GridMap
# - ../godot-resource-data-patterns/SKILL.md — pack meshlib Resources correctly
# Parent skill: ../godot-builder/SKILL.md
# =============================================================================
