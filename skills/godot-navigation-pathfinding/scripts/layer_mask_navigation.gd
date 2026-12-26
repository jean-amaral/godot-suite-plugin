# layer_mask_navigation.gd
# Toggling agent and region capabilities (e.g. Flying vs Walking) using 32-bit bitmasks
extends Node

enum NavLayers {
	WALK = 1 << 0,
	JUMP = 1 << 1,
	FLY = 1 << 2,
	SWIM = 1 << 3
}

func set_agent_capability(agent: NavigationAgent2D, layers: int) -> void:
	# Navigation layers use a 32-bit integer bitmask on NavigationAgent2D.
	# This restricts path queries to matching NavigationRegion2D / NavigationLink2D layers.
	agent.navigation_layers = layers

func unlock_swimming(agent: NavigationAgent2D) -> void:
	# Enable layer 4 (1-indexed in set_navigation_layer_value, corresponding to SWIM = 1 << 3)
	agent.set_navigation_layer_value(4, true)

func set_region_capability(region_rid: RID, layers: int) -> void:
	# Server-side region bitmask assignment
	NavigationServer2D.region_set_navigation_layers(region_rid, layers)
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationlayers.html
# - https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationservers.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genres/SKILL.md — capability bits for restricted routes
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-tilemap-mastery/SKILL.md — layer masks over multi-terrain 2D maps
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-navigation-pathfinding/SKILL.md
# =============================================================================
