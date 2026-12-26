class_name RevivalDeathAnalytics
extends Node

## Bridge for logging 2D death events to a local JSON file.
## Essential for difficulty balancing and 2D heatmap generation.

const LOG_PATH: String = "user://death_analytics.json"

## Logs a death event with 2D context.
static func log_death(peer_id: int, position: Vector2, cause: String) -> void:
	var time: Dictionary = Time.get_datetime_dict_from_system()
	var timestamp: String = "%04d-%02d-%02d %02d:%02d:%02d" % [
		time["year"], time["month"], time["day"],
		time["hour"], time["minute"], time["second"]
	]

	var entry: Dictionary = {
		"timestamp": timestamp,
		"peer_id": peer_id,
		"x": snappedf(position.x, 0.01),
		"y": snappedf(position.y, 0.01),
		"cause": cause
	}

	var file: FileAccess = FileAccess.open(LOG_PATH, FileAccess.READ_WRITE)
	if not file:
		file = FileAccess.open(LOG_PATH, FileAccess.WRITE)

	if file:
		file.seek_end()
		file.store_line(JSON.stringify(entry))
		file.close()
