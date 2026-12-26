# rid_loot_spawner.gd
# Bypassing Nodes for massive loot quantity
extends Node2D

# EXPERT NOTE: Rendering thousands of loot items as nodes 
# is slow. Use RenderingServer directly for CPU efficiency.

func spawn_loot_render_only(pos: Vector2, texture: Texture2D) -> RID:
	var item := RenderingServer.canvas_item_create()
	RenderingServer.canvas_item_set_parent(item, get_canvas_item())
	RenderingServer.canvas_item_set_transform(item, Transform2D(0.0, pos))
	if texture:
		var tex_size := texture.get_size()
		RenderingServer.canvas_item_add_texture_rect(item, Rect2(-tex_size * 0.5, tex_size), texture.get_rid())
	return item
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/tutorials/performance/using_servers.html
# - https://docs.godotengine.org/en/stable/classes/class_renderingserver.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-performance-optimization/SKILL.md — RID/instance density without nodes
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-inventory-system/SKILL.md — loot identity when interactables need authority
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-genre-battle-royale/SKILL.md
# =============================================================================
