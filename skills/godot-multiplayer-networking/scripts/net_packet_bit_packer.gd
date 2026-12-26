class_name NetPacketBitPacker
extends Node

## Expert Packet Bit-Packing.
## Manually serializes data into PackedByteArray for minimum overhead.

func pack_player_state(pos: Vector2, rot: float, hp: int) -> PackedByteArray:
	var buffer := StreamPeerBuffer.new()
	buffer.put_float(pos.x) # 4 bytes
	buffer.put_float(pos.y) # 4 bytes
	var norm_angle := wrapf(rot, 0.0, TAU) / TAU
	buffer.put_u8(int(norm_angle * 255.0)) # Quantized 2D rotation (1 byte)
	buffer.put_u8(hp) # 1 byte
	return buffer.data_array

func unpack_player_state(data: PackedByteArray) -> Dictionary:
	var buffer := StreamPeerBuffer.new()
	buffer.data_array = data
	return {
		"pos": Vector2(buffer.get_float(), buffer.get_float()),
		"rot": (float(buffer.get_u8()) / 255.0) * TAU,
		"hp": buffer.get_u8()
	}

## Tip: Quantize rotations/angles to 1 byte (`put_8`) to save 3 bytes per packet compared to floats.
# =============================================================================
# GDSkills research links (agents) — does not affect runtime
# Official docs:
# - https://docs.godotengine.org/en/stable/classes/class_packedbytearray.html
# - https://docs.godotengine.org/en/stable/classes/class_multiplayerpeer.html
# - https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html
# Related skills:
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-gdscript-mastery/SKILL.md — PackedByteArray encode/decode
# - https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-performance-optimization/SKILL.md — keep payloads under MTU
# Parent skill: https://github.com/thedivergentai/gd-agentic-skills/blob/main/skills/godot-multiplayer-networking/SKILL.md
# =============================================================================
