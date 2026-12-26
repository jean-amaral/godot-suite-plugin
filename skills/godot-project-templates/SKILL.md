---
name: godot-project-templates
description: "Navigation skill for 2D/3D genre project scaffolds: pick platformer/RPG/2D-shooter/FPS-3D (or other genre) then load matching template scripts and route gameplay fill to godot-genres. Use when bootstrapping architecture, bootstrap order, pause modes, PCK DLC, or feature tags — not for pasting controller/inventory recipes. Keywords: project templates, bootstrap, Subsystem Locator, PCK, feature tags, PROCESS_MODE_ALWAYS, genre scaffold."
---

# Project Templates (Navigation)

Scaffold architecture, then **adapt** — never dump genre tutorials into the project verbatim.

## NEVER Do (Expert Anti-Patterns)

### Directory & Scaffolding
- **NEVER hardcode scene paths** in dozens of call sites — AutoLoad constants or a scene registry.
- **NEVER skip `.gdignore` for designer asset drops** outside import pipelines.
- **NEVER copy-paste templates as-is** — Understand structure, then adapt (see checklist below).

### Architecture & Lifecycle
- **NEVER use `get_tree().paused` without process-mode groups** — Pause menus need `PROCESS_MODE_ALWAYS`. **Why:** pausing the tree freezes `_process` on menu nodes too, so buttons never receive input; set gameplay to `INHERIT` (paused) and menu/HUD to `ALWAYS` via [base_menu.gd](scripts/base_menu.gd) or explicit `process_mode` on the pause root.
- **NEVER skip virtual lifecycle hooks** on base classes — Prefer `_initialize_*()` over brittle `_ready()` overrides.
- **NEVER rely on monolithic God singletons** — Signal Bus or **Subsystem Locator**.

### Platform & UI
- **NEVER skip cursor confinement / release in 2D twin-stick scaffolds** — Provide `ui_cancel` release when using `Input.MOUSE_MODE_CONFINED_HIDDEN`.
- **NEVER use floating-point constants for UI layout** — Anchors/containers.
- **NEVER ignore i18n translation context** — Disambiguate strings in `tr()` / contexts.

### Performance
- **NEVER load massive levels synchronously** — `ResourceLoader.load_threaded_request()`.

---

## Golden Path

0. **Bootstrap** — **MANDATORY** [bootstrap_config.gd](scripts/bootstrap_config.gd): config/network before audio/UI (do not rely on accidental Autoload order).
1. Pick a genre row below → load listed scripts only.
2. Rename project, register locator/bootstrap, configure Input Map.
3. Open [godot-genres](../godot-genres/SKILL.md) for gameplay systems.

**Platformer end-to-end:** row 1 scripts → [godot-genres](../godot-genres/SKILL.md) (platformer movement; template `base_level` + state machine for scene flow). **Do NOT** paste movement/inventory recipes from this skill.

## Genre Router → Scripts

> **MANDATORY**: Choose a genre row, load the listed scripts, then open [godot-genres](../godot-genres/SKILL.md) for gameplay systems. **Do NOT** paste inline controllers or inventory managers from memory.

| Genre intent | Load these template scripts (MANDATORY) | Fill gameplay via |
| :--- | :--- | :--- |
| 2D/3D platformer | [base_game_manager.gd](scripts/base_game_manager.gd), [base_level.gd](scripts/base_level.gd), [base_actor.gd](scripts/base_actor.gd), [scene_state_machine.gd](scripts/scene_state_machine.gd), [state_machine_node.gd](scripts/state_machine_node.gd) | [godot-genres](../godot-genres/SKILL.md) |
| Top-down / action RPG | Same bases + [subsystem_locator.gd](scripts/subsystem_locator.gd), [base_menu.gd](scripts/base_menu.gd) | [godot-genres](../godot-genres/SKILL.md) |
| 2D twin-stick / 3D FPS shooter | Bases + [multi_platform_input.gd](scripts/multi_platform_input.gd), [platform_feature_config.gd](scripts/platform_feature_config.gd) | [godot-genres](../godot-genres/SKILL.md) |
| Any genre + DLC packs | [modular_dlc_loader.gd](scripts/modular_dlc_loader.gd) | [godot-genres](../godot-genres/SKILL.md) + [godot-export-builds](../godot-export-builds/SKILL.md) |
| Cross-platform input/features | [multi_platform_input.gd](scripts/multi_platform_input.gd), [platform_feature_config.gd](scripts/platform_feature_config.gd) | [godot-input-handling](../godot-input-handling/SKILL.md) |
| Threaded level streaming | [level_steamer_manager.gd](scripts/level_steamer_manager.gd) | [godot-scene-management](../godot-scene-management/SKILL.md) |
| Accessibility TTS | [accessibility_tts_manager.gd](scripts/accessibility_tts_manager.gd) | Project foundations / UI skills |

Folder-by-feature skeleton (all genres): `entities/<name>/`, `levels/` or `maps/`, `ui/`, `autoloads/` or locator-registered systems, `resources/`. Details belong in the genre consumer skill — not duplicated here.

---

## Architecture Deltas (keep in this skill)

### Subsystem Locator vs God Autoload
Prefer [subsystem_locator.gd](scripts/subsystem_locator.gd) for modular registration; keep a thin bootstrap Autoload only.

### Bootstrap order
**MANDATORY** [bootstrap_config.gd](scripts/bootstrap_config.gd) (or equivalent): critical systems (config/network) before audio/UI. Do not rely on accidental Project Settings Autoload order alone.

### Pause modes
Gameplay tree pauses; UI/pause menu nodes use `PROCESS_MODE_ALWAYS`. Wire via [base_menu.gd](scripts/base_menu.gd).

### PCK / DLC
**MANDATORY** [modular_dlc_loader.gd](scripts/modular_dlc_loader.gd) for `ProjectSettings.load_resource_pack()` mounts — never hand-roll path hacks in gameplay code.

### Feature tags
**MANDATORY** [platform_feature_config.gd](scripts/platform_feature_config.gd) for `OS.has_feature()` / export-tag forks (mobile, low_end, dedicated_server).

---

## Adapt-Not-Copy Checklist

Map each template piece to a consumer skill before writing gameplay code:

| Template piece | Adapt into |
| :--- | :--- |
| `base_actor` / state machine nodes | Genre movement/combat skill ([godot-genres](../godot-genres/SKILL.md)) + [godot-state-machine-advanced](../godot-state-machine-advanced/SKILL.md) |
| `base_game_manager` signals | [godot-autoload-architecture](../godot-autoload-architecture/SKILL.md) / [godot-signal-architecture](../godot-signal-architecture/SKILL.md) |
| Level streamer | [godot-scene-management](../godot-scene-management/SKILL.md) |
| Input / feature config | [godot-input-handling](../godot-input-handling/SKILL.md) + [godot-platforms](../godot-platforms/SKILL.md) |
| Menus / HUD shells | [godot-ui-containers](../godot-ui-containers/SKILL.md) |
| Export / CI / PCK | [godot-export-builds](../godot-export-builds/SKILL.md) |

**Usage:** pick genre row → load scripts → rename project → register locator/bootstrap → configure Input Map → open [godot-genres](../godot-genres/SKILL.md) for systems — do not paste stock controller/inventory recipes from this skill.

## Deep dive (load on demand)

Platformer/RPG/2D-Shooter directory trees, input map template, CI export YAML, PCK mount, bootstrap priority — [references/genre-template-scaffolds.md](references/genre-template-scaffolds.md).

## Reference

> Progressive disclosure: open Official Documentation links only when researching a specific API; load Related Skills when routing to a peer domain — do not preload the whole lattice.

### Official Documentation
- [Project organization](https://docs.godotengine.org/en/stable/tutorials/best_practices/project_organization.html) — Feature-folder layouts, `.gdignore`, and VCS hygiene that genre boilerplates should bake in from day one.
- [Scene organization](https://docs.godotengine.org/en/stable/tutorials/best_practices/scene_organization.html) — Ownership boundaries for `entities/`, `levels/`, and UI scenes so templates stay refactor-safe.
- [Singletons (Autoload)](https://docs.godotengine.org/en/stable/tutorials/scripting/singletons_autoload.html) — Registering lean GameManager / Audio / SceneTransitioner services that survive scene changes.
- [Autoloads versus regular nodes](https://docs.godotengine.org/en/stable/tutorials/best_practices/autoloads_versus_regular_nodes.html) — When a Subsystem Locator or scene-local node beats a monolithic God singleton.
- [Background loading](https://docs.godotengine.org/en/stable/tutorials/io/background_loading.html) — `ResourceLoader.load_threaded_*` patterns used by level streamer templates.
- [Pausing games](https://docs.godotengine.org/en/stable/tutorials/scripting/pausing_games.html) — Process modes so pause menus stay alive while gameplay freezes.
- [Multiple resolutions](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html) — Stretch mode/aspect defaults (`canvas_items` / `expand`) every new project template should document.
- [Feature tags](https://docs.godotengine.org/en/stable/tutorials/export/feature_tags.html) — `OS.has_feature()` profiles for mobile/PC/server overrides in platform config templates.
- [Exporting packs (PCK)](https://docs.godotengine.org/en/stable/tutorials/export/exporting_pcks.html) — Modular DLC / patch mounts via `ProjectSettings.load_resource_pack()`.
- [Using controllers and gamepads](https://docs.godotengine.org/en/stable/tutorials/inputs/controllers_gamepads_joysticks.html) — Default Input Map actions and deadzone tuning for multi-platform templates.
- [Text-to-speech](https://docs.godotengine.org/en/stable/tutorials/audio/text_to_speech.html) — DisplayServer TTS hooks for accessibility manager scaffolding.
- [Internationalizing games](https://docs.godotengine.org/en/stable/tutorials/i18n/internationalizing_games.html) — Translation contexts so UI strings in menus/HUD avoid ambiguous keys.

### Related Skills

#### Prerequisites
- [godot-project-foundations](../godot-project-foundations/SKILL.md) — Folder hygiene, naming, and import basics before copying a genre skeleton into a real repo.
- [godot-gdscript-mastery](../godot-gdscript-mastery/SKILL.md) — Typed base classes, virtual hooks, and signal style used by every template script here.

#### Complements
- [godot-autoload-architecture](../godot-autoload-architecture/SKILL.md) — Boot order and ownership rules once BootstrapConfig / GameManager Autoloads leave the template stage.
- [godot-scene-management](../godot-scene-management/SKILL.md) — Production scene swaps and load queues that deepen the level streamer boilerplate.
- [godot-input-handling](../godot-input-handling/SKILL.md) — Full action maps, device routing, and remapping beyond MultiPlatformInput scaffolding.
- [godot-state-machine-advanced](../godot-state-machine-advanced/SKILL.md) — Hierarchical / visual FSM patterns that extend SceneStateMachine and StateMachineNode.
- [godot-export-builds](../godot-export-builds/SKILL.md) — Export presets, VRAM compression, and CI headless flags assumed by Standard-Export-Presets templates.
- [godot-signal-architecture](../godot-signal-architecture/SKILL.md) — Typed EventBus patterns when templates grow past direct GameManager signals.
- [godot-ui-containers](../godot-ui-containers/SKILL.md) — Anchor/container layouts for BaseMenu and HUD scenes instead of floating-point pixel drift.
- [godot-platforms](../godot-platforms/SKILL.md) — Touch, safe-area, and mobile feature-tag profiles that PlatformFeatureConfig only stubs.

#### Downstream / consumers
- [godot-genres](../godot-genres/SKILL.md) — Fills the 2D platformer, top-down action RPG, and 2D shooter directory skeletons with movement, combat, inventory, and level flow.

#### Master
- [godot-master](../godot-master/SKILL.md) — Library router and mirrored module entry for cross-skill discovery.
