# npc_schedule.gd (Resource)
class_name NPCSchedule extends Resource
@export var daily_routine: Dictionary[int, String] = {8: "TownSquare", 12: "Tavern", 18: "Home"}

class NPCController extends Node:
    @export var schedule: NPCSchedule

    func _ready() -> void:
        TimeManager.hour_changed.connect(_on_hour_changed)

    func _on_hour_changed(hour: int) -> void:
        var dest: String = schedule.daily_routine.get(hour, "") if schedule else ""
        if not dest.is_empty():
            _navigate_to(dest)

    func _navigate_to(_dest: String) -> void:
        pass
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-romance/SKILL.md
# =============================================================================
