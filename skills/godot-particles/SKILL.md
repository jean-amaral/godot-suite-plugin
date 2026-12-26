---
name: godot-particles
description: "Expert blueprint for GPU particle systems and native 3D trails (explosions, magic effects, weather, ribbons/trails) using GPUParticles2D/3D, Trail3D (Godot 4.8+), ParticleProcessMaterial, gradients, sub-emitters, and custom shaders. Use when creating VFX, environmental effects, or visual feedback. Keywords GPUParticles2D, GPUParticles3D, Trail3D, LineBase3D, ParticleProcessMaterial, emission_shape, color_ramp, sub_emitter, one_shot."
---
## NEVER Do in Particle Systems

- **NEVER use `amount_ratio` to optimize performance dynamically** — It does not save GPU memory or improve processing; the full `amount` is still allocated. Change the `amount` property directly instead.
- **NEVER use CPUParticles2D for performance-critical effects on Desktop** — Use GPUParticles unless targeting low-end mobile with no GPU support. However, use CPUParticles2D if you need Physics Interpolation for smooth trails on moving bodies in 2D.
- **NEVER set `preprocess` to extremely high values** — High values (e.g., 60s) will force the GPU to simulate thousands of frames in a single render tick, potentially causing an immediate GPU crash.
- **NEVER leave `visibility_aabb` unconfigured for large systems** — Incorrect AABBs cause frustum culling errors (particles popping out) and break LOD calculations. Generate AABBs using the editor toolbar.
- **NEVER enable turbulence on Mobile/Web without testing** — 3D noise evaluation per particle is extremely heavy. Disable via Feature Tags on lower-end platforms.
- **NEVER use a Timer to lifetime-cleanup one-shots** — Prefer [smart_oneshot_recycler.gd](scripts/smart_oneshot_recycler.gd): `finished` + `restart()`, or `queue_free()` only on truly disposable instances.
- **NEVER use `local_coords = true` for trails** — Smoke or fire left behind by a projectile MUST use global space (`local_coords = false`) or the trail will follow the projectile like a stiff stick.
- **NEVER expect GPUParticles2D to interpolate correctly in Godot 4.3** — They stutter when parented to physics bodies. Use `CPUParticles2D` with `fract_delta = true` for high-speed 2D movement.
- **NEVER trigger `emitting = true` immediately after a `finished` signal** — Async GPU state delays can cause the restart to fail. Use the `restart()` method instead.
- **NEVER attempt recursion with sub-emitters** — A particle system cannot be its own sub-emitter; it will silently fail.
- **NEVER forget alpha in color gradients** — Particles that disappear instantly at the end of their lifetime look harsh; always add a gradient point at 1.0 with 0.0 alpha for a smooth exit.
- **NEVER use `EMISSION_SHAPE_POINT` for volumentric explosions** — Spawning all particles at a single point looks flat. Use a Sphere or Box shape for natural 3D spread.
- **NEVER forget to set `emitting = false` initially for one-shot VFX** — This prevents unwanted emission at the scene origin before you've had a chance to position the node via script.

## Choose Table (load only the matching script)

> **MANDATORY** for the chosen row. **Do NOT Load** unused particle scripts for a single effect.

| Goal | Prefer | Script |
|------|--------|--------|
| Burst / one-shot VFX (hit, muzzle, explode) | `GPUParticles*` + recycle | **MANDATORY** [particle_burst_emitter.gd](scripts/particle_burst_emitter.gd) + [smart_oneshot_recycler.gd](scripts/smart_oneshot_recycler.gd) |
| Trails behind movers (particle puffs) | `local_coords = false` | **MANDATORY** [local_vs_global_coords.gd](scripts/local_vs_global_coords.gd) |
| Continuous 3D ribbons / slashes / tracers | Native **`Trail3D`** (Godot 4.8+, extends `LineBase3D`) | Section below — no custom `ImmediateMesh` needed |
| Weather (rain/snow) 3D heightfield | camera-snapped collision | **MANDATORY** [screenspace_weather_heightfield.gd](scripts/screenspace_weather_heightfield.gd) |
| Million-entity swarms | `MultiMeshInstance2D/3D`, not GPUParticles | **MANDATORY** [massive_swarm_multimesh.gd](scripts/massive_swarm_multimesh.gd) |
| Custom GPU motion / userdata | process material shader | [custom_particle_logic.gdshader](scripts/custom_particle_logic.gdshader), [dynamic_userdata_modulation.gd](scripts/dynamic_userdata_modulation.gd) |
| Impact sub-emitters | collision subparticle | [sub_emitter_impact.gdshader](scripts/sub_emitter_impact.gdshader) |
| 3D Attractors without global cost | `cull_mask` isolation | [particle_attractor_opt.gd](scripts/particle_attractor_opt.gd) |
| Distant env VFX culling / LOD | `visibility_rect` / `visibility_range` | [particle_lod_manager.gd](scripts/particle_lod_manager.gd) |
| 2D physics-parented trails stutter | `CPUParticles2D` + fract_delta | **MANDATORY** [2d_physics_interpolation_fix.gd](scripts/2d_physics_interpolation_fix.gd) |
| Shader param orchestration | material helpers | [vfx_shader_manager.gd](scripts/vfx_shader_manager.gd) |

**GPUParticles vs CPUParticles vs MultiMesh**
- **GPUParticles*** — default for desktop/console VFX amount budgets.
- **CPUParticles2D** — only when 2D physics interpolation / smooth parenting is required (see NEVER).
- **MultiMesh** — when entity count leaves the particle domain (fish/insects/debris fields).

## Available Scripts

### [smart_oneshot_recycler.gd](scripts/smart_oneshot_recycler.gd)
Golden path for one-shot lifecycle: `finished` + `restart()` — never Timer-based free.

### [particle_burst_emitter.gd](scripts/particle_burst_emitter.gd)
One-shot bursts wired to the recycler.

### [local_vs_global_coords.gd](scripts/local_vs_global_coords.gd)
Aura vs trail coordinate space + teleport `restart()`.

### [screenspace_weather_heightfield.gd](scripts/screenspace_weather_heightfield.gd)
Global 3D weather via camera-snapped `GPUParticlesCollisionHeightField3D` collision.

### [particle_attractor_opt.gd](scripts/particle_attractor_opt.gd)
Isolating 3D `GPUParticlesAttractor3D` interactions using `cull_mask` / `layers`.

### [massive_swarm_multimesh.gd](scripts/massive_swarm_multimesh.gd)
Million-entity path with `set_buffer_interpolated()`.

### [custom_particle_logic.gdshader](scripts/custom_particle_logic.gdshader)
Procedural GPU particle motion with CUSTOM/USERDATA.

### [sub_emitter_impact.gdshader](scripts/sub_emitter_impact.gdshader)
Collision-driven `emit_subparticle()` impacts.

<!-- Use ParticleProcessMaterial + CanvasItem light_mask / LightOccluder2D culling for 2D particle regions -->

### [dynamic_userdata_modulation.gd](scripts/dynamic_userdata_modulation.gd)
Runtime USERDATA without breaking GPU batches.

### [particle_lod_manager.gd](scripts/particle_lod_manager.gd)
`visibility_range` hierarchy for env VFX.

### [2d_physics_interpolation_fix.gd](scripts/2d_physics_interpolation_fix.gd)
CPUParticles2D + `fract_delta` for physics-parented 2D trails.

### [vfx_shader_manager.gd](scripts/vfx_shader_manager.gd)
Custom shader integration helpers for particle materials.

## Expert Pointers

- One-shots: `emitting = false` at scene origin → place → `restart()` ([smart_oneshot_recycler.gd](scripts/smart_oneshot_recycler.gd)).
- Trails: `local_coords = false` or the trail sticks to the projectile.
- Do not invent explosion/smoke/sparkle material recipes here — Official Docs cover material UI; this skill owns lifecycle, coords, LOD, and swarm routing.

### Native 3D Trails: `Trail3D` (Godot 4.8+)

For continuous 3D weapon slashes, bullet tracers, or motion ribbons, prefer the native `Trail3D` node (inherits `LineBase3D` → `GeometryInstance3D`) over custom `ImmediateMesh` scripts or high-count `GPUParticles3D` ribbon workarounds. Official 4.8 caveats:
- **Single active trail per node**: setting `emitting = true` clears any existing trail mesh immediately — use separate nodes or wait for fadeout before re-enabling.
- **Color & custom shaders**: overbright colors (> 1.0) are not supported in `color` / `color_gradient`; when using `LineBase3D.MATERIAL_MODE_CUSTOM`, the `ShaderMaterial` must multiply `ALBEDO *= COLOR.rgb;` (and preserve billboard extrusion via `CUSTOM0.xyz` tangent + `CUSTOM0.w` width).

```gdscript
# Call trail.clear() before teleporting/recycling a pooled projectile
var trail: Trail3D = Trail3D.new()
trail.limit_mode = Trail3D.LIMIT_MODE_LIFETIME  # or Trail3D.LIMIT_MODE_MAX_LENGTH
trail.lifetime = 0.25
trail.width = 0.18
trail.min_section_length = 0.05
trail.mesh_alignment = LineBase3D.MESH_ALIGNMENT_BILLBOARD  # or MESH_ALIGNMENT_LOCAL
trail.material_mode = LineBase3D.MATERIAL_MODE_ADD  # MIX, ADD, or CUSTOM (+ trail.material)
trail.tiling_mode = LineBase3D.TILING_MODE_STRETCH  # or TILING_MODE_TILE
trail.emitting = true
```

## Deep dives (on demand)

- Collision sub-emitters, fluid shaders, VFX pools → [expert-vfx-patterns.md](references/expert-vfx-patterns.md)
- VFX pool recycle pattern → [vfx_pool_manager.gd](scripts/vfx_pool_manager.gd)
- **WHY** GPU particles cannot drive per-collision SFX — CPU has no collision callbacks; sub-emitters or looping impact beds only.

## Reference

> Progressive disclosure: open Official Documentation links only when researching a specific API; load Related Skills when routing to a peer domain — do not preload the whole lattice.

### Official Documentation
- [Particle systems (2D)](https://docs.godotengine.org/en/stable/tutorials/2d/particle_systems_2d.html) — `GPUParticles2D`/`CPUParticles2D` setup, amount/lifetime/one-shot, and when 2D trails need CPU particles for smooth motion.
- [ParticleProcessMaterial 2D](https://docs.godotengine.org/en/stable/tutorials/2d/particle_process_material_2d.html) — emission shapes, gravity/velocity curves, and color ramps that drive most 2D VFX without custom shaders.
- [GPUParticles2D](https://docs.godotengine.org/en/stable/classes/class_gpuparticles2d.html) — node-level amount, lifetime, explosiveness, `local_coords`, `visibility_rect`, preprocess, and `restart()`/`finished` lifecycle.
- [Particle shader](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/particle_shader.html) — `shader_type particles`, CUSTOM/USERDATA, COLLIDED/`emit_subparticle()`, and keep_data process loops.
- [Using MultiMesh](https://docs.godotengine.org/en/stable/tutorials/performance/using_multimesh.html) — when massive 2D swarms should bypass GPUParticles via `MultiMeshInstance2D`.
- [VisibleOnScreenNotifier2D](https://docs.godotengine.org/en/stable/classes/class_visibleonscreennotifier2d.html) — viewport enter/exit culling that pauses off-screen 2D particle processing.

### Related Skills

#### Prerequisites
- [godot-project-foundations](../godot-project-foundations/SKILL.md) — scenes, resources, and import basics before packing VFX Prefabs and GradientTexture1D materials.
- [godot-gdscript-mastery](../godot-gdscript-mastery/SKILL.md) — typed GPUParticles APIs, `finished` handlers, and safe `restart()`/await patterns used by pools and burst spawners.
- [godot-shaders-basics](../godot-shaders-basics/SKILL.md) — ShaderMaterial workflow and shading-language fundamentals required before `shader_type particles` process logic.

#### Complements
- [godot-shaders-basics](../godot-shaders-basics/SKILL.md) — `CanvasItem` draw materials and additive blending that render sprites/quads spawned by `GPUParticles2D`.
- [godot-shaders-basics](../godot-shaders-basics/SKILL.md) — emissive fire/sparks vs `PointLight2D`; pair particle albedo with `PointLight2D` when VFX must illuminate 2D geometry.
- [godot-audio-systems](../godot-audio-systems/SKILL.md) — impact/loop SFX while GPU emitters are active when per-particle collision audio is unavailable.
- [godot-performance-optimization](../godot-performance-optimization/SKILL.md) — amount budgets, `visibility_rect`, and `MultiMeshInstance2D` cutovers when VFX dominate GPU time.
- [godot-camera-systems](../godot-camera-systems/SKILL.md) — camera-follow weather emitters and viewport-aware culling.
- [godot-signal-architecture](../godot-signal-architecture/SKILL.md) — `finished` and one-shot connection hygiene for pooled recyclers that must not leak ghost callbacks.
- [godot-2d-physics](../godot-2d-physics/SKILL.md) — physics-parented 2D trails where CPUParticles2D + interpolation replaces stuttering GPUParticles2D.

#### Downstream / consumers
- [godot-combat-system](../godot-combat-system/SKILL.md) — hit sparks, blood/debris bursts, and muzzle FX spawned from damage resolution.
- [godot-ability-system](../godot-ability-system/SKILL.md) — cast/channel/impact VFX attached to ability lifecycle and targeting feedback.
- [godot-genre-shooter](../godot-genres/references/genres/shooter/guide.md) — muzzle flash, tracers, explosions, and environmental smoke stacks built on these particle patterns.
- [godot-monte-carlo-balancer](../godot-gameplay-mechanics/references/mechanics/monte-carlo-balancer/guide.md) — when VFX density/readability changes perceived difficulty or telegraph clarity, simulate juice budgets with combat outcomes.

#### Master
- [godot-master](../godot-master/SKILL.md) — library router and mirrored module entry for cross-skill discovery.
