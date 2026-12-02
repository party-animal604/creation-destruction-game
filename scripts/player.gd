extends CharacterBody2D

const EnemyProjectile = preload("res://scripts/projectile.gd")

var creation := true
var player_index := 0
var max_health := 150.0
var health := max_health
var speed := 260.0
var attack_cooldown := 0.0
var dash_cooldown := 0.0
var invulnerable := 0.0
var facing := Vector2.RIGHT

# Godot assigns connected controllers device IDs starting at 0.
# Use one DualShock 4 per player: first controller is Creation, second is Destruction.
var device := 0

func _ready():
	device = player_index
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 22
	shape.shape = circle
	add_child(shape)

func _physics_process(delta):
	attack_cooldown -= delta
	dash_cooldown -= delta
	invulnerable -= delta

	var x := Input.get_joy_axis(device, JOY_AXIS_LEFT_X)
	var y := Input.get_joy_axis(device, JOY_AXIS_LEFT_Y)
	var move := Vector2(x, y)
	if move.length() > 0.20:
		move = move.normalized()
		facing = move
	velocity = move * speed
	move_and_slide()

	position.x = clamp(position.x, 60, 1220)
	position.y = clamp(position.y, 130, 650)

	# DualShock 4 standard mapping: Cross = A, Square = X.
	if attack_cooldown <= 0 and Input.is_joy_button_pressed(device, JOY_BUTTON_A):
		primary_attack()
		attack_cooldown = 0.35
	if dash_cooldown <= 0 and Input.is_joy_button_pressed(device, JOY_BUTTON_X):
		power_ability()
		dash_cooldown = 2.0
	queue_redraw()

func primary_attack():
	var game := get_parent()
	if not is_instance_valid(game.enemy):
		return
	var direction := game.enemy.position - position
	if direction.length() < 170:
		game.enemy.take_damage(12.0)
		game.camera_shake = 0.12
		if creation:
			spawn_construct(position + direction.normalized()*70)

func power_ability():
	var game := get_parent()
	if creation:
		for i in range(8):
			var a := i * TAU / 8.0
			spawn_construct(position + Vector2(cos(a), sin(a))*55)
	else:
		for i in range(6):
			var projectile := EnemyProjectile.new()
			projectile.position = position
			projectile.velocity = facing.rotated(i*0.18-0.45)*520
			projectile.damage = 18
			projectile.projectile_color = Color(0.55,0.25,1.0)
			get_parent().add_child(projectile)

func spawn_construct(pos: Vector2):
	var wall := CharacterBody2D.new()
	wall.position = pos
	wall.set_meta("construct", true)
	wall.set_meta("life", 3.5)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(48,48)
	shape.shape = rect
	wall.add_child(shape)
	wall.set_script(preload("res://scripts/construct.gd"))
	get_parent().add_child(wall)

func take_damage(amount: float):
	if invulnerable > 0:
		return
	health -= amount
	invulnerable = 0.7
	get_parent().camera_shake = 0.2
	if health <= 0:
		health = max_health
		position = Vector2(640 + randf_range(-100,100), 520)

func _draw():
	var c := Color(0.25,0.85,1.0) if creation else Color(1.0,0.35,0.25)
	draw_circle(Vector2.ZERO, 22, c)
	draw_circle(Vector2.ZERO, 12, c.lightened(0.35))
	draw_line(Vector2.ZERO, facing*38, Color.WHITE, 4)

	var ratio := health / max_health
	draw_rect(Rect2(-30,-42,60,6), Color(0.15,0.15,0.18))
	draw_rect(Rect2(-30,-42,60*clamp(ratio,0,1),6), c)
