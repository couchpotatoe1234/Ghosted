extends CharacterBody2D

enum State { IDLE, CHASE, DASH, MELEE1, MELEE2, RANGED, BURROW_FLOOR, BURROW_CEILING, EMERGE_FLOOR, EMERGE_CEILING, JUMP, DIE, HIT}

var current_health: int = 30
var move_speed: float = 150
var dash_speed: float = 500
var jump_speed: float = -900.0
var current_state: State = State.IDLE
var phase: int = 1
var player: Node2D = null
var facing_dir: int = 1
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var state_timer: Timer = $StateTimer
const PROJECTILE = preload("res://scenes/cavebossprojectile.tscn")

func _ready() -> void: 
	player = get_tree().get_first_node_in_group("player")
	change_state(State.IDLE)

func _physics_process(delta: float) -> void:
	if current_state not in [State.BURROW_FLOOR, State.BURROW_CEILING]:
		velocity += get_gravity() * delta
	match current_state:
		State.IDLE:
			velocity.x = move_toward(velocity.x, 0, 20)
			#makes it like slow down to 0 in 20 ticks or smth
		State.DASH:
			velocity.x = facing_dir * dash_speed
			if abs(player.global_position.x - global_position.x) < 50:
				if randi() % 2 == 0:
					change_state(State.MELEE1)
				else:
					change_state(State.MELEE2)
			elif is_on_wall():
				change_state(State.BURROW_FLOOR)
			#dashes untill it can hit the player if it hits the wall it goes into da groundddd
		State.MELEE1, State.MELEE2, State.RANGED:
			velocity.x = move_toward(velocity.x, 0, 50)
			#slows down when it attacks
		State.JUMP:
			if is_on_ceiling():
				change_state(State.BURROW_CEILING)
			#when it touches the ceiling it burritos
		State.BURROW_CEILING:
			velocity = Vector2.ZERO
			var target_x = clamp(player.global_position.x, -200, 200)
			global_position.x = move_toward(global_position.x, target_x, 250 * delta)
			#goes right above the player by aligning the x value
		State.EMERGE_CEILING:
			velocity.x = 0
			if is_on_floor():
				change_state(State.IDLE)
			#goes to idle once it hits the floor
		State.BURROW_FLOOR:
			velocity = Vector2.ZERO
			#stops movingggg
		State.EMERGE_FLOOR:
			velocity.x = 0
			if is_on_floor():
				change_state(State.IDLE)
			#like jumps up in a straight line and goes idle once it touches the floor
		State.CHASE:
			facing_dir = sign(player.global_position.x - global_position.x)
			if facing_dir == 0: facing_dir = 1
			$Sprite2D.flip_h = (facing_dir < 0)
			velocity.x = facing_dir * move_speed
			if abs(player.global_position.x - global_position.x) < 60:
				velocity.x = 0
				pick_next_attack()
	move_and_slide()
			

func change_state(new_state: State) -> void:
	current_state = new_state
	facing_dir = sign(player.global_position.x - global_position.x)
	if facing_dir== 0: facing_dir = 1
	$Sprite2D.flip_h = (facing_dir < 0)
	print(current_state)
	match current_state:
		State.IDLE:
			anim_player.play("idle")
			state_timer.start(1.2)
		State.DASH:
			anim_player.play("dash")
			state_timer.start(2.5)
		State.MELEE1:
			anim_player.play("melee1")
			state_timer.start(0.4)
		State.MELEE2:
			anim_player.play("melee2")
			state_timer.start(0.4)
		State.RANGED:
			anim_player.play("ranged")
			ranged_attack()
			state_timer.start(0.8)
		State.JUMP:
			anim_player.play("jump")
			velocity.y = jump_speed
			velocity.x = facing_dir * 200.0
		State.BURROW_CEILING:
			anim_player.play("ceiling_burrow")
			state_timer.start(1.5)
		State.EMERGE_CEILING:
			anim_player.play("ceiling_emerge")
			velocity.y = 600.0
		State.BURROW_FLOOR:
			velocity = Vector2.ZERO
			anim_player.play("floor_burrow")
			state_timer.start(1.0)
		State.EMERGE_FLOOR:
			global_position.x = player.global_position.x
			anim_player.play("floor_emerge")

func ranged_attack() -> void:
	var projectile = PROJECTILE.instantiate()
	projectile.global_position = global_position + Vector2(facing_dir * 30, -10)
	get_tree().current_scene.add_child(projectile)
	projectile.launch(player.global_position)

func _on_state_timer_timeout() -> void:
	match current_state:
		State.IDLE:
			pick_next_attack()
		State.DASH:
			if abs(player.global_position.x - global_position.x) < 50:
				if randi() % 2 == 0:
					change_state(State.MELEE1)
				else:
					change_state(State.MELEE2)
			else:
				change_state(State.IDLE)
		State.MELEE1, State.MELEE2, State.RANGED:
			change_state(State.IDLE)
		State.BURROW_CEILING:
			change_state(State.EMERGE_CEILING)
		State.BURROW_FLOOR:
			change_state(State.EMERGE_FLOOR)

func pick_next_attack() -> void:
		var distance_to_player = abs(player.global_position.x - global_position.x)
		if distance_to_player > 120:
			var far_choice = randi() % 2
			if far_choice == 0:
				change_state(State.CHASE)
			else:
				change_state(State.RANGED)
			return
		var choice = randi() % 3
		match choice: 
			0:
				change_state(State.MELEE1)
			1:
				change_state(State.MELEE2)
			2:
				change_state(State.JUMP)

func _on_fight_start() -> void:
	pass

func _on_fight_end() -> void:
	pass
