extends CharacterBody2D

var speed: float = 400.0
var gravity: float = 750.0

func _physics_process(delta: float) -> void:
	velocity.y += gravity * delta
	var collision = move_and_collide(velocity * delta)
	if collision:
		destroy_self()

func launch(target_pos: Vector2) -> void:
		var dx = target_pos.x - global_position.x
		var dy = target_pos.y - global_position.y
		var time = abs(dx) / 300.0
		if time < 0.1: time = 0.1
		velocity.x = dx / time
		velocity.y = (dy - (0.5 * gravity * time * time)) / time

func destroy_self() -> void:
	$Sprite2D.visible = false
	$"breakparticles FX/GPUParticles2D".restart()
	$Breaksound.play()
	await get_tree().create_timer(2).timeout
	queue_free()
