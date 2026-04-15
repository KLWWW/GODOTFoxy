extends CharacterBody2D

@export var move_speed : float = 80
@export var animatior : AnimatedSprite2D
@export var buller_scene : PackedScene

# 移动边界，可在 Inspector 中直接调整
@export var bound_x_min : float = -220.0
@export var bound_x_max : float = 220.0
@export var bound_y_min : float = 50.0
@export var bound_y_max : float = 118.0

var is_game_over : bool = false
var time_since_last_shot : float = 0.0  # 距上次开枪的总时间（移动时也累计）


func _ready() -> void:
	$Timer.stop()  # 射击改为 _physics_process 手动计时，不再使用 Timer


func _process(delta: float) -> void:
	if velocity == Vector2.ZERO or is_game_over:
		$AudioStreamPlayer2D2.stop()
	elif not $AudioStreamPlayer2D2.playing:
		$AudioStreamPlayer2D2.play()


func _physics_process(delta: float) -> void:
	if not is_game_over:
		velocity = Vector2(move_speed * Input.get_vector("left", "right", "up", "down"))
		if velocity == Vector2.ZERO:
			animatior.play("Idle")
		else:
			animatior.play("Run")

		move_and_slide()
		position.x = clamp(position.x, bound_x_min, bound_x_max)
		position.y = clamp(position.y, bound_y_min, bound_y_max)

		# 始终累计时间，不管是否在移动
		time_since_last_shot += delta

		# 只在静止 且 时间满1秒时才开枪
		if velocity == Vector2.ZERO and time_since_last_shot >= 1.0:
			_shoot()
			time_since_last_shot = 0.0
	else:
		animatior.play("gameover")


func _shoot() -> void:
	var directions = [
		Vector2(1, 0),                    # 正右
		Vector2(2, -1).normalized(),      # 右上 ~27°
		Vector2(2, 1).normalized(),       # 右下 ~27°
	]
	for dir in directions:
		var bullet_node = buller_scene.instantiate()
		bullet_node.position = position + Vector2(6, 6)
		bullet_node.direction = dir
		get_tree().current_scene.add_child(bullet_node)
	$AudioStreamPlayer2D.play()


func game_over() -> void:
	if not is_game_over:
		is_game_over = true
		get_tree().current_scene.show_game_over()
		$"../AudioStreamPlayer2D".play()
		$Timer2.start()


func _on_timer_timeout() -> void:
	pass  # 射击逻辑已移至 _physics_process，此处留空


func _on_timer_2_timeout() -> void:
	get_tree().reload_current_scene()