extends Control


@export var delay_time : float = 0.5
@export var play_button : Button
@export var studio_button : Button
@export var quit_game_button : Button
@export var snow_particle : GPUParticles2D

#----------------------------------- Ready
func _ready() -> void:
	preparation_buttons_down()
	preparation_buttons_hovered()
	preparation_buttons_pressed()
	if snow_particle != null:
		snow_particle.emitting = true


#---------------------------------- Button Pressed Handle
func play_game_button_pressed() -> void:
	buttons_lock()
	await delay()
	# TODO change this to level1
	get_tree().change_scene_to_file("res://Test/test.tscn")


func stdio_button_pressed() -> void:
	buttons_lock()
	await delay()
	OS.shell_open("https://mrcode-10.github.io/my-awesome-site/")
	for button : Button in [play_button , studio_button , quit_game_button]:
		button.disabled = true


func quit_game_button_pressed() -> void:
	buttons_lock()
	await delay()
	get_tree().quit()

func delay() -> void:
	await get_tree().create_timer(delay_time).timeout

func preparation_buttons_pressed() -> void:
	if check_buttons():
		if not play_button.pressed.is_connected(play_game_button_pressed):
			play_button.pressed.connect(play_game_button_pressed)
		if not studio_button.pressed.is_connected(stdio_button_pressed):
			studio_button.pressed.connect(stdio_button_pressed)
		if not quit_game_button.pressed.is_connected(quit_game_button_pressed):
			quit_game_button.pressed.connect(quit_game_button_pressed)


func buttons_lock() -> void:
	for button : Button in [play_button , studio_button , quit_game_button]:
		button.disabled = true

#----------------------------------- Button Down Handle
func button_down() -> void:
	# TODO play click sound
	pass

func preparation_buttons_down() -> void:
	if check_buttons():
		if not play_button.button_down.is_connected(button_down):
			play_button.button_down.connect(button_down)
		if not studio_button.button_down.is_connected(button_down):
			studio_button.button_down.connect(button_down)
		if not quit_game_button.button_down.is_connected(button_down):
			quit_game_button.button_down.connect(button_down)


#---------------------------------- Button Hover Handle
func button_hoverd() -> void:
	# TODO play hover sound
	pass

func preparation_buttons_hovered() -> void:
	if check_buttons():
		if not play_button.mouse_entered.is_connected(button_hoverd):
			play_button.mouse_entered.connect(button_hoverd)
		if not studio_button.mouse_entered.is_connected(button_hoverd):
			studio_button.mouse_entered.connect(button_hoverd)
		if not quit_game_button.mouse_entered.is_connected(button_hoverd):
			quit_game_button.mouse_entered.connect(button_hoverd)


#---------------------------------------- Check Button Handle
func check_buttons() -> bool:
	if play_button == null or studio_button == null or quit_game_button == null:
		return false
	return true