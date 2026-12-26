# viewport_2d_preview.gd
# Responsive 2D-in-UI setup using SubViewportContainer [3, 11]
extends SubViewportContainer

@onready var viewport: SubViewport = $SubViewport
@export var share_main_world_2d: bool = false

func _ready() -> void:
	# stretch = true: The internal viewport size follows the UI container [3]
	stretch = true
	# stretch_shrink: Renders at half resolution for performance or retro pixel-art
	# scaling while maintaining UI layout bounds.
	stretch_shrink = 2
	
	# Ensure background transparency for 2D character/sprite HUD previews
	viewport.transparent_bg = true
	viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	
	# Share the main viewport's World2D for live minimaps, or keep isolated for character doll previews
	if share_main_world_2d:
		viewport.world_2d = get_viewport().world_2d
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_subviewportcontainer.html
# - https://docs.godotengine.org/en/stable/classes/class_subviewport.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-camera-systems/SKILL.md — Camera2D preview/minimap inside SubViewport
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-performance-optimization/SKILL.md — stretch_shrink cost tradeoffs
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-ui-containers/SKILL.md
# =============================================================================
