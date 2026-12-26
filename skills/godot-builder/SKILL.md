---
name: godot-builder
description: "Expert-level toolkit for modular Godot 4.8+ CLI automation and headless build orchestration for 2D and 3D games. Use when you need to: (1) Build complex 2D/3D scene trees or UI layouts programmatically, (2) Automate 2D sprite collision and 3D asset pipelines (glTF -> Collision, CSG -> Static Mesh, MeshLibrary), (3) Optimize TileMapLayer & NavigationPolygon/NavigationMesh baking headlessly, or (4) Engineer production-grade CI/CD pipelines. Set GODOT_PATH env var for custom engine location. Keywords: Godot CLI, headless, CI, export, builder, 4.8, 2D, 3D."
---

# Godot Builder Skill (2D, 3D & CLI Automation)

The `godot-builder` skill provides programmatic scene construction and headless CLI/CI automation for Godot 4.8+ 2D and 3D projects.

> **Direct Code & CLI Workflow**: Work directly on `.gd`, `.tscn`, `.tres`, `.gdshader`, and `project.godot` files, and use these Python/GDScript headless CLI pipelines (`Godot_v4.8_console.exe`) for complex scene construction (`PackedScene` / `ResourceSaver`), baking, UID-safe imports, CI/CD exports, and automated validation. Pair with `godot-agent-vision` screenshots for visual inspection.

Override engine binary locations via `GODOT_PATH` and `GODOT_CONSOLE_PATH` environment variables (`base.py` defaults to `C:\Godot Engine\4.8\Godot_v4.8.exe` on Windows or `godot` on POSIX).

## Expert Automation Mindset

- **Headless Isolation via XDG**: When running multiple concurrent Godot instances, always override `XDG_DATA_HOME` and `XDG_CONFIG_HOME` to prevent cache corruption between instances.
- **Cache Invalidation (Force Import)**: Programmatically delete the `.godot/imported/` directory to force the engine to re-evaluate modified global import settings.
- **Explicit Ownership**: Scene nodes MUST have their `owner` property set to the scene root, or they will be discarded during serialization.
- **Latency-Sensitive Multi-threading**: GPU interactions (textures, image data) must stay on the main thread to avoid pipeline stalls and deadlocks.

## Hardened Anti-Patterns (NEVER List)

- **NEVER** terminate or kill an interactive GUI Godot Editor opened by the user (`Stop-Process`/`taskkill`) just to run `--headless --import`; let the open editor scan/reimport in-process, or ask the user before running CLI `--import`. Only use `stop_project.py` against explicit headless/test PIDs spawned by automation.
- **NEVER** save runtime-generated UIDs headlessly; `ResourceSaver.save()` does NOT serialize UIDs in headless mode. Invoke `godot -e --headless --import` (using the `_console` binary when the GUI editor is closed) as a post-process.
- **NEVER** use `Resource.duplicate(true)` in Godot 4.4+; use `duplicate_deep(Resource.DEEP_DUPLICATE_ALL)` to prevent procedural state-bleed.
- **NEVER** hardcode `.tscn` or `.tres` extensions when a `uid://` reference is expected in exported binary builds; verify via `update_project_uids.py`.
- **NEVER** execute GPU-bound calls on secondary threads. Use `RenderingServer.call_on_render_thread()`.
- **NEVER** enable the Shader Baker for Dedicated Server builds; the headless backend ignores it.
- **NEVER** call `ResourceUID.set_id()` without calling `has_id()` first; it causes a fatal CLI crash.
- **NEVER** skip `RenderingServer.canvas_item_reset_physics_interpolation()` when programmatically moving low-level CanvasItems on their first frame; failure causes visual desync between rendering and physics systems.

## Expert Automation Workflows

> **Do NOT Load** the full script catalog for a single task. Load only the MANDATORY scripts named in the active workflow. Thin process wrappers (`launch_editor.py`, `run_project.py`, `stop_project.py`, `get_*`, `list_projects.py`) live in the appendix — do not preload them unless that exact CLI action is required.

### Workflow #1: The Hardened 2D Sprite & Collision Pipeline
**Purpose**: Automates the ingestion of 2D sprites/textures into production-ready scenes with `BitMap`-generated `CollisionPolygon2D` colliders.
- **MANDATORY — read before improvising CLI flags**: [load_sprite.py](scripts/load_sprite.py) -> [collision_generator.py](scripts/collision_generator.py) -> [save_scene.py](scripts/save_scene.py). Then run `godot -e --headless --import` (or [import_automator.py](scripts/import_automator.py)) — do not invent alternate flag orders.
- **Sequence**: `load_sprite.py` -> `collision_generator.py` -> `save_scene.py` -> headless `--import`.
- **Expert Defense**: Sets explicit `owner` for every `CollisionPolygon2D` and `Sprite2D`. Forces a final headless import to sync `.uid` metadata.
- **Failure modes / fallbacks**:
  - **UID missing after headless save**: Expected — `ResourceSaver` does not serialize UIDs headless. Fallback: re-run `--import`; if UIDs still missing, run [update_project_uids.py](scripts/update_project_uids.py) after import completes.
  - **Import hangs / never exits**: Script omitted `quit()`. Fallback: ensure `-s` scripts always call `quit()`; terminate stuck process via [stop_project.py](scripts/stop_project.py) and retry with `XDG_*` isolation.
  - **Empty CollisionPolygon2D**: Texture image has no alpha channel or is compressed/not yet imported. Fallback: run `--import` before `collision_generator.py`.

### Workflow #2: 2D TileMapLayer & NavigationPolygon Baking
**Purpose**: Generates procedural 2D tile layouts and bakes `NavigationRegion2D` polygons without shared resource state corruption between chunks.
- **MANDATORY — read before improvising**: [tilemap_generator.py](scripts/tilemap_generator.py) -> [navmesh_baker.py](scripts/navmesh_baker.py). Apply `duplicate_deep(Resource.DEEP_DUPLICATE_ALL)` between bake steps — do not use `duplicate(true)`.
- **Sequence**: `tilemap_generator.py` -> `duplicate_deep(ALL)` -> `navmesh_baker.py`.
- **Expert Defense**: Uses `duplicate_deep` to isolate `TileSet`/`NavigationPolygon` resources per chunk and runs `NavigationRegion2D.bake_navigation_polygon(false)` deterministically.
- **Failure modes / fallbacks**:
  - **Empty NavigationPolygon after bake**: `NavigationRegion2D` lacks `navigation_polygon` resource or child geometry is unowned. Fallback: assign a `NavigationPolygon` outline and verify tile physics/navigation layers in `TileSet`.
  - **Material/state bleed across chunks**: Used shallow duplicate. Fallback: re-bake with `DEEP_DUPLICATE_ALL` per chunk.
  - **Headless bake hang**: Missing `quit()` after bake. Fallback: add explicit `quit(0)` and isolate via `XDG_DATA_HOME` / `XDG_CONFIG_HOME`.

### Workflow #3: Production CI/CD & Force-Import Validation
**Purpose**: Validates cross-platform 2D/3D builds and ensures global project settings (VRAM compression) are strictly applied.
- **MANDATORY — read before improvising export flags**: [test_runner.py](scripts/test_runner.py) -> [profile_generator.py](scripts/profile_generator.py) -> [ci_export_prepper.gd](scripts/ci_export_prepper.gd) -> [ci_exporter.py](scripts/ci_exporter.py).
- **Sequence**: `rm -rf .godot/imported` -> `test_runner.py` -> `profile_generator.py` -> `ci_exporter.py`.
- **Expert Defense**: Forces full re-import to validate asset compression. Isolates CI runs via XDG variables. Injects secure keystore paths from environment variables.
- **Failure modes / fallbacks**:
  - **Export preset missing / wrong platform**: `export_presets.cfg` not mutated for the target. Fallback: run [ci_export_prepper.gd](scripts/ci_export_prepper.gd) headlessly before `--export-release`; verify preset name matches CI matrix.
  - **Hung headless CI (no exit)**: Script never called `quit()`. Fallback: always end `-s` scripts with `quit()`; treat non-zero hang as kill + retry with XDG isolation.
  - **UID / import validation fail after cache wipe**: Re-import incomplete. Fallback: re-run `--import`, then [update_project_uids.py](scripts/update_project_uids.py); do not export until import finishes cleanly.

### Workflow #4: 3D Asset Ingestion, CSG Bake & MeshLibrary Pipeline
**Purpose**: Converts raw glTF/GLB assets to `.tscn` with optional trimesh collision, bakes `CSGShape3D`/`CSGCombiner3D` greyboxes to static `MeshInstance3D` + collision (awaiting the settle frame), exports `MeshLibrary` resources for `GridMap`, and bakes `NavigationRegion3D` headlessly.
- **MANDATORY — read before improvising**: [gltf_processor.py](scripts/gltf_processor.py) -> [csg_optimizer.py](scripts/csg_optimizer.py) -> [export_mesh_library.py](scripts/export_mesh_library.py) -> [navmesh_baker.py](scripts/navmesh_baker.py) (`--mode 3d`).
- **Expert Defense**: Awaits `process_frame` before `CSGShape3D.bake_static_mesh()` (Manifold CSG settles one frame late), extracts `StaticBody3D`/`CollisionShape3D` shapes into `MeshLibrary.set_item_shapes()`, and sets explicit `owner` before `PackedScene.pack()`.
- **Failure modes / fallbacks**:
  - **Empty CSG bake**: CSG boolean dirty flags didn't settle before bake or mesh is non-manifold. Fallback: ensure `await process_frame` and manifold geometry.
  - **Empty `MeshLibrary` collisions**: Source `.tscn` lacks `StaticBody3D` + `CollisionShape3D` children under `MeshInstance3D`. Fallback: add collision hulls before running `export_mesh_library.py`.

---

## Automation & CI/CD Pipelines (Godot 4.8)

Professional Godot building requires a "Zero-Touch" philosophy for assets and binary exports.

### 1. Programmatic Asset Re-import
- **NEVER** manually select 500 textures to change their compression.
- Use `ConfigFile` to mutate `.import` files and `EditorFileSystem.reimport_files()` to trigger a batch update on the main thread safely.

### 2. Orphan Asset Detection (Slop Scan)
- **NEVER** trust `res://` is clean. Over time, deleted scenes leave behind orphaned textures and sounds that bloat the final build.
- Use `ResourceLoader.get_dependencies()` to recursively trace exactly which assets are linked to your "Main Scene" and flag anything else as slop.

### 3. Headless CI/CD Context
- Use `--headless --script` for versioning tasks (mutating `export_presets.cfg`) before running the final `--export-release`.
- **Tip**: Always call `quit()` at the end of a headless script, or your CI runner will hang indefinitely.

---

## Expert Pipeline Scripts (load on demand)

Primary automation scripts — open only when the matching workflow requires them.

### Scene, 2D & 3D Asset Pipelines
- **create_scene.py** / **add_node.py** / **load_sprite.py**: Programmatic 2D/3D scene tree builders.
- **collision_generator.py**: Generates `StaticBody2D`/`CollisionPolygon2D` (from `Texture2D` alpha bitmaps) or 3D collision hulls.
- **gltf_processor.py** / **csg_optimizer.py** / **export_mesh_library.py**: Headless 3D glTF->Collision ingestion, CSG->Static Mesh baking, and `MeshLibrary` export.
- **save_scene.py**: Safely packs and persists the current node tree to disk (set `owner` first).
- **navmesh_baker.py**: Executes headless `NavigationRegion2D` / `NavigationRegion3D` baking.
- **tilemap_generator.py**: Procedurally builds `TileMapLayer` grids from JSON data.
- **ui_assembler.py**: Constructs complex GUI (`Control`) layouts from standardized JSON structures.
- **orphan_asset_scanner.gd**: Recursive dependency tracer for identifying unused resources.

### CI / Import / Export Pipelines
- **ci_exporter.py**: Orchestrates multi-platform release exports headlessly.
- **ci_export_prepper.gd**: Headless versioning script for `export_presets.cfg`.
- **profile_generator.py**: Generates feature profiles for module-stripping optimization.
- **test_runner.py**: Executes headless unit and integration tests (GdUnit4/GUT/doctest).
- **import_automator.py** / **asset_reimport_utility.gd**: Batch import enforcement.
- **update_project_uids.py** / **get_uid.py**: UID sync after headless saves.
- **config_compiler.py**: Compiles JSON/CSV data into optimized `.cfg` config files.

### Appendix: Thin Process Wrappers (Do NOT preload)

Convenience CLI only — not expert pipeline prose. Load when you need that exact process action.

- **launch_editor.py** / **run_project.py** / **stop_project.py**: Editor/game process lifecycle.
- **get_debug_output.py** / **get_godot_version.py** / **get_project_info.py** / **list_projects.py**: Read-only project/process introspection.

## Reference

> Progressive disclosure: open Official Documentation links only when researching a specific API; load Related Skills when routing to a peer domain — do not preload the whole lattice.

### Official Documentation
- [Command line tutorial](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html) — `--headless`, `--path`, `-s`/`--script`, `--import`, and `--export-*` flags that every builder wrapper invokes.
- [Exporting projects](https://docs.godotengine.org/en/stable/tutorials/export/exporting_projects.html) — Export presets, CLI release/debug export flow, and why CI must mutate `export_presets.cfg` before `--export-release`.
- [Feature tags](https://docs.godotengine.org/en/stable/tutorials/export/feature_tags.html) — Custom/feature-profile tags used when stripping modules or gating CI smoke paths with `OS.has_feature`.
- [Exporting for dedicated servers](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_dedicated_servers.html) — Headless/server export constraints (no GPU bake assumptions) that pair with CI isolation via XDG vars.
- [Import process](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/import_process.html) — `.import` + `.godot/imported` lifecycle; why deleting imported cache forces project-wide revalidation.
- [Using TileMaps (TileMapLayer)](https://docs.godotengine.org/en/stable/tutorials/2d/using_tilemaps.html) — TileSet and `TileMapLayer` architecture for procedural 2D grid assembly.
- [Using NavigationMeshes (2D NavigationPolygon)](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationpolygons.html) — Headless 2D `NavigationPolygon` bake ownership and region setup.
- [BitMap](https://docs.godotengine.org/en/stable/classes/class_bitmap.html) — Alpha-to-polygon extraction used by `collision_generator.py`.
- [ResourceUID](https://docs.godotengine.org/en/stable/classes/class_resourceuid.html) — Safe `has_id`/`set_id`/`uid://` sync after headless saves (UIDs are not serialized by `ResourceSaver` headless).
- [ResourceSaver](https://docs.godotengine.org/en/stable/classes/class_resourcesaver.html) — Pack/save API for programmatic `.tscn` writes; ownership must be set before `PackedScene.pack`.
- [EditorFileSystem](https://docs.godotengine.org/en/stable/classes/class_editorfilesystem.html) — `reimport_files()` for batch import enforcement from `@tool` EditorScripts.

### Related Skills

#### Prerequisites
- [godot-project-foundations](../godot-project-foundations/SKILL.md) — Feature folders, `project.godot` metadata, and VCS ignores must exist before CLI launch/import/export automation.
- [godot-gdscript-mastery](../godot-gdscript-mastery/SKILL.md) — Headless `SceneTree` workers, typed Resources, and `quit()` lifecycle patterns used by every `-s` script.
- [godot-resource-data-patterns](../godot-resource-data-patterns/SKILL.md) — `PackedScene`, UID paths, and deep-duplicate rules that prevent procedural state-bleed across builder runs.

#### Complements
- [godot-version-migration](../godot-version-migration/SKILL.md) — CI / headless target engine bumps: hop-by-hop via the migration hub before baking against new APIs.
- [godot-export-builds](../godot-export-builds/SKILL.md) — Platform templates, codesign/keystore, and filter rules that sit on top of `ci_exporter.py` orchestration.
- [godot-tilemap-mastery](../godot-tilemap-mastery/SKILL.md) — `TileSet`/`TileMapLayer` authoring and layer conventions for scenes generated by `tilemap_generator.py`.
- [godot-3d-world-building](../godot-3d-world-building/SKILL.md) — CSG bake, `GridMap` `MeshLibrary`, and occlusion rules matching `csg_optimizer.py` and `export_mesh_library.py`.
- [godot-3d-materials](../godot-3d-materials/SKILL.md) — glTF PBR material import expectations before batch processing.
- [godot-navigation-pathfinding](../godot-navigation-pathfinding/SKILL.md) — Runtime 2D/3D agents and layer costs that consume polygons/navmeshes baked by `navmesh_baker.py`.
- [godot-ui-containers](../godot-ui-containers/SKILL.md) — Container layout rules that `ui_assembler.py` should emit instead of absolute Control positions.
- [godot-2d-physics](../godot-2d-physics/SKILL.md) — Collision layers and `CollisionPolygon2D` shapes generated by `collision_generator.py`.
- [godot-physics-3d](../godot-physics-3d/SKILL.md) — Jolt 3D layers and trimesh/convex shapes generated by `gltf_processor.py` and `csg_optimizer.py`.

#### Downstream / consumers
- [godot-testing-patterns](../godot-testing-patterns/SKILL.md) — GdUnit4/GUT integration suites launched through `test_runner.py` in CI after import/export steps.
- [godot-performance-optimization](../godot-performance-optimization/SKILL.md) — Escalate when orphan scans, import compression, or export size still miss budgets.
- [godot-gameplay-mechanics](../godot-gameplay-mechanics/SKILL.md) — Economy & Monte Carlo balance suites runnable via headless test scripts.
- [godot-debugging-profiling](../godot-debugging-profiling/SKILL.md) — Consume `get_debug_output.py` logs when headless imports/exports fail without a GUI.

#### Master
- [godot-master](../godot-master/SKILL.md) — Library router and domain index.

