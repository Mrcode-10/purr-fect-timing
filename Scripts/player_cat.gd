extends CharacterBody2D

enum State {
	IDLE , WALK , RUN , RUN_TO_IDLE,
	IDLE_TO_RUN , HIT , DEATH , JUMP , FALL
}

@export var walk_speed : float = 200
@export var run_speed : float = 360
@export var jump_velocity : float = -400.0
var speed : float = 300.0
var state : State = State.IDLE
@onready var animated_sprite : AnimatedSprite2D = $AnimatedSprite2D


#--------------------------------------------- Physics Handle

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

	update_animation()
	move_and_slide()

#---------------------------------------- State Handle
func change_state(_new_state : State) -> void:
	if state != _new_state and state != State.DEATH:
		state = _new_state
		match state:
			State.IDLE:
				animated_sprite.play("idle")
			State.WALK:
				animated_sprite.play("walk")
			State.RUN:
				animated_sprite.play("run")
			State.RUN_TO_IDLE:
				animated_sprite.play("run_to_idle")
			State.IDLE_TO_RUN:
				animated_sprite.play("idle_to_run")
			State.HIT:
				animated_sprite.play("hurt")
			State.DEATH:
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
