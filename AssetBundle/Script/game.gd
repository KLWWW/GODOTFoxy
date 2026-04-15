extends Node2D

@export var slime_scene : PackedScene
@export var spawn_timer : Timer
@export var score_label : Label
@export var game_over_label : Label
@export var quit_button : Button
@export var hp_label : Label

var score : int = 0
var hp : int = 5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	spawn_timer.wait_time -= 0.01 *delta
	spawn_timer.wait_time = clamp(spawn_timer.wait_time,1,3)
	
	score_label.text = "分数：" + str(score)
	hp_label.text = "❤ " + str(hp)


func _spawn_slime() -> void:
	var slime_node = slime_scene.instantiate()
	slime_node.position = Vector2(260,randf_range(50,115))
	get_tree().current_scene.add_child(slime_node)


func _on_timer_timeout() -> void:
	_spawn_slime()

func show_game_over()->void:
	game_over_label.visible = true


func take_damage() -> void:
	var player = get_node("Player")
	if player.is_game_over:
		return
	hp -= 1
	$HurtSound.play()
	if hp <= 0:
		hp = 0
		player.game_over()


func _on_quit_button_pressed() -> void:
	get_tree().quit()
