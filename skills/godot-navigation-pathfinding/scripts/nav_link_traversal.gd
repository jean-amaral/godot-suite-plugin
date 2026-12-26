# nav_link_traversal.gd
# Advanced handling of NavigationLink2D for jumps/teleports via link_reached signal
extends CharacterBody2D

@onready var agent: NavigationAgent2D = $NavigationAgent2D
@export var move_speed: float = 160.0
@export var link_traverse_speed: float = 240.0

var _is_traversing_link: bool = false
var _link_exit_position: Vector2 = Vector2.ZERO

func _ready() -> void:
	agent.link_reached.connect(_on_link_reached)

func _physics_process(_delta: float) -> void:
	if _is_traversing_link:
		_process_link_traversal()
		return
	
	if agent.is_navigation_finished():
		return
	
	_standard_movement()

func _on_link_reached(details: Dictionary) -> void:
	# Official Godot 4 API: 'details' contains:
	# "position", "type", "rid", "owner", "link_entry_position", "link_exit_position"
	_is_traversing_link = true
	_link_exit_position = details.get("link_exit_position", global_position)

func _process_link_traversal() -> void:
	# Move manually from link entry to link exit (or play a jump/teleport tween)
	if global_position.distance_to(_link_exit_position) <= 4.0:
		global_position = _link_exit_position
		_is_traversing_link = false
		return
	
	velocity = global_position.direction_to(_link_exit_position) * link_traverse_speed
	move_and_slide()

func _standard_movement() -> void:
	var next_pos: Vector2 = agent.get_next_path_position()
	velocity = global_position.direction_to(next_pos) * move_speed
	move_and_slide()
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationlinks.html
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationagents.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-characterbody-2d/SKILL.md — manual jump/teleport during link traversal
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-tilemap-mastery/SKILL.md — place links between 2D navigation islands
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-navigation-pathfinding/SKILL.md
# =============================================================================
