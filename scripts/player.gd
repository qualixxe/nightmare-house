extends CharacterBody3D

@export var speed: float = 3.2
@export var crouch_speed: float = 1.6
@export var look_sensitivity: float = 0.005

@onready var head: Node3D = $Head
@onready var raycast: RayCast3D = $Head/RayCast3D
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var prompt_label: Label = $HUD/PromptLabel
@onready var message_label: Label = $HUD/MessageLabel
@onready var action_btn: Button = $HUD/ActionButton
@onready var crouch_btn: Button = $HUD/CrouchButton

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var move_touch_id: int = -1
var look_touch_id: int = -1
var move_start_pos: Vector2 = Vector2.ZERO
var move_input: Vector2 = Vector2.ZERO
var bob_time: float = 0.0
var is_crouching: bool = false
var inventory: Array[String] = []
var current_target: Node = null
var msg_timer: float = 0.0

func _ready() -> void:
	action_btn.pressed.connect(_on_action_pressed)
	crouch_btn.pressed.connect(_on_crouch_pressed)
	action_btn.visible = false

func _input(event: InputEvent) -> void:
	var screen_half = get_viewport().get_visible_rect().size.x * 0.5
	
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < screen_half and move_touch_id == -1:
				move_touch_id = event.index
				move_start_pos = event.position
			elif event.position.x >= screen_half and look_touch_id == -1:
				look_touch_id = event.index
		else:
			if event.index == move_touch_id:
				move_touch_id = -1
				move_input = Vector2.ZERO
			elif event.index == look_touch_id:
				look_touch_id = -1

	elif event is InputEventScreenDrag:
		if event.index == move_touch_id:
			var delta = event.position - move_start_pos
			move_input = (delta / 80.0).limit_length(1.0)
		elif event.index == look_touch_id:
			rotate_y(-event.relative.x * look_sensitivity)
			head.rotate_x(-event.relative.y * look_sensitivity)
			head.rotation.x = clamp(head.rotation.x, deg_to_rad(-80), deg_to_rad(80))

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	var target_head_y = 0.95 if is_crouching else 1.65
	var current_speed = crouch_speed if is_crouching else speed

	var direction = (transform.basis * Vector3(move_input.x, 0, move_input.y)).normalized()
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
		bob_time += delta * (7.0 if is_crouching else 10.0)
		head.position.y = target_head_y + sin(bob_time) * 0.035
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)
		head.position.y = move_toward(head.position.y, target_head_y, delta * 3.0)

	move_and_slide()
	_check_interaction()

	if msg_timer > 0.0:
		msg_timer -= delta
		if msg_timer <= 0.0:
			message_label.text = ""

func _check_interaction() -> void:
	if raycast.is_colliding():
		var collider = raycast.get_collider()
		var target = collider.get_parent() if collider else null
		if target and target.has_method("interact"):
			current_target = target
			prompt_label.text = target.prompt_text
			action_btn.visible = true
			return

	current_target = null
	prompt_label.text = ""
	action_btn.visible = false

func _on_action_pressed() -> void:
	if current_target:
		var result = current_target.interact(self)
		if result != "":
			message_label.text = result
			msg_timer = 2.5

func _on_crouch_pressed() -> void:
	is_crouching = !is_crouching
	var shape = collision_shape.shape as CapsuleShape3D
	shape.height = 1.0 if is_crouching else 1.8
	collision_shape.position.y = 0.5 if is_crouching else 0.9

func add_item(item_id: String) -> void:
	if not inventory.has(item_id):
		inventory.append(item_id)

func has_item(item_id: String) -> bool:
	return inventory.has(item_id)
