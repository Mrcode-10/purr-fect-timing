extends Control


@export var delay_time : float = 0.5
@export var resume_button : Button
@export var quit_to_main_menu_button : Button
@export var snow_particle : GPUParticles2D

#----------------------------------- Ready
func _ready() -> void:
	get_tree().paused = true
	preparation_buttons_down()
	preparation_buttons_hovered()
	preparation_buttons_pressed()
	if snow_particle != null:
		snow_particle.emitting = true


#---------------------------------- Button Pressed Handle
func resume_button_pressed() -> void:
	buttons_lock()
	await delay()
	get_tree().paused = false
	queue_free()

func quit_button_pressed() -> void:
	buttons_lock()
	await delay()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/UI/main_menu.tscn")

func delay() -> void:
	await get_tree().create_timer(delay_time).timeout

func preparation_buttons_pressed() -> void:
	if check_buttons():
		if not resume_button.pressed.is_connected(resume_button_pressed):
			resume_button.pressed.connect(resume_button_pressed)
		if not quit_to_main_menu_button.pressed.is_connected(quit_button_pressed):
			quit_to_main_menu_button.pressed.connect(quit_button_pressed)


func buttons_lock() -> void:
	for button : Button in [resume_button , quit_to_main_menu_button]:
		button.disabled = true

#----------------------------------- Button Down Handle
func button_down() -> void:
	# TODO play click sound
	pass

func preparation_buttons_down() -> void:
	if check_buttons():
		if not resume_button.button_down.is_connected(button_down):
			resume_button.button_down.connect(button_down)
		if not quit_to_main_menu_button.button_down.is_connected(button_down):
			quit_to_main_menu_button.button_down.connect(button_down)


#---------------------------------- Button Hover Handle
func button_hoverd() -> void:
	# TODO play hover sound
	pass

func preparation_buttons_hovered() -> void:
	if check_buttons():
		if not quit_to_main_menu_button.mouse_entered.is_connected(button_hoverd):
			quit_to_main_menu_button.mouse_entered.connect(button_hoverd)
		if not resume_button.mouse_entered.is_connected(button_hoverd):
			resume_button.mouse_entered.connect(button_hoverd)


#---------------------------------------- Check Button Handle
func check_buttons() -> bool:
	if resume_button == null or quit_to_main_menu_button == null:
		return false
	return true