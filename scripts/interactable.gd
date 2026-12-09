extends Node3D

@export_enum("Key", "Door") var object_type: String = "Door"
@export var item_id: String = "rusty_key"
@export var is_locked: bool = false
@export var prompt_text: String = "Открыть дверь"

var is_open: bool = false
var target_angle: float = 0.0

func _process(delta: float) -> void:
	if object_type == "Door":
		rotation.y = lerp_angle(rotation.y, target_angle, delta * 5.0)

func interact(player: Node) -> String:
	if object_type == "Key":
		player.add_item(item_id)
		queue_free()
		return "Подобран ржавый ключ"

	if object_type == "Door":
		if is_locked:
			if player.has_item(item_id):
				is_locked = false
				is_open = true
				target_angle = deg_to_rad(95.0)
				prompt_text = "Закрыть дверь"
				return "Замок открыт ключом"
			else:
				return "Заперто. Нужен ржавый ключ"
		else:
			is_open = !is_open
			target_angle = deg_to_rad(95.0) if is_open else 0.0
			prompt_text = "Закрыть дверь" if is_open else "Открыть дверь"
			return ""
	return ""
