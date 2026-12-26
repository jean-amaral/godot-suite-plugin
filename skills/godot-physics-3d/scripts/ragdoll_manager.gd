# skills/physics-3d/scripts/ragdoll_manager.gd
extends Node

## Ragdoll Manager (Expert Pattern)
## Manages transition of character from Animated to Ragdoll state.
## Applies initial impulse for "meaty" impacts.

class_name RagdollManager

@export var bone_simulator: PhysicalBoneSimulator3D
@export var character_collider: CollisionShape3D

func activate_ragdoll(impulse_dir: Vector3 = Vector3.ZERO, impulse_force: float = 0.0) -> void:
    if not bone_simulator:
        return
    
    # 1. Disable Main Collider (so it doesn't fight bones)
    if character_collider:
        character_collider.disabled = true
        
    # 2. Start Simulation via PhysicalBoneSimulator3D (Godot 4.3+ / 4.7+ standard)
    bone_simulator.physical_bones_start_simulation()
    
    # 3. Apply Impulse (e.g., Shotgun blast)
    if impulse_force > 0.0:
        for child: Node in bone_simulator.get_children():
            if child is PhysicalBone3D:
                (child as PhysicalBone3D).apply_central_impulse(impulse_dir * impulse_force)

func deactivate_ragdoll() -> void:
    if not bone_simulator:
        return
    
    bone_simulator.physical_bones_stop_simulation()
    if character_collider:
        character_collider.disabled = false
        
    # Note: Blending back to animation pose is complex 
    # and requires manual bone transform interpolation.

## EXPERT USAGE:
## Call upon death. Pass 'hit_normal * -1' as impulse_dir.
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/physics/ragdoll_system.html
# - https://docs.godotengine.org/en/stable/classes/class_physicalbonesimulator3d.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-animation-tree-mastery/SKILL.md — animation↔physics handoff on death
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-mechanic-revival/SKILL.md — get-up / revival after ragdoll stop
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-physics-3d/SKILL.md
# =============================================================================
