class_name EnemyBase

extends CharacterBody2D

enum State {
	IDLE , MOVE , DEATH
}

@export var max_health : float = 10
@export var damage : float = 10.0
@export var speed : float = 300.0
@export var wait_time_damage : float = 0.5
var state : State = State.IDLE
var player : Player
var is_invulnerable_or_dead : bool = false
var is_dead : bool = false
var direction : float = 1.0
var is_on_screen : bool = false
var shader : ShaderMaterial
var health : float
@onready var animated_sprite : AnimatedSprite2D = $AnimatedSprite2D
@onready var ray_cast_left : RayCast2D = $RayCastNodes/RayCastLeft
@onready var ray_cast_right : RayCast2D = $RayCastNodes/RayCastRight
@onready var ray_cast_left_bottom : RayCast2D = $RayCastNodes/RayCastLeftBottom
@onready var ray_cast_right_bottom : RayCast2D = $RayCastNodes/RayCastRightBottom
@onready var area_damage : Area2D = $DamageArea
@onready var timer_damage : Timer = $Timers/DamageTimer
@onready var visible_on_screen_notifier : VisibleOnScreenNotifier2D = (
	$VisibleOnScreenNotifier2D
)
@onready var particle_animated_sprite : AnimatedSprite2D = (
	$ParticleSprite
)

#------------------------------------------- Preparation Handle
func _ready() -> void:
	preparation_particle_animated_sprite()
	preparation_visible_on_screen()
	preparation_area_damage()
	preparation_damage_timer()
	shader = animated_sprite.material as ShaderMaterial
	health = max_health

#------------------------------------------- Physics Handle

func _physics_process(_delta: float) -> void:
	velocity.x = 0
	if not is_on_floor():
		velocity += get_gravity() * _delta
	movement()
	move_and_slide()
	update_flip_h()
	update_animation()


#----------------------------------------- Movement Handle
func movement() -> void:
	change_direction()
	if state == State.MOVE:		
		if is_on_floor():
			velocity.x = speed * direction

func change_direction() -> void:
	if ray_cast_left.is_colliding() or not ray_cast_left_bottom.is_colliding() :
		direction = 1
	
	elif ray_cast_right.is_colliding() or not ray_cast_right_bottom.is_colliding() :
		direction = -1

#---------------------------------------- Update Animation
func update_animation() -> void:
	if not is_on_floor() :
		return
	if is_on_screen:
		change_state(State.MOVE)
	else :
		change_state(State.IDLE)

func update_flip_h() -> void:
	if velocity.x > 0 :
		if animated_sprite.flip_h :
			animated_sprite.flip_h = false
	elif velocity.x < 0 :
		if not animated_sprite.flip_h :
			animated_sprite.flip_h = true

#--------------------------------------- State Handle
func change_state(_new_state : State) -> void:
	if state != State.DEATH and _new_state != state:
		state = _new_state
		match state :
			State.IDLE:
				animated_sprite.play("idle")
			State.MOVE:
				animated_sprite.play("move")
			State.DEATH:
				particle_animation_start()

#------------------------------------- Visible On Screen Notifer Handle

func visible_on_screen_entered() -> void:
	is_on_screen = true

func visible_on_screen_exited() -> void:
	is_on_screen = false

func preparation_visible_on_screen() -> void:
	if not visible_on_screen_notifier.screen_entered.is_connected(visible_on_screen_entered):
		visible_on_screen_notifier.screen_entered.connect(visible_on_screen_entered)
	if not visible_on_screen_notifier.screen_exited.is_connected(visible_on_screen_exited):
		visible_on_screen_notifier.screen_exited.connect(visible_on_screen_exited)

#------------------------------------ Take Damage Handle
func take_damage(damage_number:float) -> void :
	if not is_invulnerable_or_dead and not is_dead :
		health = maxf(health-damage_number,0)
		# Death handle
		if health == 0 :
			is_dead = true
			death()
		if shader == null :
			return
		if health > max_health/2 :
			shader.set_shader_parameter(
				"red_percent" , 0.0
			)
		elif health > 0 and health <= max_health / 2:
			shader.set_shader_parameter(
				"red_percent" , 0.5
			)


#--------------------------------- Death Handle
func death() -> void :
	area_damage.set_deferred("monitoring" , false)
	if not timer_damage.is_stopped() :
		timer_damage.stop()
	change_state(State.DEATH)


#---------------------------------- Particle Animation Handle
func particle_animation_finish() -> void:
	# TODO spawn something for heal player
	queue_free()

func particle_animation_start() -> void:
	animated_sprite.hide()
	particle_animated_sprite.show()
	particle_animated_sprite.play("start")

func preparation_particle_animated_sprite() -> void:
	if not particle_animated_sprite.animation_finished.is_connected(particle_animation_finish):
		particle_animated_sprite.animation_finished.connect(particle_animation_finish)
	particle_animated_sprite.hide()

#------------------------------------- Damage Handle
func damage_area_body_entered(body: Node2D) -> void:
	if body is not Player :
		return
	if body.has_method("take_damage") :
		body.take_damage(damage)
		player = body as Player
		if timer_damage.is_stopped() :
			timer_damage.start()


func damage_area_body_exited(body: Node2D) -> void:
	if body is not Player :
		return
	player = null
	if not timer_damage.is_stopped() :
		timer_damage.stop()

func preparation_area_damage() -> void:
	if not area_damage.body_entered.is_connected(damage_area_body_entered):
		area_damage.body_entered.connect(damage_area_body_entered)
	if not area_damage.body_exited.is_connected(damage_area_body_exited):
		area_damage.body_exited.connect(damage_area_body_exited)

#---------------------------------- Damage Timer Handle
func damage_timer_timeout() -> void:
	if player == null :
		return
	player.take_damage(damage)

func preparation_damage_timer() -> void:
	if not timer_damage.timeout.is_connected(damage_timer_timeout):
		timer_damage.timeout.connect(damage_timer_timeout)
	timer_damage.wait_time = wait_time_damage
	timer_damage.one_shot = false

#---------------------------------- Debug And Test Part
func _unhandled_input(event: InputEvent) -> void:
	if OS.is_debug_build():
		if event.is_action_pressed("debug_enemy_take_damage"):
			take_damage(20)
