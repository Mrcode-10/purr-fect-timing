extends Node

signal change_health(value)
signal player_dead
signal player_get_hurt
signal health_increase_signal

var health : float = 100 :
	set(value):
		health = value
		change_health.emit(health)

var _can_get_damage : bool = true
var _is_player_alive : bool = true
var _i_frame_time : float = 1


#---------------------------------- Health Handle
func decrease_health(_value : float) -> void:
	if _can_get_damage and _is_player_alive:
		health = maxf(health-_value , 0)
		if health == 0:
			_is_player_alive = false
			player_dead.emit()
		else:
			_i_frame_start()
			player_get_hurt.emit()

func increase_health(_value : float) -> void:
	if _is_player_alive:
		health = minf(health + _value , 100)
		health_increase_signal.emit()

func _i_frame_start() -> void:
	_can_get_damage = false
	await get_tree().create_timer(_i_frame_time).timeout
	_can_get_damage = true

#----------------------------------------------- Reset Handle
func reset() -> void:
	health = 100
	_can_get_damage = true
	_is_player_alive = true
