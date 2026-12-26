class_name AnimationComplexityManager extends Node2D

@export var hero_tree: AnimationRootNode
@export var crowd_tree: AnimationRootNode

@onready var anim_tree: AnimationTree = $AnimationTree
@onready var visibility: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D

func _ready() -> void:
	visibility.screen_entered.connect(_on_screen_entered)
	visibility.screen_exited.connect(_on_screen_exited)

func _on_screen_entered() -> void:
	if anim_tree.tree_root != hero_tree:
		anim_tree.tree_root = hero_tree

func _on_screen_exited() -> void:
	if anim_tree.tree_root != crowd_tree:
		anim_tree.tree_root = crowd_tree
