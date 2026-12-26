---
name: godot-shaders-basics
description: "Expert Godot 2D/3D shader patterns for batch-safe hitflash, alpha-scissor foliage/dissolve, screenspace postFX, depth reconstruction, triplanar, and instance uniforms. Trigger on draw-call batching breaks, discard vs depth-prepass, 2D/3D post-process, or world-position FX. Keywords: instance uniform, ALPHA_SCISSOR, hint_screen_texture, hint_depth_texture, global uniform, sampler2DArray, canvas_item, spatial, post-processing."
---
## NEVER Do in Shaders

- **NEVER use `discard` unconditionally for optimization** — It prevents the depth prepass from working effectively. A discarded pixel still costs vertex processing; sometimes not rendering the object is better [1].
- **NEVER use `if/else` for dynamic states in high-performance shaders** — GPUs hate branching. Use `mix()`, `step()`, and `smoothstep()` for mathematical, hardware-optimized selection [5, 21].
- **NEVER compare floats exactly** — Hardware precision varies; `if (v == 0.5)` is unreliable. Use `abs(a - b) < epsilon` or `step()`.
- **NEVER use standard Alpha Blending for massive foliage** — It prevents shadows and SSR. Use Alpha Scissor or Alpha Hash (dithering) to enable depth prepass and shadow casting [7].
- **NEVER hardcode `POSITION` to `vec4(VERTEX, 1.0)` for full-screen quads in 4.3+** — Godot 4.3 uses Reversed-Z depth; this will cause clipping. Use `POSITION = vec4(VERTEX.xy, 1.0, 1.0)` [8, 9].
- **NEVER duplicate materials to change one color/value on many enemies** — Use `instance uniform`. This allows unique values for thousands of nodes while maintaining a single draw call (batching) [10].
- **NEVER use `TIME` without a speed multiplier** — Fragment speed should be controllable via uniforms to ensure consistency across different gameplay states.
- **NEVER forget `hint_source_color` for color uniforms** — Without it, the engine treats colors as linear math, leading to incorrect gamma and washed-out visuals in the inspector.
- **NEVER calculate complex math in `fragment()` that could be in `vertex()`** — `vertex()` runs once per point; `fragment()` runs millions of times per frame. Interpolate values via `varying` instead.
- **NEVER use `#define` macros for dynamic runtime toggles** — These create new shader permutations, causing massive compilation stutters when first encountered in-game. Use uniforms instead.
- **NEVER forget to normalize vectors** — Using `reflect(dir, normal)` on unnormalized vectors causes severe rendering artifacts and incorrect lighting math.
- **NEVER modify UV without bounds checking or `fract()`** — Shifting UVs beyond 0.0-1.0 without `repeat` wrapping or clamping will sample edge pixels or return black, breaking texture consistency.

## Scenario → Script Triggers

> **MANDATORY** for the matching effect. **Do NOT Load** beginner canvas_item tint recipes or built-in variable glossaries here.

| Goal | Script |
|------|--------|
| Per-enemy hitflash without breaking batches | **MANDATORY** [instance_uniform_hitflash.gdshader](scripts/instance_uniform_hitflash.gdshader) |
| Foliage wind + shadows | **MANDATORY** [foliage_wind_sway_expert.gdshader](scripts/foliage_wind_sway_expert.gdshader) (alpha scissor/hash — not unconditional `discard`) |
| Dissolve that keeps depth-prepass | **MANDATORY** [dissolve_scissor_expert.gdshader](scripts/dissolve_scissor_expert.gdshader) |
| PostFX pixelate / stylize | **MANDATORY** [screenspace_hex_pixelate.gdshader](scripts/screenspace_hex_pixelate.gdshader) |
| Full-screen quad 3D (Reversed-Z) / 2D | **MANDATORY** [screenspace_full_quad.gdshader](scripts/screenspace_full_quad.gdshader) / [screenspace_full_quad_2d.gdshader](scripts/screenspace_full_quad_2d.gdshader) |
| 3D Depth → world for water/fog | **MANDATORY** [depth_world_reconstruction.gdshader](scripts/depth_world_reconstruction.gdshader) |
| 3D Grass flatten from player | [global_grass_flatten.gdshader](scripts/global_grass_flatten.gdshader) |
| 3D UV-less cliffs/rocks | [triplanar_world_mapping.gdshader](scripts/triplanar_world_mapping.gdshader) |
| Unique textures on MultiMesh instances | [instance_texture_array.gdshader](scripts/instance_texture_array.gdshader) |
| 3D Vertex displacement terrain | [noise_terrain_displacement.gdshader](scripts/noise_terrain_displacement.gdshader) |
| Animate uniforms at runtime | [shader_parameter_animator.gd](scripts/shader_parameter_animator.gd) |
| VFX port template | [vfx_port_shader.gdshader](scripts/vfx_port_shader.gdshader) |

**Golden path for cutouts/dissolve:** `ALPHA_SCISSOR` / alpha hash (see dissolve + foliage scripts) — not `discard` for optimization. NEVER list explains why.
**Godot 4.8+ VisualShaders:** Encapsulate reusable graph math into **Visual Shader Node Groups / Subgraphs** instead of duplicating complex node networks across materials.

## Available Scripts

### [instance_uniform_hitflash.gdshader](scripts/instance_uniform_hitflash.gdshader)
Instance-uniform flashes; one material, many unique intensities.

### [dissolve_scissor_expert.gdshader](scripts/dissolve_scissor_expert.gdshader)
Mask dissolve with `ALPHA_SCISSOR` for depth-prepass + shadows.

### [foliage_wind_sway_expert.gdshader](scripts/foliage_wind_sway_expert.gdshader)
World-space wind sway for foliage batches.

### [global_grass_flatten.gdshader](scripts/global_grass_flatten.gdshader)
Global uniforms for player-driven 3D grass flattening.

### [screenspace_hex_pixelate.gdshader](scripts/screenspace_hex_pixelate.gdshader)
`hint_screen_texture` stylized postFX.

### [screenspace_full_quad.gdshader](scripts/screenspace_full_quad.gdshader) / [screenspace_full_quad_2d.gdshader](scripts/screenspace_full_quad_2d.gdshader)
Reversed-Z-safe 3D full-screen post-process quad (`POSITION = vec4(VERTEX.xy, 1.0, 1.0)`) and 2D `canvas_item` full-rect screen tint pass.

### [depth_world_reconstruction.gdshader](scripts/depth_world_reconstruction.gdshader)
`hint_depth_texture` → world pos for 3D water/fog.

### [instance_texture_array.gdshader](scripts/instance_texture_array.gdshader)
`sampler2DArray` + instance uniform for unique batched textures.

### [noise_terrain_displacement.gdshader](scripts/noise_terrain_displacement.gdshader)
Vertex displacement with normal recalculation (3D terrain).

### [triplanar_world_mapping.gdshader](scripts/triplanar_world_mapping.gdshader)
UV-less 3D triplanar rock/cliff shading.

### [vfx_port_shader.gdshader](scripts/vfx_port_shader.gdshader)
Validated VFX shader template.

### [shader_parameter_animator.gd](scripts/shader_parameter_animator.gd)
Tween/runtime uniform animation without AnimationPlayer.

### [shader_warmup_loader.gd](scripts/shader_warmup_loader.gd)
Pre-warm shader pipelines during loading screens to avoid first-frame stutter.

## Expert Pointers

- Move invariant math to `vertex()`; pass via `varying`.
- Color uniforms need `hint_source_color`.
- **Godot 4.8+ Depth & Compatibility**: Depth buffer is only resolved after the transparent pass when `access_resolved_depth` is `true` (`GH-124378`); Compatibility sky shader `SCREEN_UV` was fixed (`GH-121676`).
- Prefer Official Docs for shading-language builtins; this skill owns batching, scissor, screenspace, and depth routing.

## Deep recipes (on demand)

> LLM-ignorance rule: if a general agent would not know it before reading, it lives here or in `scripts/` — never delete, only move.

| Topic | Reference |
|-------|-----------|
| 2D dissolve/wave/outline | [2d-effect-recipes.md](references/2d-effect-recipes.md) |
| 3D depth/triplanar/postFX | [3d-and-postfx-recipes.md](references/3d-and-postfx-recipes.md) |
| Uniforms / built-ins | [uniforms-and-builtins.md](references/uniforms-and-builtins.md) |
| Fog, compute, warmup | [expert-advanced-patterns.md](references/expert-advanced-patterns.md) |

## Reference

> Progressive disclosure: open Official Documentation links only when researching a specific API;
> load Related Skills when routing work to a peer domain — do not preload the whole lattice.

### Official Documentation
- [Introduction to shaders](https://docs.godotengine.org/en/stable/tutorials/shaders/introduction_to_shaders.html) — Entry map of shader types, render modes, and when to use ShaderMaterial vs CanvasItemMaterial.
- [Shading language](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/shading_language.html) — Core GLSL-like syntax: uniforms, hints, varyings, built-ins, and preprocessor rules used throughout this skill.
- [CanvasItem shaders](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/canvas_item_shader.html) — 2D `canvas_item` built-ins (`UV`, `COLOR`, `TEXTURE`, `SCREEN_UV`) for sprites, UI, and 2D post FX.
- [Your first 2D shader](https://docs.godotengine.org/en/stable/tutorials/shaders/your_first_shader/your_first_2d_shader.html) — Minimal canvas_item workflow from ShaderMaterial attach through fragment tinting.
- [ShaderMaterial](https://docs.godotengine.org/en/stable/classes/class_shadermaterial.html) — Runtime `set_shader_parameter` / instance parameter API used by animators and hit-flash batching.
- [Custom post-processing](https://docs.godotengine.org/en/stable/tutorials/shaders/custom_postprocessing.html) — Screen-reading shaders, `hint_screen_texture`, and compositing patterns for pixelate/vignette-style FX.
- [Advanced post-processing](https://docs.godotengine.org/en/stable/tutorials/shaders/advanced_postprocessing.html) — Depth buffer, reversed-Z, and world reconstruction needed for water/fog/debug visualizers.
- [Compute shaders](https://docs.godotengine.org/en/stable/tutorials/shaders/compute_shaders.html) — RenderingDevice GPGPU path for particle sims and other non-fragment workloads.
- [Using VisualShaders](https://docs.godotengine.org/en/stable/tutorials/shaders/visual_shaders.html) — Graph editor + `VisualShaderNodeCustom` extensibility covered in the expert patterns.
- [GPU optimization](https://docs.godotengine.org/en/stable/tutorials/performance/gpu_optimization.html) — Overdraw, transparency, and batching guidance that motivates alpha scissor, instance uniforms, and vertex-vs-fragment cost.

### Related Skills

#### Prerequisites
- [godot-project-foundations](../godot-project-foundations/SKILL.md) — Nodes, Resources, and project layout required before attaching ShaderMaterials and shipping `.gdshader` assets.
- [godot-resource-data-patterns](../godot-resource-data-patterns/SKILL.md) — Sharing vs duplicating ShaderMaterial/Shader Resources so uniforms and instance parameters stay batch-friendly.

#### Complements
- [godot-particles](../godot-particles/SKILL.md) — Particle process/draw materials and alpha pipelines that must match scissor/hash vs blend choices from this skill.
- [godot-2d-animation](../godot-2d-animation/SKILL.md) — CanvasItem shader hooks for stylized 2D motion, outline, and dissolve on animated sprites.
- [godot-camera-systems](../godot-camera-systems/SKILL.md) — Camera near/far and view/projection matrices that screen-space and depth-reconstruction shaders depend on.
- [godot-performance-optimization](../godot-performance-optimization/SKILL.md) — Draw-call batching, MultiMesh, and GPU budgets that justify `instance uniform` and avoiding unique materials.
- [godot-debugging-profiling](../godot-debugging-profiling/SKILL.md) — GPU/overdraw profilers and debug views to validate shader cost and depth/normal visualizers.

#### Downstream / consumers
- [godot-procedural-generation](../godot-procedural-generation/SKILL.md) — Procedural meshes/terrain consume noise displacement, triplanar, and UV-less spatial patterns from this skill.
- [godot-genre-open-world](../godot-genres/references/genres/open-world/guide.md) — Open-world foliage interaction, distance FX, and shared-material batching consume these shader templates.

#### Master
- [godot-master](../godot-master/SKILL.md) — Library router and mirrored module entry for cross-skill discovery.
