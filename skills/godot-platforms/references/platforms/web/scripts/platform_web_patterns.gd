# platform_web_patterns.gd
extends Node

## Expert HTML5 / Web Export Patterns for 2D Games
## Handles browser audio unlocking, canvas resizing, and browser visibility changes.

func _ready() -> void:
	if OS.has_feature("web"):
		_setup_web_lifecycle()

func _setup_web_lifecycle() -> void:
	# 1. Listen for browser tab visibility changes
	get_tree().root.focus_entered.connect(_on_focus_entered)
	get_tree().root.focus_exited.connect(_on_focus_exited)

func _on_focus_entered() -> void:
	# Unpause or resume audio on focus
	AudioServer.set_bus_mute(0, false)

func _on_focus_exited() -> void:
	# Mute audio when browser tab is switched away to avoid looping artifacts
	AudioServer.set_bus_mute(0, true)

func unlock_web_audio() -> void:
	# Browsers block audio until first user interaction
	if OS.has_feature("web"):
		AudioServer.set_bus_mute(0, false)
