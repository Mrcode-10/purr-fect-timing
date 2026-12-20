extends Control

@export var snow_paricle : GPUParticles2D
@export var logo : TextureRect
@export var label1 : Label
@export var label2 : Label
@export var labels_animation_player : AnimationPlayer
@export var animation_duration : float = 1
var flag : bool = true
var can_use_buttons : bool = false
var tween : Tween

func _ready() -> void:
	preparation_snow_paricle()
	await get_tree().create_timer(1).timeout
	can_use_buttons = true


#-------------------------------------- Snow Particle Handle
func preparation_snow_paricle() -> void:
	if snow_paricle == null:
		return
	snow_paricle.emitting = true


#-------------------------------------- Input Actoin Handle
func _unhandled_input(event: InputEvent) -> void:
	if not can_use_buttons:
		return
	if not flag:
		return
	if event.is_action_pressed("esc"):
		flag = false
		animation_player_finished()
		if tween:
			await tween.finished
		PlayerManager.reset()
		get_tree().change_scene_to_file("res://Scenes/UI/main_menu.tscn")
	elif event.is_action_pressed("enter"):
		# TODO change position to save point
		flag = false
		animation_player_finished()
		if tween:
			await tween.finished
		PlayerManager.reset()
		get_tree().change_scene_to_file("res://Scenes/Levels/level1.tscn")


#-------------------------------------- Animation Player Handle
func animation_player_finished() -> void:
	if label1 and label2 and logo and labels_animation_player:
		labels_animation_player.stop()
		tween = create_tween()
		tween.set_parallel(true)
		tween.tween_property(
			logo , "modulate:a" , 0.0 , animation_duration
		)
		tween.tween_property(
			label1 , "modulate:a" , 0.0 , animation_duration
		)
		tween.tween_property(
			label2 , "modulate:a" , 0.0 , animation_duration
		)
