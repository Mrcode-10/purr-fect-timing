extends Control

@export var progress_bar : ProgressBar
@export var animation_duration : float = 0.2
var tween : Tween

#---------------------------------- Ready Handle
func _ready() -> void:
	preparation_progress_bar()

#---------------------------------- Progress Bar Handle
func progress_bar_animation(_value : float) -> void:
	if progress_bar == null:
		return
	if tween and tween.is_valid():
		tween.kill()
	tween = create_tween()
	tween.tween_property(
		progress_bar , "value" , _value , animation_duration
	)

func preparation_progress_bar() -> void:
	if progress_bar == null:
		return
	if not PlayerManager.change_health.is_connected(progress_bar_animation):
		PlayerManager.change_health.connect(progress_bar_animation)
	progress_bar.value = PlayerManager.health