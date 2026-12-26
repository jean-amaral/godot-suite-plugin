# Root motion, sequences, RESET

## Root motion (physics sync)

**Problem:** Walk cycles move bones/skeleton but `CharacterBody2D` stays put — world collision does not follow.

**Scene:** `CharacterBody2D` → `Skeleton2D` + `AnimationPlayer`

```gdscript
@onready var anim_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
    anim_player.root_motion_track = NodePath("Skeleton2D/RootBone:position")
    anim_player.play("walk")

func _physics_process(delta: float) -> void:
    var rm: Vector3 = anim_player.get_root_motion_position()
    var rm_2d := Vector2(rm.x, rm.y)
    velocity = rm_2d / delta
    move_and_slide()
```

Full recipe: [root_motion_physics_sync.gd](../scripts/root_motion_physics_sync.gd).

> **WHY:** Root motion belongs on the physics tick. `speed_scale` drifts over long sessions — for rhythm/multiplayer sync use `seek()` against a shared clock.

## Sequences and blend times

```gdscript
# Await chain
anim.play("attack_1")
await anim.animation_finished
anim.play("attack_2")

# Or queue (no await)
anim.play("attack_1")
anim.queue("attack_2")
anim.queue("idle")

# Blend: play(name, custom_blend=-1, custom_speed=1.0, custom_fade=0.5)
anim.play("run", -1, 1.0, 0.5)
anim.set_default_blend_time(0.3)
```

Branching combos: [animation_sequencer.gd](../scripts/animation_sequencer.gd).

## RESET track

Without RESET, animated properties stick when scenes reload or libraries swap.

```gdscript
var reset_anim := Animation.new()
reset_anim.length = 0.01

var track := reset_anim.add_track(Animation.TYPE_VALUE)
reset_anim.track_set_path(track, "Sprite2D:position")
reset_anim.track_insert_key(track, 0.0, Vector2.ZERO)

anim_player.add_animation("RESET", reset_anim)
# Enable "Reset on Save" on AnimationPlayer in editor
```

Orchestration across many tracks: [reset_track_orchestrator.gd](../scripts/reset_track_orchestrator.gd).

## Procedural generation

Runtime bounce / juice without baking FBX: [programmatic_anim.gd](../scripts/programmatic_anim.gd), [procedural_track_modifier.gd](../scripts/procedural_track_modifier.gd).

## Shared libraries

Inject once, play `library_name/clip_name`:

```gdscript
anim_player.add_animation_library(&"shared_human", shared_library)
anim_player.play(&"shared_human/walk")
```

See [runtime_anim_lib_swapper.gd](../scripts/runtime_anim_lib_swapper.gd). **Never** mutate a library while that library's clip is playing — stop first.

## Budget / culling

Off-screen visual-only players: set `active = false` or manual `advance()` — [active_animation_culler.gd](../scripts/active_animation_culler.gd).
