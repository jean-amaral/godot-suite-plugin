import sys, os; sys.path.append(os.path.dirname(__file__))
from base import GodotBase
import argparse


def main():
    parser = argparse.ArgumentParser(description="Convert a GLTF/GLB asset into a Godot .tscn scene headlessly")
    parser.add_argument("project", help="Path to project")
    parser.add_argument("gltf", help="GLTF/GLB path (res://... or filesystem path)")
    parser.add_argument("out", help="Output .tscn path (res://...)")
    parser.add_argument("--trimesh-collision", action="store_true", help="Generate trimesh static collision on all MeshInstance3D children")
    args = parser.parse_args()

    add_col = "true" if args.trimesh_collision else "false"
    gb = GodotBase()
    code = f"""extends SceneTree

func _set_owner_recursive(node: Node, owner_node: Node) -> void:
\tfor child: Node in node.get_children():
\t\tchild.owner = owner_node
\t\t_set_owner_recursive(child, owner_node)

func _initialize() -> void:
\tvar doc: GLTFDocument = GLTFDocument.new()
\tvar state: GLTFState = GLTFState.new()
\tvar gltf_path: String = ProjectSettings.globalize_path("{args.gltf}")
\tvar err: Error = doc.append_from_file(gltf_path, state)
\tif err != OK:
\t\tpush_error("Failed to load glTF ({args.gltf}): %s" % error_string(err))
\t\tquit(1)
\t\treturn
\tvar root_node: Node = doc.generate_scene(state)
\tif root_node == null:
\t\tpush_error("GLTFDocument.generate_scene returned null")
\t\tquit(1)
\t\treturn
\tif {add_col}:
\t\tfor node: Node in root_node.find_children("*", "MeshInstance3D", true, false):
\t\t\t(node as MeshInstance3D).create_trimesh_collision()
\t_set_owner_recursive(root_node, root_node)
\tvar packed: PackedScene = PackedScene.new()
\tvar pack_err: Error = packed.pack(root_node)
\troot_node.free()
\tif pack_err != OK:
\t\tpush_error("Failed to pack glTF scene: %s" % error_string(pack_err))
\t\tquit(1)
\t\treturn
\tvar save_err: Error = ResourceSaver.save(packed, "{args.out}")
\tif save_err == OK:
\t\tprint("Converted glTF -> {args.out}")
\t\tquit(0)
\telse:
\t\tpush_error("Failed to save glTF scene: %s" % error_string(save_err))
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
# - https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/index.html
# - https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html
# - https://docs.godotengine.org/en/stable/classes/class_gltfdocument.html
# - https://docs.godotengine.org/en/stable/classes/class_resourcesaver.html
# Related skills:
# - ../godot-3d-world-building/SKILL.md — place converted scenes into levels
# - ../godot-3d-materials/SKILL.md — material import expectations on glTF
# - ../godot-physics-3d/SKILL.md — follow with collision generation
# Parent skill: ../godot-builder/SKILL.md
# =============================================================================
