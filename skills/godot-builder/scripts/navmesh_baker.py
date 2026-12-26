import sys, os; sys.path.append(os.path.dirname(__file__))
from base import GodotBase
import argparse


def main():
    parser = argparse.ArgumentParser(description="Bake 2D NavigationPolygon or 3D NavigationMesh headlessly")
    parser.add_argument("project", help="Path to project")
    parser.add_argument("res", help="Scene resource path (res://...) to bake")
    parser.add_argument("nav", help="Output NavigationPolygon/NavigationMesh resource path (res://...)")
    parser.add_argument("--mode", choices=["auto", "2d", "3d"], default="auto", help="Navigation region dimension (default: auto)")
    args = parser.parse_args()

    script = f'''extends SceneTree
func _initialize() -> void:
\tvar packed: PackedScene = load("{args.res}") as PackedScene
\tif not packed:
\t\tpush_error("Could not load scene: {args.res}")
\t\tquit(1)
\t\treturn
\tvar scene: Node = packed.instantiate()
\troot.add_child(scene)
\tawait process_frame
\tvar mode: String = "{args.mode}"
\tif mode in ["auto", "2d"]:
\t\tvar regions_2d: Array[Node] = scene.find_children("*", "NavigationRegion2D", true, false)
\t\tfor node: Node in regions_2d:
\t\t\tvar r2d: NavigationRegion2D = node as NavigationRegion2D
\t\t\tif r2d.navigation_polygon:
\t\t\t\tr2d.bake_navigation_polygon(false)
\t\t\t\tvar err2d: Error = ResourceSaver.save(r2d.navigation_polygon, "{args.nav}")
\t\t\t\tif err2d == OK:
\t\t\t\t\tprint("Baked 2D NavigationPolygon -> {args.nav}")
\t\t\t\t\tquit(0)
\t\t\t\t\treturn
\t\t\t\tpush_error("Failed to save NavigationPolygon: %s" % error_string(err2d))
\t\t\t\tquit(1)
\t\t\t\treturn
\tif mode in ["auto", "3d"]:
\t\tvar regions_3d: Array[Node] = scene.find_children("*", "NavigationRegion3D", true, false)
\t\tfor node: Node in regions_3d:
\t\t\tvar r3d: NavigationRegion3D = node as NavigationRegion3D
\t\t\tif r3d.navigation_mesh:
\t\t\t\tr3d.bake_navigation_mesh(false)
\t\t\t\tvar err3d: Error = ResourceSaver.save(r3d.navigation_mesh, "{args.nav}")
\t\t\t\tif err3d == OK:
\t\t\t\t\tprint("Baked 3D NavigationMesh -> {args.nav}")
\t\t\t\t\tquit(0)
\t\t\t\t\treturn
\t\t\t\tpush_error("Failed to save NavigationMesh: %s" % error_string(err3d))
\t\t\t\tquit(1)
\t\t\t\treturn
\tpush_error("No NavigationRegion2D/3D with valid nav resource found in {args.res}")
\tquit(1)
'''
    base = GodotBase()
    res = base.run_temp_script(args.project, script)
    if res.stdout:
        print(res.stdout, end="")
    if res.stderr:
        print(res.stderr, end="", file=sys.stderr)
    sys.exit(res.returncode)


if __name__ == "__main__":
    main()
