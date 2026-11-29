extends CharacterBody2D

enum State { IDLE, CHASE, MELEE1, MELEE2, RANGED, BURROW_DOWN, BURROW_UP, DIE, HIT}

var current_health: int = 30
var move_speed: float = 120
var current_state: State = State.IDLE
var phase: int = 1
var player: Node2D = null
@onready var anim_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void: 
	player = get_tree().get_node("Player")
	print(player)
	change_state(State.IDLE)

func _process(delta: float) -> void:
	match current_state:
		State.IDLE:
			velocity = Vector2.ZERO
		State.CHASE:
			var direction = global_position.direction_to(player.global_position)
			velocity = direction * move_speed
			move_and_slide()
		State.MELEE1:
			return
		State.MELEE2:
			return
		State.RANGED:
			return
		State.BURROW_DOWN:
			return
		State.BURROW_UP:
			return
		State.DIE:
			return
		State.HIT:
			return

func change_state(new_state: State) -> void:
	current_state = new_state
	match current_state:
		State.IDLE:
			anim_player.play("idle")
		State.CHASE:
			anim_player.play("chase")
		State.MELEE1:
			anim_player.play("melee1")
		State.MELEE2:
			anim_player.play("melee2")
		State.RANGED:
			anim_player.play("ranged")
		State.BURROW_DOWN:
			anim_player.play("burrow-down")
		State.BURROW_UP:
			anim_player.play("burrow-up")
		State.DIE:
			anim_player.play("die")
		State.HIT:
			anim_player.play("hit")
