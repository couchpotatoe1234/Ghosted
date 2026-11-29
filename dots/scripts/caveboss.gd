extends CharacterBody2D

enum State { IDLE, DASH, MELEE1, MELEE2, RANGED, BURROW_FLOOR, BURROW_CEILING, EMERGE_FLOOR, EMERGE_CEILING, JUMP, DIE, HIT}

var current_health: int = 30
var move_speed: float = 120.0
var dash_speed: float = 450.0
var jump_speed: float = -900.0
var current_state: State = State.IDLE
var phase: int = 1
var player: Node2D = null
var facing_dir: int = 1
var burrow_timer
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var state_timer: Timer = $StateTimer

func _ready() -> void: 
	player = get_tree().get_first_node_in_group("player")
	print(player)
	change_state(State.IDLE)

func _physics_process(delta: float) -> void:
	if current_state not in [State.BURROW_FLOOR, State.BURROW_CEILING]:
		velocity += get_gravity() * delta
	match current_state:
		State.IDLE:
			velocity.x = move_toward(velocity.x, 0, 20)
		State.DASH:
			velocity.x = facing_dir * dash_speed
			if is_on_wall():
				change_state(State.BURROW_FLOOR)
		State.JUMP:
			if is_on_ceiling():
				change_state(State.BURROW_CEILING)
		State.BURROW_CEILING:
			velocity = Vector2.ZERO
			var target_x = clamp(player.global_position.x, -200, 200)
			global_position.x = move_toward(global_position.x, target_x, 250 * delta)
			if abs(global_position.x - target_x) < 10.0 and burrow_timer > 0:
				change_state(State.EMERGE_CEILING)
		State.EMERGE_CEILING:
			velocity.x = 0
			if is_on_floor():
				change_state(State.IDLE)
			

func change_state(new_state: State) -> void:
	current_state = new_state
	facing_dir = sign(player.global_position.x - global_position.x)
	if facing_dir== 0: facing_dir = 1
	$Sprite2D.flip_h = (facing_dir < 0)
	match current_state:
		State.IDLE:
			anim_player.play("idle")
			state_timer.start(1.2)
		State.DASH:
			anim_player.play("dash")
			state_timer.start(0.6)
		State.JUMP:
			anim_player.play("jump")
			velocity.y = jump_speed
			velocity.x = facing_dir * 200.0
		State.BURROW_CEILING:
			anim_player.play("ceiling_burrow")
		State.EMERGE_CEILING:
			anim_player.play("ceiling_emerge")
		State.BURROW_FLOOR:
			velocity = Vector2.ZERO
			anim_player.play("floor_burrow")
