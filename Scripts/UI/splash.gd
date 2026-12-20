extends Control

@export var animation_player : AnimationPlayer
@export var can_change_scene_value : float = 1.5
@export var snow : GPUParticles2D
var flag : bool = true

#----------------------------------------- Ready Handle
func _ready() -> void:
	if snow:
		snow.emitting = true
	preparation_animation_player()

#----------------------------------------- Animation Player Finished Handle
func animation_player_finished(_animation_name : StringName) -> void:
	get_tree().change_scene_to_file("res://Scenes/UI/main_menu.tscn")


func preparation_animation_player() -> void:
	if animation_player == null:
		return
	if not animation_player.animation_finished.is_connected(animation_player_finished):
		animation_player.animation_finished.connect(animation_player_finished)

#----------------------------------------- Input Action Handle
func _unhandled_input(event: InputEvent) -> void:
	if animation_player == null :
		return
	if (event.is_pressed() and not event.is_echo() and flag
		and animation_player.current_animation_position >= can_change_scene_value):
		animation_player_finished("Mani 😎")
		flag = false