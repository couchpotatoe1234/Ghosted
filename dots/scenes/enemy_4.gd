extends CharacterBody2D

enum State {
	WANDER,
	CHASE,
	WINDUP,
	CHARGE,
	STUN
}

@export var patrol_speed: float = 45.0
@export var chase_speed: float = 80.0
@export var charge_speed: float = 450.0
@export var gravity: float = 90.0
@export var patrol_distance: float = 120.0


var state = State.WANDER

var direction: int = 1
var start_position: Vector2

var charge_direction: Vector2 = Vector2.ZERO
var player: Node2D = null


@onready var detection = $DetectionArea
@onready var sprite = $AnimatedSprite2D
@onready var charge_timer = $ChargeTimer
@onready var stun_timer = $StunTimer

func _ready():
	start_position = global_position
	
	detection.body_entered.connect(_on_detection_body_entered)
	detection.body_exited.connect(_on_detection_body_exited)
	
	charge_timer.timeout.connect(_on_charge_timer_timeout)
	stun_timer.timeout.connect(_on_stun_timer_timeout)
	
	
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0
		
	match state:
		State.WANDER:
			wander()
		State.CHASE:
			chase()
		State.WINDUP:
			velocity.x = 0
		State.CHARGE:
			charge()
		State.STUN:
			velocity.x = move_toward(velocity.x, 0, 1500*delta)
			
	move_and_slide()

func wander():
	velocity.x = direction * patrol_speed
	
	if abs(global_position.x - start_position.x) >= patrol_distance:
		direction *= -1
		start_position = global_position
		
	update_facing()
	
	
func chase():
	if not is_instance_valid(player):
		state = State.WANDER
		return
		
	direction = int(sign(player.global_position.x - global_position.x))
	if direction == 0:
		direction = 1
		
	velocity.x = direction * chase_speed
	update_facing()
	if abs(player.global_position.x - global_position.x) < 100:
		begin_windup()
	
	
	
	
func begin_windup():
	
	state = State.WINDUP
	velocity.x = 0
	
	if is_instance_valid(player):
		var difference = player.global_position - global_position
		
		charge_direction = difference.normalized()
		
	charge_timer.start()
	

func _on_charge_timer_timeout():
	
	if state != State.WINDUP:
		return
	state = State.CHARGE

func charge():
	velocity = charge_direction * charge_speed
	
	update_facing_vector()
		
		
		
func begin_stun():
	state = State.STUN
	
	velocity = Vector2.ZERO
	
	stun_timer.start()
	
func _on_stun_timer_timeout():
	
	if is_instance_valid(player):
		state = State.CHASE
	else:
		state = State.WANDER
		
		
		
		
func update_facing():
	sprite.flip_h = direction < 0
	
func update_facing_vector():
	if abs(charge_direction.x) > 0.01:
		sprite.flip_h = charge_direction.x < 0
	
func _on_detection_body_entered(body):
	if body.is_in_group("player"):
		player = body
		state = State.CHASE
		
func _on_detection_body_exited(body):
	if body == player:
		player = null
		
		if state == State.CHASE:
			state = State.WANDER
