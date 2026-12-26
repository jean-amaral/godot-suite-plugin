# Migration notes: godot-raycasting-queries

Incremental upgrade for 2D physics query topics this skill covers. Apply **one hop**, stabilize/test, then next. Never skip hops.

If the project is **< 4.0**, follow [godot-version-migration](../../godot-version-migration/SKILL.md) era bridges (legacy → 3→4) until 4.0, then these hops. Official 3→4: [Upgrading from Godot 3 to Godot 4](https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.html).

## 4.0 → 4.1

Official: [Upgrading to Godot 4.1](https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.1.html)

- `Area2D.priority` type is `int` (was `float`) — audit pick/filter ordering when multiple `Area2D` nodes participate in queries.
- `PhysicsDirectSpaceState2D.collide_shape()` return types changed — update overlap iteration (`Array[Vector2]`).
- Viewports with physics picking enabled auto-mark `InputEvent`s handled — remove redundant manual event forwarding in mouse-pick tutorials.

## 4.1 → 4.2

Official: [Upgrading to Godot 4.2](https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.2.html)

*No 2D query-specific breaking changes for this hop.*

## 4.2 → 4.3

Official: [Upgrading to Godot 4.3](https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.3.html)

*No 2D query-specific breaking changes for this hop.*

## 4.3 → 4.4

Official: [Upgrading to Godot 4.4](https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.4.html)

*No 2D query-specific breaking changes for this hop.*

## 4.4 → 4.5

Official: [Upgrading to Godot 4.5](https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.5.html)

*No 2D query-specific breaking changes for this hop.*

## 4.5 → 4.6

Official: [Upgrading to Godot 4.6](https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.6.html)

*No 2D query-specific breaking changes for this hop.*

## 4.6 → 4.7

Official: [Upgrading to Godot 4.7](https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.7.html)

- `PhysicsServer2D.body_set_shape_as_one_way_collision()` direction is shape-relative — one-way platform ray/snaps may need updated floor normals in 2D query debug draws.

## 4.7 → 4.8

Official: [Upgrading to Godot 4.8](https://docs.godotengine.org/en/latest/tutorials/migrating/upgrading_to_godot_4.8.html)

- `PhysicsDirectSpaceState2D` and `PhysicsDirectSpaceState3D` add zero-allocation `*_into()` queries (`intersect_ray_into`, `intersect_point_into`, `intersect_shape_into`, `cast_motion_into`, `collide_shape_into`, `get_rest_info_into`) returning `bool` and populating reusable `RefCounted` result objects (`PhysicsIntersectRayResult2D/3D`, `PhysicsIntersectPointResult2D/3D`, `PhysicsIntersectShapeResult2D/3D`, `PhysicsCastMotionResult2D/3D`, `PhysicsCollideShapeResult2D/3D`, `PhysicsGetRestInfoResult2D/3D`) — migrate high-frequency hitscan/FOV loops to eliminate per-call `Dictionary` allocations.
