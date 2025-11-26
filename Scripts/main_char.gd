extends CharacterBody2D

const SPEED = 200.0
const JUMP_VELOCITY = -400.0
@onready var animation = $AnimatedSprite2D
@onready var sword_hitbox = $Sword_area/CollisionShape2D
var is_attacking = false
var damage_amount = 3
var hp = 10

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

# INPUT DE ATAQUE
	if Input.is_action_just_pressed("attack"):
		attack()

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("mov_L", "mov_R")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	animations(direction)
	


	if direction != 0:
		animation.flip_h = direction < 0
		$Sword_area.scale.x = direction
		

func attack():
	is_attacking = true
	animation.play("attack") # Asegúrate de tener una animacion llamada "attack"
	
	# 1. Activar la hitbox para detectar enemigos
	sword_hitbox.disabled = false
	
	# 2. Esperar a que termine la animación
	await animation.animation_finished
	
	# 3. Apagar hitbox y volver a la normalidad
	sword_hitbox.disabled = true
	is_attacking = false
	animation.play("idle")

func animations(direction):
	if is_attacking:
		return
	
	if is_on_floor():
		if direction == 0:
			animation.play("idle")
		else:
			animation.play("run")
	else :
		if velocity.y<0:
			animation.play("jump")
		elif velocity.y>0:
			animation.play("fall")


func _on_sword_area_body_entered(body):
	if body.is_in_group("Enemies"):
		if body.has_method("take_damage"):
			body.take_damage(damage_amount)

func bounce():
	velocity.y = -300

func take_damage(amount):
	hp -= amount
	
	# 1. CORRECCIÓN DEL PRINT (Usando coma)
	print("Vida restante: ", hp)
	
	# 2. FEEDBACK VISUAL (Mejor que una animación que se corta)
	# Hacemos que el personaje parpadee en rojo
	modulate = Color.RED
	var timer = get_tree().create_timer(0.2)
	await timer.timeout
	modulate = Color.WHITE # Volver al color normal
	
	# 3. CHEQUEO DE MUERTE
	if hp <= 0:
		die()

func die():
	print("Game Over")
	# Aquí recargas la escena o muestras menú
	get_tree().reload_current_scene()
