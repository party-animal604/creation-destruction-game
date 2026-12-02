extends Node2D

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")

var arena_center := Vector2(640, 360)
var enemy: CharacterBody2D
var wave := 1
var score := 0
var camera_shake := 0.0
var p1: CharacterBody2D
var p2: CharacterBody2D
var font := ThemeDB.fallback_font

func _ready():
	create_arena()
	p1 = create_player(Vector2(450, 420), true)
	p2 = create_player(Vector2(830, 420), false)
	spawn_enemy("Idiot King", 1)

func create_arena():
	var bg := ColorRect.new()
	bg.position = Vector2.ZERO
	bg.size = Vector2(1280, 720)
	bg.color = Color("191827")
	add_child(bg)

	for i in range(18):
		var ring := Line2D.new()
		ring.width = 2.0
		ring.default_color = Color(0.35, 0.35, 0.48, 0.25)
		var radius := 90.0 + i * 18.0
		for j in range(32):
			ring.add_point(arena_center + Vector2(cos(TAU*j/32.0), sin(TAU*j/32.0))*radius)
		add_child(ring)

func create_player(pos: Vector2, creation: bool) -> CharacterBody2D:
	var p: CharacterBody2D = CharacterBody2D.new()
	p.set_script(PlayerScript)
	p.position = pos
	p.creation = creation
	p.player_index = 0 if creation else 1
	add_child(p)
	return p

func spawn_enemy(kind: String, stage: int):
	var e: CharacterBody2D = CharacterBody2D.new()
	e.set_script(EnemyScript)
	e.position = Vector2(640, 240)
	e.enemy_kind = kind
	e.stage = stage
	e.max_health = 180.0 * stage
	e.health = e.max_health
	add_child(e)
	enemy = e

func _process(delta):
	if enemy == null or not is_instance_valid(enemy):
		if wave == 1:
			wave = 2
			get_tree().create_timer(1.0).timeout.connect(func(): spawn_enemy("Noodle Arm", 2))
		elif wave == 2:
			wave = 3

	if camera_shake > 0:
		camera_shake -= delta
		position = Vector2(randf_range(-camera_shake*8, camera_shake*8), randf_range(-camera_shake*8, camera_shake*8))
	else:
		position = Vector2.ZERO
	queue_redraw()

func _draw():
	draw_string(font, Vector2(30, 38), "WAVE %d  |  SCORE %d" % [wave, score], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)
	draw_string(font, Vector2(30, 68), "DUALSHOCK 4  |  Left stick: Move  •  Cross: Attack  •  Square: Power", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.8,0.8,0.9))
	draw_string(font, Vector2(30, 92), "P1 Creation (controller 1)  •  P2 Destruction (controller 2)", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.65,0.8,1.0))
	if enemy and is_instance_valid(enemy):
		var w := 360.0
		var ratio := clamp(enemy.health / enemy.max_health, 0.0, 1.0)
		draw_rect(Rect2(460, 110, w, 18), Color(0.12,0.12,0.18))
		draw_rect(Rect2(460, 110, w*ratio, 18), Color(0.95,0.45,0.45))
		draw_string(font, Vector2(460, 155), enemy.enemy_kind, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
	if wave == 3:
		draw_string(font, Vector2(640, 330), "VICTORY", HORIZONTAL_ALIGNMENT_CENTER, -1, 64, Color(1.0,0.85,0.25))
		draw_string(font, Vector2(640, 375), "Both villains defeated", HORIZONTAL_ALIGNMENT_CENTER, -1, 24, Color.WHITE)
