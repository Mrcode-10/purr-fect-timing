extends Control

@export var snow_paricle : GPUParticles2D
var flag : bool = true
var can_use_buttons : bool = false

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
		PlayerManager.reset()
		get_tree().change_scene_to_file("res://Scenes/UI/main_menu.tscn")
	elif event.is_action_pressed("enter"):
		# TODO change position to save point
		flag = false
		PlayerManager.reset()
		get_tree().change_scene_to_file("res://Scenes/Levels/level1.tscn")