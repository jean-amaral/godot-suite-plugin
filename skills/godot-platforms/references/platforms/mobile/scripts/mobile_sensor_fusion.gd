class_name MobileSensorFusion2D
extends Node

## 2D Tilt and accelerometer controls for mobile devices

func get_tilt_vector2() -> Vector2:
	var accel = Input.get_accelerometer()
	# Map device accelerometer X and Y to 2D screen movement
	return Vector2(-float(accel.x), float(accel.y)).normalized()
