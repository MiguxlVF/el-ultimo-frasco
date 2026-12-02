class_name Crate
extends CharacterBody2D
## Wooden crate Pepe can push. It falls with gravity, so it can be used as a
## step or dropped into place (also onto pressure plates). If it falls out of
## the level it reappears.

const GRAVITY := 900.0

var home := Vector2.ZERO
var death_y := 1000.0
var _carry := 0.0 # horizontal speed of the last shove, kept when it slides off a ledge
var _shoved := false
var _sprite: Sprite2D
var _scrape: CPUParticles2D
var _scrape_t := 0.0


func _ready() -> void:
	collision_layer = 1
	collision_mask = 1
	home = position
	var cs := CollisionShape2D.new()
	cs.shape = RectangleShape2D.new()
	cs.shape.size = Vector2(16, 16)
	cs.position.y = -8
	add_child(cs)
	_sprite = Sprite2D.new()
	_sprite.texture = Art.tex("crate")
	_sprite.position.y = -8
	add_child(_sprite)
	_scrape = CPUParticles2D.new()
	_scrape.emitting = false
	_scrape.one_shot = true
	_scrape.amount = 3
	_scrape.lifetime = 0.3
	_scrape.explosiveness = 1.0
	_scrape.direction = Vector2(0, -1)
	_scrape.spread = 60.0
	_scrape.initial_velocity_min = 10.0
	_scrape.initial_velocity_max = 25.0
	_scrape.gravity = Vector2(0, 60)
	_scrape.color = Color(0.9, 0.8, 0.6, 0.8)
	_scrape.local_coords = false
	add_child(_scrape)


## Moves the crate `dx` pixels right now (called by the player before it moves).
## Returns how far it really went: walls stop it.
func shove(dx: float) -> float:
	if not is_on_floor():
		return 0.0
	var hit := move_and_collide(Vector2(dx, 0.0))
	var moved := dx if hit == null else hit.get_travel().x
	_carry = moved / get_physics_process_delta_time()
	_shoved = absf(moved) > 0.01
	return moved


func _physics_process(delta: float) -> void:
	velocity.y = minf(velocity.y + GRAVITY * delta, 400.0)
	if is_on_floor():
		velocity.x = 0.0 # it only moves when shoved
	else:
		velocity.x = _carry
		_carry *= 0.92
	move_and_slide()
	# Wobble and kick up dust while it scrapes along the counter.
	_sprite.rotation = sin(Time.get_ticks_msec() / 40.0) * 0.04 if _shoved else 0.0
	_scrape_t -= delta
	if _shoved and _scrape_t <= 0.0:
		_scrape_t = 0.18
		_scrape.position = Vector2(-signf(_carry) * 8.0, 0)
		_scrape.restart()
	_shoved = false
	if position.y > death_y:
		position = home
		velocity = Vector2.ZERO
		_carry = 0.0
