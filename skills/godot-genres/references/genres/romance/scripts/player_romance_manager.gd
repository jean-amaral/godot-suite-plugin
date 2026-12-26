# player_romance_manager.gd
extends Node

func start_date(npc_name: String) -> void:
    # Notify everyone in the group without needing direct references
    get_tree().call_group("romantic_interests", "on_player_date_started", npc_name)

class NPCJealousy extends Node:
    var affection: int = 50

    func _ready() -> void:
        add_to_group("romantic_interests")

    func on_player_date_started(dating_name: String) -> void:
        if dating_name != self.name and affection > 30:
            affection -= 10 # Jealousy penalty
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-romance/SKILL.md
# =============================================================================
