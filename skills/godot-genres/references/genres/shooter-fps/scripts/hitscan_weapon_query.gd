# hitscan_weapon_query.gd
extends Node3D
class_name HitscanWeaponQuery

# High-Performance Hitscan Query (Nodeless)
# Fires a raycast instantly using the C++ physics server.

@export var damage: float = 25.0
@export var max_range: float = 1000.0

func fire_hitscan(camera: Camera3D, player_rid: RID) -> Dictionary:
    var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
    var viewport: Viewport = get_viewport()
    var center_screen: Vector2 = viewport.get_visible_rect().size / 2.0
    
    var origin: Vector3 = camera.project_ray_origin(center_screen)
    var end: Vector3 = origin + camera.project_ray_normal(center_screen) * max_range
    
    var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, end)
    # NEVER shoot yourself: Exclude player RID.
    query.exclude = [player_rid]
    query.collide_with_areas = false
    
    var result: Dictionary = space_state.intersect_ray(query)
    if not result.is_empty():
        var collider: Object = result.get("collider")
        # Duck-typing damage application for decoupled logic.
        if collider and collider.has_method(&"take_damage"):
            collider.call(&"take_damage", damage)
            
    return result
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate3d.html
# - https://docs.godotengine.org/en/stable/tutorials/physics/ray-casting.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-raycasting-queries/SKILL.md - nodeless space-state hitscan
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-multiplayer-networking/SKILL.md - server re-run of the same query shape
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-shooter-fps/SKILL.md
# =============================================================================
