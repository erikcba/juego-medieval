extends CharacterBody2D


@export var speed = 100.0
@export var gravity = 980.0

var direction = 1
var hp = 3
var is_dead = false

@onready var floor_detector =$RayCast2D
@onready var sprite = $AnimatedSprite2D

func _physics_process(delta):
	# 1. Gravedad
	if not is_on_floor():
		velocity.y += gravity * delta
		
	if is_dead:
		move_and_slide()
		return

	# 2. Lógica de giro (Pared O Precipicio)
	# Si choca pared O (está en el suelo Y el raycast NO detecta suelo)
	if is_on_wall() or (is_on_floor() and not floor_detector.is_colliding()):
		flip_direction()
	
	# 3. Movimiento
	velocity.x = direction * speed
	move_and_slide()

func flip_direction():
	direction *= -1
	
	# Voltear el sprite visualmente
	sprite.flip_h = direction < 0
	
	# IMPORTANTE: Mover el RayCast al otro lado
	# Si el raycast estaba en x = 10, ahora va a x = -10
	floor_detector.position.x = abs(floor_detector.position.x) * direction

func take_damage(amount):
	hp = hp - amount
	
	# Efecto visual simple: Ponerse rojo al recibir golpe
	sprite.play("hurt")
	# Crear un timer temporal para volver al color normal
	var timer = get_tree().create_timer(0.2)
	await timer.timeout
	sprite.play("idle")
	
	# 3. Comprobar si murió
	if hp <= 0:
		die()
		
func die():
	is_dead = true
	velocity.x = 0
	sprite.play("death")
	var timer = get_tree().create_timer(1)
	await timer.timeout
	queue_free()


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		print("Choque con jugador detectado")
		# 2. Calculamos la diferencia de altura
		# Si (y) del jugador es MENOR que la del enemigo, significa que está ARRIBA.
		if body.has_method("take_damage"):
			print("El enemigo ha golpeado al jugador")
			body.take_damage(1)
