class_name VFXPool extends Node

@export var vfx_scene: PackedScene
var pool: Array[GPUParticles2D] = []

func _ready() -> void:
	for i: int in range(20):
		var inst: GPUParticles2D = vfx_scene.instantiate() as GPUParticles2D
		add_child(inst)
		inst.emitting = false
		inst.finished.connect(func() -> void: pool.append(inst))
		pool.append(inst)

func spawn(pos: Vector2) -> void:
	if pool.is_empty():
		return
	var vfx: GPUParticles2D = pool.pop_back()
	vfx.global_position = pos
	# Use restart() to avoid async GPU state delays
	vfx.restart()
