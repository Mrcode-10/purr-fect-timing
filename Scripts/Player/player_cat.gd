class_name Player

extends CharacterBody2D

enum State {
	IDLE , WALK , RUN , HIT , DEATH , JUMP , FALL
}

@export var health_edge : float = 30.0
@export var walk_speed : float = 200
@export var run_speed : float = 360
@export var jump_velocity : float = -400.0
@export var wait_time_coyote_jump : float = 0.3
@export var wait_time_buffer_jump : float = 0.15
@export var wait_time_jumping : float = 0.3
@export var gravity_scale : float = 2
@export var wait_time_reload : float = 1
var speed : float = 300.0
var state : State = State.IDLE
var is_can_change_animation : bool = true
var can_jump : bool = false
var is_pressed_jump : bool = false
var timer_coyote_jump_started : bool = false
var is_jumping : bool = false
var is_dead : bool = false
var shader : ShaderMaterial
@onready var animated_sprite : AnimatedSprite2D = $AnimatedSprite2D
@onready var timer_coyote_jump : Timer = $Timers/CoyoteJumpTimer
@onready var timer_buffer_jump : Timer = $Timers/PressedJumpTimer
@onready var timer_jumping : Timer = $Timers/JumpingTimer
@onready var particle_animated_sprite : AnimatedSprite2D = $AnimatedSprite2D2

#--------------------------------------------- Ready Handle
func _ready() -> void:
	shader = animated_sprite.material as ShaderMaterial
	preparation_animation_finished()
	preparation_coyote_jump_timer()
	preparation_buffer_jump()
	preparation_jumping()
	preparation_death_hit()

#--------------------------------------------- Physics Handle

func _physics_process(delta: float) -> void:
	velocity.x = 0
	# Add the gravity.
	if not is_on_floor():
		if not timer_coyote_jump_started:
			coyote_jump_start()
		velocity += get_gravity() * delta * gravity_scale

	else:
		if is_dead:
			change_state(State.DEATH)
		coyote_jump_reset()

	if not can_move():
			move_and_slide()
			return

	# Handle jump.
	jump()

	# Movement Handle
	movement()

	update_animation()
	move_and_slide()

func can_move() -> bool :
	if state == State.DEATH or state == State.HIT or is_dead:
		return false
	return true

func set_speed_velocity() -> void:
	if state == State.WALK:
		speed = walk_speed
	elif state == State.RUN:
		speed = run_speed

#---------------------------------------- State Handle
func change_state(_new_state : State) -> void:
	if state != _new_state and state != State.DEATH and is_can_change_animation:
		state = _new_state
		match state:
			State.IDLE:
				animated_sprite.play("idle")
			State.WALK:
				animated_sprite.play("walk")
			State.RUN:
				animated_sprite.play("run")
			State.HIT:
				is_can_change_animation = false
				animated_sprite.play("hurt")
			State.DEATH:
				is_can_change_animation = false
				animated_sprite.play("death")
			State.JUMP:
				animated_sprite.play("jump")
			State.FALL:
				animated_sprite.play("fall")


#--------------------------------------- Animation Handle
func update_animation() -> void:
	update_flip_h()
	if is_on_floor():
		if abs(velocity.x) > 0.1 :
			if Input.is_action_pressed("shift"):
				change_state(State.RUN)
				speed = run_speed
			else:
				change_state(State.WALK)
				speed = walk_speed
		else:
			change_state(State.IDLE)
	else:
		if velocity.y > 0.1:
			if state != State.FALL:
				change_state(State.FALL)
		elif velocity.y < -0.1:
			if state != State.JUMP:
				change_state(State.JUMP)


func update_flip_h() -> void:
	if velocity.x > 0.1 :
		if animated_sprite.flip_h:
			animated_sprite.flip_h = false
	elif velocity.x < -0.1 :
		if not animated_sprite.flip_h:
			animated_sprite.flip_h = true

#----------------------------------------- Animation Finished Handle
func animation_finished() -> void:
	if animated_sprite.animation == "death":
		PlayerManager.reset()
		await get_tree().create_timer(wait_time_reload).timeout
		# TODO change this to save point
		get_tree().reload_current_scene()
	elif animated_sprite.animation == "hurt":
		is_can_change_animation = true
		update_animation()

func particle_animation_finished() -> void:
	particle_animated_sprite.set_deferred(
		"visible" , false
	)

func preparation_animation_finished() -> void:
	if not animated_sprite.animation_finished.is_connected(animation_finished):
		animated_sprite.animation_finished.connect(animation_finished)
	if not particle_animated_sprite.animation_finished.is_connected(particle_animation_finished):
		particle_animated_sprite.animation_finished.connect(particle_animation_finished)
	particle_animated_sprite.set_deferred("visible",false)

#----------------------------------------- Coyote Jump Handle
func coyote_jump_reset() -> void:
	can_jump = true
	timer_coyote_jump_started = false
	if not timer_coyote_jump.is_stopped():
		timer_coyote_jump.stop()

func coyote_jump_timer_timeout() -> void:
	can_jump = false

func coyote_jump_start() -> void:
	timer_coyote_jump_started = true
	if timer_coyote_jump.is_stopped():
		timer_coyote_jump.start()

func preparation_coyote_jump_timer() -> void:
	if not timer_coyote_jump.timeout.is_connected(coyote_jump_timer_timeout):
		timer_coyote_jump.timeout.connect(coyote_jump_timer_timeout)
	timer_coyote_jump.one_shot = true
	timer_coyote_jump.wait_time = wait_time_coyote_jump


#---------------------------------------------- Buffer Jump
func buffer_jump_reset() -> void:
	is_pressed_jump = false
	if not timer_buffer_jump.is_stopped():
		timer_buffer_jump.stop()

func buffer_jump_start() -> void:
	is_pressed_jump = true
	if not timer_buffer_jump.is_stopped():
		timer_buffer_jump.stop()
	timer_buffer_jump.start()

func buffer_jump_timeout() -> void:
	is_pressed_jump = false

func preparation_buffer_jump() -> void:
	if not timer_buffer_jump.timeout.is_connected(buffer_jump_timeout):
		timer_buffer_jump.timeout.connect(buffer_jump_timeout)
	timer_buffer_jump.one_shot = true
	timer_buffer_jump.wait_time = wait_time_buffer_jump

#---------------------------------------- Jumping Handle
func jumping_timer_timeout() -> void:
	is_jumping = false

func jumping_start() -> void:
	if timer_jumping.is_stopped():
		timer_jumping.start()
	is_jumping = true

func jumping_reset() -> void:
	if not timer_jumping.is_stopped():
		timer_jumping.stop()
	is_jumping = false

func preparation_jumping() -> void:
	if not timer_jumping.timeout.is_connected(jumping_timer_timeout):
		timer_jumping.timeout.connect(jumping_timer_timeout)
	timer_jumping.one_shot = true
	timer_jumping.wait_time = wait_time_jumping

#--------------------------------------- Movement Jump Handle
func jump() -> void:
	if Input.is_action_just_pressed("jump"):
		buffer_jump_start()
	if is_pressed_jump and can_jump:
		can_jump = false
		buffer_jump_reset()
		jumping_start()
	if is_jumping:
		velocity.y = jump_velocity
	if Input.is_action_just_released("jump"):
		jumping_reset()

func movement() -> void:
	var direction := Input.get_axis("move_left", "move_right")
	set_speed_velocity()
	if direction:
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

#-------------------------------------- Player Manager Handle
func death() -> void:
	is_dead = true
	# reset every thing
	jumping_reset()
	buffer_jump_reset()
	coyote_jump_reset()

func hit() -> void:
	change_state(State.HIT)

func change_health(_value : float) -> void:
	if _value >= health_edge:
		shader.set_shader_parameter(
			"red_percent" , 0.0
		)
		print_debug("Health Is Great!")
	elif _value < health_edge and _value > 0 :
		shader.set_shader_parameter(
			"red_percent" , 0.5
		)
		print_debug("Health Is Bad")
	elif _value <= 0:
		shader.set_shader_parameter(
			"red_percent" , 0.0
		)

func increase_health() -> void:
	particle_animated_sprite.set_deferred("visible" , true)
	particle_animated_sprite.play("default")

func preparation_death_hit() -> void:
	if not PlayerManager.player_dead.is_connected(death):
		PlayerManager.player_dead.connect(death)
	if not PlayerManager.player_get_hurt.is_connected(hit):
		PlayerManager.player_get_hurt.connect(hit)
	if not PlayerManager.change_health.is_connected(change_health):
		PlayerManager.change_health.connect(change_health)
	if not PlayerManager.health_increase_signal.is_connected(increase_health):
		PlayerManager.health_increase_signal.connect(increase_health)

#-------------------------------------- Damage Handle
func take_damage(_value : float) -> void:
	PlayerManager.decrease_health(_value)



#-------------------------------------- Input Handle
func _unhandled_input(_event: InputEvent) -> void:
	# BEGIN DEBUG
	if OS.is_debug_build():
		if _event.is_action_pressed("death"):
			PlayerManager.decrease_health(1000)
		elif _event.is_action_pressed("debug_hurt"):
			PlayerManager.decrease_health(20)
		elif _event.is_action_pressed("debug_increase_health"):
			PlayerManager.increase_health(20)
	# END DEBUG
