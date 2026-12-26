import sys, os; sys.path.append(os.path.dirname(__file__))
from base import GodotBase
import argparse


def main():
    parser = argparse.ArgumentParser(description="Bake CSGCombiner3D/CSGShape3D into static MeshInstance3D + trimesh collision headlessly")
    parser.add_argument("project", help="Path to project")
    parser.add_argument("res", help="Input scene resource path (res://...)")
    parser.add_argument("--out", default="", help="Optional output .tscn path (defaults to overwriting input res)")
    parser.add_argument("--no-collision", action="store_true", help="Skip creating trimesh collision on baked meshes")
    args = parser.parse_args()

    out_path = args.out if args.out else args.res
    add_col = "false" if args.no_collision else "true"

    gb = GodotBase()
    code = f"""extends SceneTree

func _set_owner_recursive(node: Node, owner_node: Node) -> void:
\tfor child: Node in node.get_children():
\t\tchild.owner = owner_node
\t\t_set_owner_recursive(child, owner_node)

func _initialize() -> void:
\tvar packed: PackedScene = load("{args.res}") as PackedScene
\tif not packed:
\t\tpush_error("Could not load scene: {args.res}")
\t\tquit(1)
\t\treturn
\tvar scene: Node = packed.instantiate()
\troot.add_child(scene)
\tawait process_frame
\tvar csg_nodes: Array[Node] = scene.find_children("*", "CSGShape3D", true, false)
\tvar baked_count: int = 0
\tfor node: Node in csg_nodes:
\t\tif not is_instance_valid(node):
\t\t\tcontinue
\t\tvar csg: CSGShape3D = node as CSGShape3D
\t\tif not csg.is_root_shape():
\t\t\tcontinue
\t\tvar baked_mesh: ArrayMesh = csg.bake_static_mesh()
\t\tif baked_mesh == null:
\t\t\tcontinue
\t\tvar mi: MeshInstance3D = MeshInstance3D.new()
\t\tmi.name = csg.name + "_Baked"
\t\tmi.mesh = baked_mesh
\t\tmi.transform = csg.transform
\t\tvar parent_node: Node = csg.get_parent()
\t\tparent_node.add_child(mi)
\t\tmi.owner = scene
\t\tif {add_col}:
\t\t\tmi.create_trimesh_collision()
\t\t\t_set_owner_recursive(mi, scene)
\t\tparent_node.remove_child(csg)
\t\tcsg.queue_free()
\t\tbaked_count += 1
\tawait process_frame
\tvar out_packed: PackedScene = PackedScene.new()
\tvar pack_err: Error = out_packed.pack(scene)
\tscene.free()
\tif pack_err != OK:
\t\tpush_error("Failed to pack baked scene: %s" % error_string(pack_err))
\t\tquit(1)
\t\treturn
\tvar save_err: Error = ResourceSaver.save(out_packed, "{out_path}")
\tif save_err == OK:
\t\tprint("Baked %d root CSG shape(s) -> {out_path}" % baked_count)
\t\tquit(0)
\telse:
\t\tpush_error("Failed to save baked scene: %s" % error_string(save_err))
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
# - https://docs.godotengine.org/en/stable/tutorials/3d/csg_tools.html
# - https://docs.godotengine.org/en/stable/classes/class_csgshape3d.html
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationmeshes.html
# Related skills:
# - ../godot-3d-world-building/SKILL.md — author CSG then bake static meshes
# - ../godot-navigation-pathfinding/SKILL.md — bake NavMesh only after CSG→mesh
# - ../godot-performance-optimization/SKILL.md — avoid shipping live CSG at runtime
# Parent skill: ../godot-builder/SKILL.md
# =============================================================================
