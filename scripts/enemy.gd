extends CharacterBody2D

const EnemyProjectile = preload("res://scripts/projectile.gd")

var enemy_kind := "Idiot King"
var stage := 1
var max_health := 180.0
var health := max_health
var attack_timer := 1.0
var special_timer := 4.0
var wobble := 0.0

func _ready():
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 46
	shape.shape = circle
	add_child(shape)

func _physics_process(delta):
	wobble += delta
	attack_timer -= delta
	special_timer -= delta
	if attack_timer <= 0:
		perform_attack()
		attack_timer = 1.25 if enemy_kind == "Noodle Arm" else 1.7
	if special_timer <= 0:
		perform_special()
		special_timer = 5.0

	if enemy_kind == "Noodle Arm":
		var target := Vector2(640, 360)
		velocity = (target-position).normalized()*35
		move_and_slide()
	queue_redraw()

func perform_attack():
	for i in range(8 if enemy_kind == "Noodle Arm" else 6):
		var p := EnemyProjectile.new()
		p.position = position
		var a := i * TAU / (8 if enemy_kind == "Noodle Arm" else 6)
		p.velocity = Vector2(cos(a), sin(a))* (230 if enemy_kind == "Noodle Arm" else 180)
		p.damage = 10.0
		p.projectile_color = Color(0.9,0.55,0.15) if enemy_kind == "Idiot King" else Color(0.45,0.9,0.3)
		get_parent().add_child(p)

func perform_special():
	if enemy_kind == "Idiot King":
		for i in range(16):
			var p := EnemyProjectile.new()
			p.position = position
			p.velocity = Vector2.from_angle(i*TAU/16.0)*320
			p.damage = 12
			p.projectile_color = Color.ORANGE
			get_parent().add_child(p)
	else:
		var p1 := get_parent().p1
		var p2 := get_parent().p2
		for p in [p1,p2]:
			p.velocity = (p.position-position).normalized()*700

func take_damage(amount: float):
	health -= amount
	if health <= 0:
		get_parent().score += 1000
		get_parent().camera_shake = 0.5
		queue_free()

func _draw():
	var c := Color(0.95,0.48,0.15) if enemy_kind == "Idiot King" else Color(0.45,0.95,0.35)
	draw_circle(Vector2.ZERO, 46, c)
	draw_circle(Vector2.ZERO, 34, c.darkened(0.25))
	if enemy_kind == "Idiot King":
		draw_circle(Vector2(-14,-8), 5, Color.BLACK)
		draw_circle(Vector2(14,-8), 5, Color.BLACK)
		draw_arc(Vector2.ZERO, 24, 0.2, PI-0.2, 16, Color.WHITE, 4)
	else:
		draw_line(Vector2(-40,20), Vector2(-95,50), c, 18)
		draw_line(Vector2(40,20), Vector2(95,50), c, 18)
