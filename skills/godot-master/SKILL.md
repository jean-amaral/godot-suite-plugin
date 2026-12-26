---
name: godot-master
description: "Consolidated expert library for professional Godot 4.8+ 2D and 3D game and application development. Orchestrates 65 Domain Skills including `/grill-me godot-interview`, `criar-personagem` (Humanoit MCP 3D character creator), `TRELLIS.2` Q8 3D props/equipment (`trellis.cpp` Kaggle/Colab -> PBR .glb), Kimodo 3D animations, and the mandatory pre-production pipeline (Project Bibles & UI/UX Direction + Google Flow Master Catalog in .bibles/, optional external visual references in .references/, Free Assets Staging in .assets-downloads/), core 2D/3D engines, 27 genres, and 5 platforms. Use when: (1) starting a project via `/grill-me godot-interview` or planning (.bibles/ -> .assets-downloads/ -> feature-slice build), (2) designing game/app architecture or entities, (3) debugging performance or physics, (4) implementing TileMapLayer / AreaLight3D / Jolt Physics, (5) sourcing free assets, (6) optimizing draw calls or migrating to Godot 4.8. Keywords: Godot 4.8, godot-interview, grill-me, criar-personagem, humanoit, trellis2, trellis.cpp, props 3D, 2D, 3D, .bibles, .references, .assets-downloads, TileMapLayer, Jolt, godot-builder, godot-agent-vision, godot-master."
---

# Godot Master: Lead Architect Knowledge Hub (2D & 3D)

Every section earns its tokens by focusing on **Knowledge Delta** — the gap between what the base model already knows and what a senior Godot 2D/3D engineer knows from shipping real products.

## Library target — Godot 4.8+ (2D & 3D)

All Domain Skill mirrors target **Godot 4.8+** for **2D and 3D games and applications**. For **any engine version upgrade** (1.x/2.x legacy → 3→4 → hop-by-hop 4.x), use **[godot-version-migration](../godot-version-migration/SKILL.md)** — do not treat this hub as a migration changelog.

Cross-cutting 4.8 reminders while routing:
- **2D**: **TileMapLayer** (replaces deprecated `TileMap`), **Parallax2D** (replaces `ParallaxBackground`/`ParallaxLayer`), `CanvasItem.physics_interpolation_mode`, runtime `CanvasItem` editing in Game View, `AnimationMixer.advance(0)` (not `AnimatedSprite2D`), zero-alloc `PhysicsDirectSpaceState2D.*_into()` queries (`intersect_ray_into`, `intersect_shape_into`, etc.).
- **3D**: **AreaLight3D** (`area_size`, `area_normalize_energy`) / **Screen-Space Contact Shadows** (requires `rendering/lights_and_shadows/contact_shadow/enabled`) / **Multi-Bounce AO** / **LightmapGI.specular_intensity** → [3D Lighting](../godot-3d-lighting/SKILL.md); **TextureStreaming** (experimental, requires `rendering/textures/streaming/enabled`, `StreamedTexture2D`), **DrawableTexture2D**, `Image.compress` `profile` param (4.8 breaking) → [3D Materials](../godot-3d-materials/SKILL.md); native **`Trail3D`** (`LineBase3D`) → [Particles](../godot-particles/SKILL.md); **Jolt Physics 5.6+** default & zero-alloc `PhysicsDirectSpaceState3D.*_into()` → [3D Physics](../godot-physics-3d/SKILL.md) / [Raycasting & Queries](../godot-raycasting-queries/SKILL.md); **SkeletonModifier3D** / **IKModifier3D** / **LookAtModifier3D** (`is_interpolating()` fix in 4.8; replaces `SkeletonIK3D`) → [Animation Tree](../godot-animation-tree-mastery/SKILL.md).
- **Shared / Editor / Core (Godot 4.8 Stable)**: typed `Dictionary[K, V]` / `Array[T]`, **`FuzzySearch`** (experimental) in Core, **`EditorDock`** (`ScriptEditor` now inherits `EditorDock`; `EditorInterface.get_editor_main_screen()` deprecated; main-screen plugins convertible into docks + floating 2D/3D editor windows), **VisualShader node groups/subgraphs**, **native `Control` UI sound effects via Theme**, **automatic controller gyroscope calibration** (watch legacy manual calibration), **`ClassDB.can_instantiate()`** ignores global script classes (use `ProjectSettings.get_global_class_list()`), **GDScript doc admonitions** (`[note]`, `[warning]`, `[tip]`, `[important]`), **last-to-first batch child removal** speedup, Compatibility renderer **`Decal`** support, `ui_toggle_fullscreen` (`Alt+Enter`), new defaults (`gui/common/auto_focus_strategy = Balloon`, `ignore_joypad_on_unfocused_application = true`), **.NET 10.0+** (VS 2026) for C#, `RichTextLabel.ImageUnit` → [4.7→4.8 migration summary](../godot-version-migration/references/4.7-to-4.8.md).

---

## 🧠 Part 1: Expert Thinking Frameworks

### "Who Owns What?" — The Architecture Sanity Check
Before writing any system, answer these three questions for EVERY piece of state:
- **Who owns the data?** (The `StatsComponent` owns health, NOT the `CombatSystem`)
- **Who is allowed to change it?** (Only the owner via a public method like `apply_damage()`)
- **Who needs to know it changed?** (Anyone listening to the `health_changed` signal)

If you can't answer all three for every state variable, your architecture has a coupling problem. This is not OOP encapsulation — this is Godot-specific because the **signal system IS the enforcement mechanism**, not access modifiers.

### The Godot "Layer Cake"
Organize every feature into four layers. Signals travel UP, never down:
```
┌──────────────────────────────┐
│  PRESENTATION (UI / 2D VFX)  │  ← Listens to signals, never owns data
├──────────────────────────────┤
│  LOGIC (State Machines)      │  ← Orchestrates transitions, queries data
├──────────────────────────────┤
│  DATA (Resources / .tres)    │  ← Single source of truth, serializable
├──────────────────────────────┤
│  INFRASTRUCTURE (Autoloads)  │  ← Signal Bus, SaveManager, AudioBus
└──────────────────────────────┘
```
**Critical rule**: Presentation MUST NOT modify Data directly. Infrastructure speaks exclusively through signals. If a `Label` node is calling `player.health -= 1`, the architecture is broken.

### The Signal Bus Tiered Architecture
- **Global Bus (Autoload)**: ONLY for lifecycle events (`match_started`, `player_died`, `settings_changed`). Debugging sprawl is the cost — limit events to < 15.
- **Scoped Feature Bus**: Each feature folder has its own bus (e.g., `CombatBus` only for combat nodes). This is the compromise that scales.
- **Direct Signals**: Parent-child communication WITHIN a single scene. Never across scene boundaries.

### 🔗 The "Smart Interconnect" Mandate
Expert 2D systems are defined not by their isolation, but by their **Payload Synthesis**.
- **Physics → Performance**: `PhysicsServer2D` and `RenderingServer` (`canvas_item_*`) bypass `SceneTree` node overhead. Use for 1,000+ bullets or particles to achieve O(1) processing.
- **Animation → Physics**: `AnimationTree.get_root_motion_position()` converts animation displacement into 2D physics `velocity`, preventing foot sliding in complex movement.
- **Data → Reactivity**: Serialized `Resource` objects (like `Stats`) emit signals when modified, allowing UI to update automatically without tight coupling.
- **Asset → Spawning**: An O(1) Dictionary-based cache (preloaded during `ResourceLoader` async phases) prevents I/O hitches when spawning items or enemies.
- **Mobile → Visuals**: Prevent runtime frame-hitches by instantiating hidden 2D effects during loading screens to force GPU shader pipeline compilation.
- **Networking → Bandwidth**: Use bit-packing into `PackedByteArray` for 2D transform synchronization instead of JSON/Strings to keep packets under 100 bytes.
- **Genre Synthesis**:
    - `2D Shooter`: strictly use `intersect_ray()` (`PhysicsDirectSpaceState2D` + `PhysicsRayQueryParameters2D`) over `RayCast2D` nodes for high-frequency bullet/LOS queries.
    - `RPG`: Damage follows `base * pow(scaling, level)` to sustain end-game progression.
    - `RTS`: Moves 2D groups based on their Center of Mass with `Relative Offset` to preserve formation integrity.
    - `Metroidvania`: Uses `ResourceLoader.load_threaded_request()` for seamless 2D room swaps.
    - `Platformer`: Mandatory `Jump Buffering` (~0.15s) and `Coyote Time` for professional `CharacterBody2D` feel.
    - `Simulation`: `Tick Manager` batch processing; avoid per-entity `_process` to sustain thousands of units.
    - `Romance`: `Multi-Axial Affection` (Attraction, Trust, Comfort) to map complex narrative branching.
    - `Architecture`: `Signal Architecture` strictly follows `Signal Up, Call Down` to eliminate circular scene coupling.

---

## 🧭 Part 2: Architectural Decision Frameworks

### The Master Decision Matrix

| Scenario | Strategy | **MANDATORY** Skill Chain | Trade-off |
| :--- | :--- | :--- | :--- |
| **New Project Pre-Production** | Bibles → (Optional Refs) → Assets → Build | **READ**: [Project Bibles](../godot-project-bibles/SKILL.md) → [Free Assets](../godot-free-assets/SKILL.md) → [Foundations](../godot-project-foundations/SKILL.md). | Zero softlocks & visual drift; disciplined up-front work |
| **Rapid Prototype** | Event-Driven Mono | **READ**: [Foundations](../godot-project-foundations/SKILL.md) → [Autoloads](../godot-autoload-architecture/SKILL.md). **Do NOT load** genre or platform refs. | Fast start, spaghetti risk |
| **Complex 2D/3D RPG** | Component-Driven | **READ**: [Composition](../godot-composition/SKILL.md) → [States](../godot-state-machine-advanced/SKILL.md) → [RPG Stats](../godot-rpg-stats/SKILL.md). **Do NOT load** multiplayer or platform refs. | Heavy setup, infinite scaling |
| **3D Scene / Lighting / PBR** | Forward+ / ORM / GI | **READ**: [3D Lighting](../godot-3d-lighting/SKILL.md) → [3D Materials](../godot-3d-materials/SKILL.md) → [3D World Building](../godot-3d-world-building/SKILL.md). | GPU budget, bake vs dynamic GI |
| **3D FPS / Third-Person** | Jolt + SpringArm3D | **READ**: [3D Physics](../godot-physics-3d/SKILL.md) → [Camera Systems](../godot-camera-systems/SKILL.md) → [Shooter FPS](../godot-genres/references/genres/shooter-fps/guide.md). | Tight input/hitscan tuning |
| **2D ↔ 3D Port / 2.5D** | Dimension Bridge | **READ**: [Adapt 2D→3D](../godot-adapt-2d-to-3d/SKILL.md) or [Adapt 3D→2D](../godot-adapt-3d-to-2d/SKILL.md). | Re-author physics layers & cameras |
| **VR / OpenXR** | Comfort-First 90+ FPS | **READ**: [Platform VR](../godot-platforms/references/platforms/vr/guide.md) → [3D Physics](../godot-physics-3d/SKILL.md) → [Performance](../godot-performance-optimization/SKILL.md). | Strict 90 Hz & comfort gates |
| **Large Open World** | Resource-Streaming | **READ**: [Open World](../godot-genres/references/genres/open-world/guide.md) → [Tilemaps](../godot-tilemap-mastery/SKILL.md) / [3D World Building](../godot-3d-world-building/SKILL.md) → [Save/Load](../godot-save-load-systems/SKILL.md). Also load [Performance](../godot-performance-optimization/SKILL.md). | Complex I/O, chunk streaming management |
| **Server-Auth Multi** | Deterministic | **READ**: [Server Arch](../godot-server-architecture/SKILL.md) → [Multiplayer](../godot-multiplayer-networking/SKILL.md). **Do NOT load** single-player genre refs. | High latency, anti-cheat secure |
| **Mobile/Web Port** | Adaptive-Responsive | **READ**: [UI Containers](../godot-ui-containers/SKILL.md) → [Adapt Desk→Mobile](../godot-platforms/references/platforms/adapt-desktop-to-mobile/guide.md) → [Platform Mobile](../godot-platforms/references/platforms/mobile/guide.md). | UI complexity, broad reach |
| **Application / Tool** | App-Composition | **READ**: [App Composition](../godot-composition-apps/SKILL.md) → [Theming](../godot-ui-theming/SKILL.md). **Do NOT load** game-specific refs. | Different paradigm than games |
| **Romance / Dating Sim** | Affection Economy | **READ**: [Romance](../godot-genres/references/genres/romance/guide.md) → [Dialogue](../godot-dialogue-system/SKILL.md) → [UI Rich Text](../godot-ui-rich-text/SKILL.md). | High UI/Narrative density |
| **Secrets / Easter Eggs** | Intentional Obfuscation | **READ**: [Secrets](../godot-gameplay-mechanics/references/mechanics/mech-secrets/guide.md) → [Persistence](../godot-save-load-systems/SKILL.md). | Community engagement, debug risk |
| **Collection Quest** | Scavenger Logic | **READ**: [Collections](../godot-gameplay-mechanics/references/mechanics/loop-collection/guide.md) → [Tilemap Mastery](../godot-tilemap-mastery/SKILL.md). | Player retention, exploration drive |
| **Seasonal Event** | Runtime Injection | **READ**: [Easter Theming](../godot-gameplay-mechanics/references/mechanics/theme-easter/guide.md) → [UI Theming](../godot-ui-theming/SKILL.md). | Fast branding, no asset pollution |
| **Souls-like Mortality** | Risk-Reward Revival | **READ**: [Revival/Corpse Run](../godot-gameplay-mechanics/references/mechanics/mech-revival/guide.md) → [2D Physics](../godot-2d-physics/SKILL.md). | High tension, player frustration risk |
| **Wave-based Action** | Combat Pacing Loop | **READ**: [Waves](../godot-gameplay-mechanics/references/mechanics/loop-waves/guide.md) → [Combat](../godot-combat-system/SKILL.md). | Escalating tension, encounter design |
| **Balance / Difficulty / Economy Pacing** | Monte Carlo Balance Lab | **READ**: [Resources](../godot-resource-data-patterns/SKILL.md) → [Economy](../godot-economy-system/SKILL.md) → [Combat](../godot-combat-system/SKILL.md) / [RPG Stats](../godot-rpg-stats/SKILL.md) → [Monte Carlo Balancer](../godot-gameplay-mechanics/references/mechanics/monte-carlo-balancer/guide.md) → [Testing](../godot-testing-patterns/references/expert-testing-patterns.md). | Statistical rigor; abstract sim must calibrate vs headless Godot |
| **Survival Economy** | Harvesting Loop | **READ**: [Harvesting](../godot-gameplay-mechanics/references/mechanics/loop-harvest/guide.md) → [Inventory](../godot-inventory-system/SKILL.md). | Resource scarcity, loop persistence |
| **2D Racing / Speedrun** | Validation Loop | **READ**: [Time Trials](../godot-gameplay-mechanics/references/mechanics/loop-time-trial/guide.md) → [Input Buffer](../godot-input-handling/SKILL.md) → [Genre Racing](../godot-genres/references/genres/racing/guide.md). | High precision, ghost record drive |
| **2D Horror / Stealth** | Tension Management | **READ**: [Genre Horror](../godot-genres/references/genres/horror/guide.md) → [Genre Stealth](../godot-genres/references/genres/stealth/guide.md) → [Audio](../godot-audio-systems/SKILL.md). | Atmosphere, player vulnerability |
| **Card / Board Game** | Rule Enforcement | **READ**: [Genre Card Game](../godot-genres/references/genres/card-game/guide.md) → [Turn System](../godot-turn-system/SKILL.md). | Deterministic state, UI heavy |
| **Simulation / 2D RTS** | Batch Processing | **READ**: [Genre Simulation](../godot-genres/references/genres/simulation/guide.md) → [Genre RTS](../godot-genres/references/genres/rts/guide.md) → [Performance](../godot-performance-optimization/SKILL.md). | High unit counts, O(1) logic |
| **Mobile Touch Controls** | Native Joystick | **READ**: [Platform Mobile](../godot-platforms/references/platforms/mobile/guide.md) → [Adapt Desk→Mobile](../godot-platforms/references/platforms/adapt-desktop-to-mobile/guide.md). Use built-in virtual joystick (4.7+). | Less plugin dependency |
| **Addon / Asset Discovery** | Asset Store | **READ**: [Project Foundations](../godot-project-foundations/SKILL.md) → [Export Builds](../godot-export-builds/SKILL.md). Asset Store replaces Asset Library. | Beta store UI — verify licensing per addon |
| **Free 2D/3D Assets (`.assets-downloads/`)** | Free-Only Staging → Promote | **READ**: [Free Assets](../godot-free-assets/SKILL.md) → [3D Materials](../godot-3d-materials/SKILL.md) / [Tilemaps](../godot-tilemap-mastery/SKILL.md). Download to `.assets-downloads/`, log in `assets/CREDITS.md`. | Free-only sources (itch.io free, Kenney, Poly Haven, etc.); verify CC0/CC-BY |
| **Agent Eyes / Visual QA** | Capture → WebP → Rubric | **READ**: [Agent Vision](../godot-agent-vision/SKILL.md). Screenshot assets, window/region/screen, or TEMP editor bridge — then structured review. **Do NOT load** genre refs. | Host-side only; never Autoload / never leave staged addon |

### The "When NOT to Use a Node" Decision
One of the most impactful expert-only decisions. The Godot docs explicitly say "avoid using nodes for everything":

| Type | When to Use | Cost | Expert Use Case |
| :--- | :--- | :--- | :--- |
| **`Object`** | Custom data structures, manual memory management | Lightest. Must call `.free()` manually. | Custom 2D spatial hash grids, ECS-like data stores |
| **`RefCounted`** | Transient data packets, logic objects that auto-delete | Auto-deleted when no refs remain. | `DamageRequest`, `PathQuery`, `AbilityEffect` — logic packets that don't need the scene tree |
| **`Resource`** | Serializable data with Inspector support | Slightly heavier than RefCounted. Handles `.tres` I/O. | `ItemData`, `EnemyStats`, `DialogueLine` — any data a designer should edit in Inspector |
| **`Node` / `Node2D`** | Needs `_process`/`_physics_process`, needs to live in the 2D scene tree | Heaviest — SceneTree overhead per node. | Only for entities that need per-frame updates or 2D transforms |

**The expert pattern**: Use `RefCounted` subclasses for all logic packets and data containers. Reserve `Node2D` for things that must exist in the 2D canvas tree. This halves scene tree overhead for complex systems.

---

## 🔧 Part 3: Core Workflows

### Workflow 0: Official Project Production Lifecycle (Mandatory Order)
*Never skip straight to downloading random assets or coding gameplay scenes before the project direction is locked.*

1. **Phase 1 — Entrevista de Concepção & Bíblias do Projeto (`.bibles/` + `.project_brain/`):** **READ** [Project Bibles](../godot-project-bibles/SKILL.md) and run the pre-bible conception interview (`references/pre-bible-interview.md`), including a **dedicated character-conception stage** (appearance, sex/gender, age, race/species, outfit, personality, abilities, attacks, skills, dashes). Then define history/chronology, character sheets & palettes, scenario metrics/lighting/props, collectibles/documents/dialogues, puzzles & anti-softlock flags, **complete modern UI/UX screen & flow direction**, P0/P1/P2 asset inventory, and a **complete separated Google Flow Master Catalog (`19-catalogo-prompts-google-flow.md` / `05-*`)** optimized for **Nano Banana 3** in `asset_name + ultra-detailed prompt + Ingredients` format — covering **100% of Concept Art, Characters & all animations/attacks/skills/dashes (`2D`/`hybrid` sprite sheets), Props + animations, Backgrounds, Environment (trees/foliage/water + animations), VFX, and UI/UX**, keeping `.bibles/.gdignore`. Pass cross-consistency audit first.
2. **Phase 2 — Referências Visuais Externas (Opcional, `.references/`):** If the user generates visual references in Google Flow (Nano Banana 3 via `Ingredients`) from the Bibles, keep them isolated under `.references/` (with `.gdignore` + `.gitignore`) and review visually via `read_file` before sourcing/building.
3. **Phase 3 — Inbox / Staging Universal (`.assets-downloads/`) & Promoção Sob Demanda:** **READ** [Free Assets](../godot-free-assets/SKILL.md). **Everything created or downloaded** (Humanoit, TRELLIS.2 Q8, Kimodo, Google Flow, and free CC0/CC-BY packs) lands first in `<project>/.assets-downloads/` (with `.gdignore` + `.gitignore`). Never dump the whole folder into `res://assets/`: during each active Phase 4 slice, pull **only** the assets needed right now, optimize/retarget, and promote clean `snake_case` files into `res://assets/` with `CREDITS.md` (when applicable).
4. **Phase 4 — Construção & Validação Modular Por Partes (`Feature-Slice Lock`):** Never build multiple entities/systems in parallel without intermediate verification. Work **strictly one finished unit at a time** tracked in `.project_brain/MEMORY.md`: e.g., **Player** (100% done & validated) → **Enemy A** (done & validated) → **Boss** (done & validated) → **Scenario Block** (done & validated) → **UI/HUD** → **Integration**. For each slice, edit code/scenes directly (or generate complex `.tscn` via headless GDScript in `godot-builder`), verify with `Godot_v4.8_console.exe --headless --check-only`, capture prints via `godot-agent-vision`, run the 2D/3D auditors, and let the user quick-check feel/audio in `F5`/`F6` (never closing the user's open editor) before unlocking the next slice.

### Workflow 1: Professional Scaffolding
*From empty project to production-ready 2D container.*

**MANDATORY — READ ENTIRE FILE**: [Foundations](../godot-project-foundations/SKILL.md)
1. Organize by **Feature** (`/features/player/`, `/features/combat/`), not by class type. A `player/` folder contains the scene, script, resources, and tests for the player.
2. **READ**: [Signal Architecture](../godot-signal-architecture/SKILL.md) — Create `GlobalSignalBus` autoload with < 15 events.
3. **READ**: [GDScript Mastery](../godot-gdscript-mastery/SKILL.md) — Enable `untyped_declaration` warning in Project Settings → GDScript → Debugging.
4. Apply **[Project Templates](../godot-project-templates/SKILL.md)** for base `.gitignore`, export presets, and input map.
5. **Fluxo Direto (Código + CLI Headless + Prints)**: Trabalhe diretamente em `.gd`, `.tscn`, `.tres`, `.gdshader` e `project.godot`, usando o **[Builder](../godot-builder/SKILL.md)** (`Godot_v4.8_console.exe --headless`) para cenas complexas/bakes/validação e o **[Agent Vision](../godot-agent-vision/SKILL.md)** para conferência visual por prints.

> [!CAUTION] **Workflow 1 NEVER List**
> - **NEVER** use hardcoded `res://` paths in logic scripts when moving files frequently. Use `@export_file` or `@export` Resource references (backed by UIDs in Godot 4.4+/4.8+).
> - **NEVER** initialize children in `_init()`. The scene tree isn't ready. Use `_ready()` or `@onready`.
> - **NEVER** keep "Default" project settings for `Physics Ticks` without checking interpolation. Set to 60 for consistency, or enable 2D physics interpolation.
> - **NEVER** use `print()` in `_process()` for debugging; use the `Debugger` or `push_error()` to avoid frame-time spikes.

### Workflow 2: 2D Entity Orchestration
*Building modular, testable 2D characters.*

**MANDATORY Chain — READ ALL**: [Composition](../godot-composition/SKILL.md) → [State Machine](../godot-state-machine-advanced/SKILL.md) → [CharacterBody2D](../godot-characterbody-2d/SKILL.md) → [2D Animation](../godot-2d-animation/SKILL.md) or [Animation Tree](../godot-animation-tree-mastery/SKILL.md)
**Do NOT load** UI, Audio, or Save/Load references for entity work.

- The State Machine queries an `InputComponent`, never handles input directly. This allows AI/Player swap with zero refactoring.
- The State Machine ONLY handles transitions. Logic belongs in Components. `MoveState` tells `MoveComponent` to act, not the other way around.
- Every entity MUST pass the **F6 test**: pressing "Run Current Scene" (F6) must work without crashing. If it crashes, your entity has scene-external dependencies.

> [!CAUTION] **Workflow 2 NEVER List**
> - **NEVER** call `get_parent().do_thing()`. If the parent changes, the entity breaks. Emit a signal `request_action` instead.
> - **NEVER** use `_process` for `CharacterBody2D` movement. Use `_physics_process` to avoid jitter on variable-refresh-rate monitors.
> - **NEVER** hardcode animation names. Use a `StringName` constant (`&"idle"`, `&"run"`) to avoid allocation overhead.
> - **NEVER** use `get_node()` with fragile relative paths. Use `%UniqueName` or `@export` to survive tree refactoring.

### Workflow 3: Data-Driven Systems
*Connecting Combat, Inventory, Stats through Resources.*

**MANDATORY Chain — READ ALL**: [Resource Patterns](../godot-resource-data-patterns/SKILL.md) → [RPG Stats](../godot-rpg-stats/SKILL.md) → [Combat](../godot-combat-system/SKILL.md) → [Inventory](../godot-inventory-system/SKILL.md)

- Create ONE `ItemData.gd` extending `Resource`. Instantiate it as 100 `.tres` files instead of 100 scripts.
- The HUD NEVER references the Player directly. It listens for `player_health_changed` on the Signal Bus.
- Enable `resource_local_to_scene` on ALL per-instance `@export Resource` variables, or call `resource.duplicate()` in `_ready()`.

> [!CAUTION] **Workflow 3 NEVER List**
> - **NEVER** pass `Node` references in a global Signal Bus for long-term storage. Objects get freed; RIDs or IDs are safer.
> - **NEVER** modify a shared `.tres` resource at runtime without `.duplicate()` if other instances use it.
> - **NEVER** use `Array` for high-frequency search. Use `Dictionary[StringName, Variant]` keys for O(1) lookups.
> - **NEVER** use `float` for item counts or currency tracking; use `int` and scale for display.

### Workflow 4: Persistence Pipeline
**MANDATORY**: [Autoload Architecture](../godot-autoload-architecture/SKILL.md) → [Save/Load](../godot-save-load-systems/SKILL.md) → [Scene Management](../godot-scene-management/SKILL.md)

- Use dictionary-mapped serialization. Old save files MUST not corrupt when new fields are added — use `.get("key", default_value)`.
- For procedural 2D worlds: save the **Seed** plus a **Delta-List** of cell modifications, not the entire `TileMapLayer`. A 100MB world becomes a 50KB save.

> [!CAUTION] **Workflow 4 NEVER List**
> - **NEVER** save whole `Object` or `Node` instances. They contain transient pointers. Extract data into a `Dictionary` or custom `Resource`.
> - **NEVER** use `JSON` for data that needs native Godot typing (e.g., `Vector2`, `Vector2i`, `Color`) without explicit conversion, or use `var_to_bytes` / `ConfigFile`.
> - **NEVER** block the main thread for large auto-saves. Use `WorkerThreadPool` to serialize large dictionaries.
> - **NEVER** save to `res://` in an exported project; strictly use `user://` for persistent data.

### Workflow 5: 2D Performance Optimization
**MANDATORY**: [Debugging/Profiling](../godot-debugging-profiling/SKILL.md) → [Performance Optimization](../godot-performance-optimization/SKILL.md)

**Diagnosis-first approach** (NEVER optimize blindly):
1. **High Script Time** → Profile with built-in Profiler. Check if `_process` is being called on hundreds of nodes. Move to single-manager pattern or Server APIs (see Part 6).
2. **High 2D Draw Calls** → Use texture atlases, `TileMapLayer`, `MultiMeshInstance2D`, or `CanvasGroup` batching. Avoid unique `ShaderMaterial` duplicates per sprite (use `instance uniform` instead!).
3. **2D Physics Stutter** → Simplify `CollisionPolygon2D` to primitive `RectangleShape2D`/`CircleShape2D` where possible. Load [2D Physics](../godot-2d-physics/SKILL.md). Ensure movement runs in `_physics_process`.
4. **VRAM Overuse** → Use sprite sheets / texture atlases and proper import compression.
5. **Intermittent Frame Spikes** → Usually synchronous `load()`, shader compilation, or `NavigationPolygon` rebaking on the main thread. Use `ResourceLoader.load_threaded_request()` and async navigation baking.

> [!CAUTION] **Workflow 5 NEVER List**
> - **NEVER** use `get_nodes_in_group()` inside `_process` every frame on huge trees without caching when appropriate.
> - **NEVER** use `Area2D` for 1,000+ bullets. Use `PhysicsServer2D` or zero-allocation `PhysicsDirectSpaceState2D.intersect_shape_into()` / `intersect_ray_into()` (Godot 4.8+).
> - **NEVER** call `material.duplicate()` on hundreds of 2D sprites for hit-flash; use `set_instance_shader_parameter()` with `instance uniform` in `shader_type canvas_item`.
> - **NEVER** use `load()` in hot paths; strictly `preload` or use `ResourceLoader` for async loading.

### Workflow 6: Cross-Platform Adaptation
**MANDATORY**: [Input Handling](../godot-input-handling/SKILL.md) → [Platforms](../godot-platforms/references/platforms/desktop/guide.md)

- Use an `InputManager` autoload or `InputMap` actions. NEVER read `Input.is_key_pressed()` directly in gameplay code — it blocks controller and touch support.
- Mobile touch targets: minimum 44px physical size. Use `MarginContainer` with `DisplayServer.get_display_safe_area()` for notch/cutout devices.
- Web exports: Godot's `AudioServer` requires user interaction before first play (browser policy). Handle this with a "Click to Start" screen.

### Workflow 7: 2D Procedural Generation
**MANDATORY**: [Procedural Gen](../godot-procedural-generation/SKILL.md) → [Tilemap Mastery](../godot-tilemap-mastery/SKILL.md) → [Navigation](../godot-navigation-pathfinding/SKILL.md)

- ALWAYS use `FastNoiseLite` resource with a fixed `seed` for deterministic 2D generation.
- Always use `TileMapLayer` (never legacy `TileMap`). Batch terrain updates via `set_cells_terrain_connect()`.
- Never bake `NavigationPolygon` synchronously during gameplay frame ticks; use `NavigationRegion2D.bake_navigation_polygon(true)` (on thread).

### Workflow 8: Multiplayer Architecture
**MANDATORY — READ**: [Networking](../godot-multiplayer-networking/SKILL.md) → [Server Arch](../godot-server-architecture/SKILL.md)

- Client sends Input, Server calculates Outcome. The Client NEVER determines damage, 2D position deltas, or inventory changes.
- Use Client-Side Prediction with server reconciliation for `CharacterBody2D`: predict locally, correct from server snapshot.
- `MultiplayerSpawner` and `MultiplayerSynchronizer` handle replication in Godot 4. Configure them per scene, not globally.

### Workflow 9: Responsive UI & Expert Theming
**MANDATORY Chain**: [UI Containers](../godot-ui-containers/SKILL.md) → [UI Theming](../godot-ui-theming/SKILL.md) → [Rich Text](../godot-ui-rich-text/SKILL.md) → [Tweening](../godot-tweening/SKILL.md)

1. **The F6 Principle**: Every UI scene must be testable in isolation. Use `MOUSE_FILTER_STOP` only on interactive/background controls, `MOUSE_FILTER_PASS` or `IGNORE` on decorative wrappers.
2. **Breathing Room**: Use `add_theme_constant_override("separation", X)` or a project `Theme` over manual padding.
3. **Lifecycle Safety**: Never scroll to a new child on the same frame. `await get_tree().process_frame` before modifying `scroll_vertical`.
4. **Data Integration**: Use `Resource-to-UI` signal binding; UI nodes MUST be stateless projection layers.

### Workflow 10: 2D/3D Lighting, Particles, Materials & Shaders
**MANDATORY Chain**: [Particles](../godot-particles/SKILL.md) → [Shaders](../godot-shaders-basics/SKILL.md) → [3D Lighting](../godot-3d-lighting/SKILL.md) / [3D Materials](../godot-3d-materials/SKILL.md) / [2D Animation](../godot-2d-animation/SKILL.md)

1. **2D Lighting**: Combine `CanvasModulate` for ambient darkness with `PointLight2D` / `DirectionalLight2D` and `LightOccluder2D` for 2D shadows and SDF particle collision.
2. **3D Lighting & PBR**: Use `AreaLight3D` (Forward+) for soft rectangular emitters, enable Screen-Space Contact Shadows (`shadow_contact_shadows_allow`) on key directional/spot lights and Multi-Bounce AO (`multi_bounce_occlusion/enabled`) in Godot 4.8+, pack AO/Roughness/Metallic into `orm_texture`, use `StreamedTexture2D` + `TextureStreaming` for heavy 3D worlds (never on `Decal` slots), and budget shadowed Omni/Spot lights within the clustered shadow atlas.
3. **VFX & 3D Trails**: Use native **`Trail3D`** (Godot 4.8+) for continuous 3D weapon slashes and projectile ribbons; use `GPUParticles2D`/`GPUParticles3D.finished` over Timers, re-trigger pooled emitters with `restart()`, and configure `visibility_rect` / `visibility_aabb`.
4. **Batch-Safe Shaders**: Use `instance uniform` + `set_instance_shader_parameter()` on both `canvas_item` (2D hit-flash) and `spatial` (3D tint/dissolve) shaders instead of duplicating materials per instance.

### Workflow 11: 3D World Building, Physics & Ragdolls (Jolt)
**MANDATORY Chain**: [3D World Building](../godot-3d-world-building/SKILL.md) → [3D Physics](../godot-physics-3d/SKILL.md) → [Camera Systems](../godot-camera-systems/SKILL.md)

1. **Greybox → Static Mesh**: Prototype with `CSGCombiner3D`, wait one frame (`await get_tree().process_frame`), bake to static `MeshInstance3D` + collision, and strip live CSG before shipping.
2. **GridMap & Collision**: Verify `mesh_library.get_item_shapes(idx)` is non-empty and bake `NavigationRegion3D` explicitly.
3. **3D Characters & Ragdolls**: Drive `CharacterBody3D` via camera-relative XZ + `Basis`/`Quaternion` (avoid Euler gimbal lock), use `SpringArm3D` with a world collision mask, prefer zero-alloc `PhysicsDirectSpaceState3D.*_into()` queries in hot loops (Godot 4.8+), and manage ragdolls via `PhysicalBoneSimulator3D` and skeletal IK via `SkeletonModifier3D`/`IKModifier3D`/`LookAtModifier3D` (not deprecated `SkeletonIK3D`).

---

## 🚫 Part 4: The Expert 2D & 3D NEVER List

1. **NEVER use legacy `TileMap` or `ParallaxBackground`/`ParallaxLayer`** — Deprecated in Godot 4.3+. Always use `TileMapLayer` and `Parallax2D`.
2. **NEVER call `advance(0)` on `AnimatedSprite2D`** — `advance(0)` is a method on `AnimationMixer` (`AnimationPlayer` / `AnimationTree`). On `AnimatedSprite2D`, use `set_frame_and_progress(frame, progress)`.
3. **NEVER call `set_velocity()` on `NavigationAgent2D` or `NavigationAgent3D`** — Assign `nav_agent.velocity = desired_velocity` directly (or `set_velocity_forced()` on teleport).
4. **NEVER use deprecated `SkeletonIK3D` or call `physical_bones_start_simulation()` directly on `Skeleton3D`** — Use `SkeletonModifier3D` / `IKModifier3D` (`TwoBoneIK3D`, `FABRIK3D`, `LookAtModifier3D`) and `PhysicalBoneSimulator3D` (Godot 4.6/4.7+/4.8+).
5. **NEVER ship live `CSGCombiner3D` / `CSGShape3D` nodes or interpolate 3D Euler `rotation`** — Wait one frame (`await get_tree().process_frame`), bake CSG to static `MeshInstance3D` + collision, and use `Quaternion` / `Basis` for 3D orientation.
6. **NEVER forget `free_rid()` for `PhysicsServer2D/3D`, `RenderingServer`, or `NavigationServer2D/3D` RIDs** — Server RIDs are not reference-counted and leak if omitted in `_exit_tree()`.
7. **NEVER use `get_tree().root.get_node("...")`** — Absolute paths break when ANY ancestor is renamed or reparented. Use `%UniqueNames`, `@export`, or signal-based discovery.
8. **NEVER use `load()` inside a loop or `_process`** — Synchronous disk read blocks the main thread. Use `preload()` for small assets or `ResourceLoader.load_threaded_request()`.
9. **NEVER `queue_free()` on `RefCounted` or `Resource`** — `queue_free()` is exclusively for `Node` subclasses; `RefCounted` frees automatically when unreferenced.
10. **NEVER put gameplay logic in `_draw()`** — Mutating game state inside `_draw()` causes race conditions with `_physics_process`.
11. **NEVER use `Area2D` / `Area3D` for 1000+ overlapping projectiles** — Use `ShapeCast2D/3D`, zero-allocation `PhysicsDirectSpaceState2D/3D.intersect_shape_into()` / `intersect_ray_into()` (Godot 4.8+), or `PhysicsServer2D/3D` for bullet-hell patterns.
12. **NEVER mutate external state from a component** — Components emit signals UP; parents call methods DOWN.
13. **NEVER use `await` in `_physics_process`** — `await` yields execution and causes overlapping physics coroutines every frame.
14. **NEVER use `String` keys in hot-path dictionary lookups** — Use `StringName` (`&"key"`) or enums for O(1) pointer comparisons.
15. **NEVER scale `CollisionShape2D` or `CollisionShape3D` nodes non-uniformly** — Modify the underlying `Shape2D` / `Shape3D` resource dimensions (`size`, `radius`, `height`) instead of scaling the node transform.
16. **NEVER apply gravity while `is_on_floor()` is true on `CharacterBody2D` / `CharacterBody3D`** — Causes micro-jitter and breaks floor snapping.
17. **NEVER forget to disconnect lambdas connected to persistent signals** — Capturing lambdas keep captured references alive and fire on freed nodes unless disconnected in `_exit_tree()`.
18. **NEVER pass untrusted strings to `str_to_var()` or enable `allow_objects` on untrusted saves** — Even in Godot 4.8, `str_to_var()` still deserializes `Object(...)` instances (RCE risk); serialize plain Dictionaries/JSON/`ConfigFile` or `FileAccess.get_var(false)`.

---

## 📊 Part 5: 2D & 3D Performance Budgets (Concrete Numbers)

| Metric | Mobile 2D/3D Target | Desktop 2D Target | Desktop 3D Target | Expert Note |
| :--- | :--- | :--- | :--- | :--- |
| **Draw Calls** | < 100 | < 300 | < 1,000 | Atlases, `TileMapLayer`, `MultiMeshInstance2D/3D`, ORM, and `instance uniform` |
| **Texture VRAM** | < 256MB | < 1GB | < 4GB | Pack spritesheets & ORM maps; `StreamedTexture2D` + `TextureStreaming` (4.8+) |
| **Script Time** | < 3ms per frame | < 6ms per frame | < 6ms per frame | Move 1,000+ entity loops to `PhysicsServer2D/3D` / `RenderingServer` |
| **Physics Bodies** | < 200 active | < 1,000 active | < 1,000 active | Use `PhysicsServer2D/3D` direct API & `*_into()` zero-alloc queries (4.8+) |
| **GPU Particles** | < 1,500 total | < 8,000 total | < 50,000 total | `GPUParticles2D/3D` & `Trail3D` (4.8+), configure `visibility_rect` / `visibility_aabb` |
| **Shadowed Lights (3D)** | 1 Dir, 0–1 Omni | N/A | 1 Dir, 3–5 Omni, 2–4 Spot | Clustered shadow atlas budget; Contact Shadows on key lights only |
| **Audio Buses** | < 8 simultaneous | < 32 simultaneous | < 32 simultaneous | Use [Audio Systems](../godot-audio-systems/SKILL.md) bus routing + voice pooling |
| **Save File Size** | < 1MB | < 20MB | < 20MB | Seed + Delta pattern for procedural worlds |
| **Scene Load Time** | < 300ms | < 1s | < 2s | `ResourceLoader.load_threaded_request()` |

---

## ⚙️ Part 6: 2D & 3D Server APIs — The Expert Performance Escape Hatch

When the scene tree becomes a bottleneck in bullet-hells, survivor-likes, or massive 2D/3D simulations, bypass it using Godot's low-level Server APIs:
- **10K+ rendered 2D sprites**: Use `RenderingServer.canvas_item_create()` with RIDs or `MultiMeshInstance2D` instead of 10,000 `Sprite2D` nodes.
- **10K+ rendered 3D props/units**: Use `MultiMeshInstance3D` or `RenderingServer.instance_create()` instead of thousands of `MeshInstance3D` nodes.
- **Bullet-hell / swarm collision (2D & 3D)**: Use `PhysicsServer2D` / `PhysicsServer3D` body/area RIDs or zero-allocation `PhysicsDirectSpaceState2D/3D.*_into()` queries instead of `Area2D` / `Area3D` nodes — and always call `free_rid()` in `_exit_tree()`.

```gdscript
# 2D: Create server-side canvas item (NO Node2D overhead)
var ci_rid: RID = RenderingServer.canvas_item_create()
RenderingServer.canvas_item_set_parent(ci_rid, get_canvas_item())

# CRITICAL: Keep resource references alive. RIDs don't count as references.
var texture: Texture2D = preload("res://sprite.png")
RenderingServer.canvas_item_add_texture_rect(
	ci_rid,
	Rect2(-texture.get_size() * 0.5, texture.get_size()),
	texture.get_rid()
)
```

```gdscript
# 3D: Create server-side visual instance (NO Node3D overhead)
var instance_rid: RID = RenderingServer.instance_create()
RenderingServer.instance_set_base(instance_rid, mesh.get_rid())
RenderingServer.instance_set_scenario(instance_rid, get_world_3d().scenario)
RenderingServer.instance_set_transform(instance_rid, Transform3D(Basis(), pos))
# In _exit_tree(): RenderingServer.free_rid(instance_rid)
```

---

## 📂 Part 7: Complete Module Directory (65 Skills)

### Pre-Production & Free Assets
[Godot Interview (/grill-me)](../godot-interview/SKILL.md) | [Project Bibles (.bibles/)](../godot-project-bibles/SKILL.md) | [Criar Personagem (Humanoit MCP)](../criar-personagem/SKILL.md) | [Free Assets (.assets-downloads/)](../godot-free-assets/SKILL.md)

### Architecture, Foundation & Reverse Engineering
[Foundations](../godot-project-foundations/SKILL.md) | [Composition](../godot-composition/SKILL.md) | [App Composition](../godot-composition-apps/SKILL.md) | [Signals](../godot-signal-architecture/SKILL.md) | [Autoloads](../godot-autoload-architecture/SKILL.md) | [States](../godot-state-machine-advanced/SKILL.md) | [Resources](../godot-resource-data-patterns/SKILL.md) | [Templates](../godot-project-templates/SKILL.md) | [Analyst](../godot-analyst/SKILL.md) | [Auditor](../godot-auditor/SKILL.md) | [Builder](../godot-builder/SKILL.md) | [GDAS Reader](../gdas-reader/SKILL.md) | [REA](../godot-rea/SKILL.md) | [Version Migration](../godot-version-migration/SKILL.md)

### GDScript & Testing
[GDScript Mastery](../godot-gdscript-mastery/SKILL.md) | [Testing Patterns](../godot-testing-patterns/SKILL.md) | [Debugging/Profiling](../godot-debugging-profiling/SKILL.md) | [Performance Optimization](../godot-performance-optimization/SKILL.md)

### 2D Core & Physics
[2D Animation](../godot-2d-animation/SKILL.md) | [2D Physics](../godot-2d-physics/SKILL.md) | [CharacterBody2D](../godot-characterbody-2d/SKILL.md) | [Tilemaps (TileMapLayer)](../godot-tilemap-mastery/SKILL.md)

### 3D Core, Physics, Rendering & Adaptation
[3D Lighting (AreaLight3D/Contact Shadows/GI)](../godot-3d-lighting/SKILL.md) | [3D Materials (PBR/ORM/TextureStreaming)](../godot-3d-materials/SKILL.md) | [3D World Building (GridMap/CSG)](../godot-3d-world-building/SKILL.md) | [3D Physics (Jolt/Ragdolls)](../godot-physics-3d/SKILL.md) | [Adapt 2D → 3D](../godot-adapt-2d-to-3d/SKILL.md) | [Adapt 3D → 2D](../godot-adapt-3d-to-2d/SKILL.md)

### Shared Rendering, Camera, Animation, Navigation & Audio (2D & 3D)
[Camera Systems (2D/3D)](../godot-camera-systems/SKILL.md) | [Particles & Trail3D (2D/3D)](../godot-particles/SKILL.md) | [Shaders (Canvas/Spatial)](../godot-shaders-basics/SKILL.md) | [Animation Player](../godot-animation-player/SKILL.md) | [Animation Tree](../godot-animation-tree-mastery/SKILL.md) | [Tweening](../godot-tweening/SKILL.md) | [Navigation/Pathfinding (2D/3D)](../godot-navigation-pathfinding/SKILL.md) | [AI Navigation](../godot-ai-navigation/SKILL.md) | [Raycasting & Queries (2D/3D)](../godot-raycasting-queries/SKILL.md) | [Procedural Generation (2D/3D)](../godot-procedural-generation/SKILL.md) | [Audio Systems (2D/3D)](../godot-audio-systems/SKILL.md)

### Gameplay Mechanics
[Abilities](../godot-ability-system/SKILL.md) | [Combat](../godot-combat-system/SKILL.md) | [Dialogue](../godot-dialogue-system/SKILL.md) | [Economy](../godot-economy-system/SKILL.md) | [Inventory](../godot-inventory-system/SKILL.md) | [Questing](../godot-quest-system/SKILL.md) | [RPG Stats](../godot-rpg-stats/SKILL.md) | [Turn System](../godot-turn-system/SKILL.md) | [Scene Transitions](../godot-scene-management/SKILL.md) | [Save/Load](../godot-save-load-systems/SKILL.md) | [Gameplay Loops & Mechanics](../godot-gameplay-mechanics/SKILL.md)

### UI, UX, Visual QA & Vision
[UI Containers](../godot-ui-containers/SKILL.md) | [Rich Text](../godot-ui-rich-text/SKILL.md) | [Theming](../godot-ui-theming/SKILL.md) | [Input Handling](../godot-input-handling/SKILL.md) | [Agent Vision](../godot-agent-vision/SKILL.md)

### Connectivity, Platforms & 27 Genres
[Multiplayer](../godot-multiplayer-networking/SKILL.md) | [Server Logic](../godot-server-architecture/SKILL.md) | [Export Builds](../godot-export-builds/SKILL.md) | [Platforms (Desktop/Mobile/Web/Console/VR)](../godot-platforms/SKILL.md) | [27 Game Genres (2D & 3D/FPS)](../godot-genres/SKILL.md)

---

## Reference
- [Godot 4.8 Official Documentation](https://docs.godotengine.org/en/latest/)
- [Godot 4.8 Migration Guide](https://docs.godotengine.org/en/latest/tutorials/migrating/upgrading_to_godot_4.8.html)
