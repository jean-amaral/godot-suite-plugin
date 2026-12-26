# skills/genre-shooter/scripts/projectile.gd
extends CharacterBody2D

## Projectile Expert Pattern
## Physical bullet with gravity, bounce, and lifetime management.

class_name Projectile

@export var speed: float = 50.0
@export var damage: int = 25
@export var gravity_scale: float = 1.0
@export var max_lifetime: float = 5.0
@export var bounces: int = 0

var _velocity: Vector2 = Vector2.ZERO
var _timer: float = 0.0

func setup(direction: Vector2, start_pos: Vector2) -> void:
    global_position = start_pos
    rotation = direction.angle()
    _velocity = direction.normalized() * speed

func _physics_process(delta: float) -> void:
    _timer += delta
    if _timer >= max_lifetime:
        queue_free()
        return

    # 2D Gravity (+Y is downward)
    _velocity.y += 980.0 * gravity_scale * delta

    velocity = _velocity
    var collision := move_and_collide(velocity * delta)

    if collision:
        _handle_collision(collision)

func _handle_collision(collision: KinematicCollision2D) -> void:
    var collider := collision.get_collider()

    if collider and collider.has_method(&"take_damage"):
        collider.call(&"take_damage", damage)
        queue_free()
    elif bounces > 0:
        bounces -= 1
        _velocity = _velocity.bounce(collision.get_normal())
        rotation = _velocity.angle()
    else:
        queue_free()

## EXPERT USAGE:
## Instantiate from WeaponController. Call setup().
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_characterbody3d.html
# - https://docs.godotengine.org/en/stable/classes/class_kinematiccollision3d.html
# - https://docs.godotengine.org/en/stable/tutorials/physics/physics_introduction.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-physics-3d/SKILL.md — move_and_collide projectile bodies and bounce
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-combat-system/SKILL.md — take_damage on collider impact
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-shooter/SKILL.md
# =============================================================================
