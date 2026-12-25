extends Node2D
## Runs the three game states: ready, playing and game over.

enum State { READY, PLAYING, GAME_OVER }

const SAVE_PATH := "user://highscore.cfg"

@export var ground_obstacles: Array[PackedScene] = []
@export var air_obstacles: Array[PackedScene] = []
@export var scroll_speed := 250.0
## Sets the flying speed in meters: 250 px/s at 60 px per meter is about 4 m/s.
@export var pixels_per_meter := 60.0
## Smallest opening when there is something both below and above.
@export var gap_size := 230.0
## Horizontal distance between obstacles.
@export var obstacle_spacing := 420.0
## Share of spots with only a ground obstacle, and with only a flyer. The rest get both.
@export_range(0.0, 1.0) var ground_only_chance := 0.4
@export_range(0.0, 1.0) var air_only_chance := 0.35

## The ground stays this far above the bottom of the screen.
const GROUND_HEIGHT := 60.0
## Screens narrower than this get black bars instead of a taller playfield.
const MIN_ASPECT := 4.0 / 3.0

var state := State.READY
## Meters flown in this round.
var score := 0
var best := 0
var _distance := 0.0
## Where the latest spot for obstacles is now. Scrolls with the ground.
var _last_spot_x := 0.0
var can_restart := false

@onready var team: SleighTeam = $Team
@onready var obstacles: Node2D = $Obstacles
@onready var ground: Node2D = $Ground
@onready var background: Node2D = $Background
@onready var snow: CPUParticles2D = $Snow
@onready var score_label: Label = $HUD/Score
@onready var message_label: Label = $HUD/Message


func _ready() -> void:
	best = _load_best()
	team.crashed.connect(_game_over)
	get_viewport().size_changed.connect(_fit_to_screen)
	_fit_to_screen()
	var how := "Tryck på skärmen" if _is_mobile() else "Mellanslag eller klick"
	message_label.text = "FlappySanta\n\n%s\nför att flyga" % how


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("flap"):
		return
	match state:
		State.READY:
			_start()
			team.flap()
		State.PLAYING:
			team.flap()
		State.GAME_OVER:
			if can_restart:
				get_tree().reload_current_scene()


func _process(delta: float) -> void:
	if state == State.GAME_OVER:
		return
	ground.scroll(scroll_speed * delta)
	if state != State.PLAYING:
		return
	_distance += scroll_speed * delta
	score = int(_distance / pixels_per_meter)
	score_label.text = "%d m" % score
	for obstacle: Obstacle in obstacles.get_children():
		obstacle.position.x -= (scroll_speed + obstacle.fly_speed) * delta
		if obstacle.position.x < -obstacle.display_width:
			obstacle.queue_free()
	_last_spot_x -= scroll_speed * delta
	_fill_with_obstacles()
	if team.lowest_y() > ground.position.y - 40.0:
		_game_over()


func _start() -> void:
	state = State.PLAYING
	message_label.text = ""
	team.active = true
	_spawn_obstacles(get_viewport_rect().size.x * 0.7)
	_fill_with_obstacles()


## Adds obstacles until there is one waiting just outside the right edge.
func _fill_with_obstacles() -> void:
	while _last_spot_x < get_viewport_rect().size.x + 100.0:
		_spawn_obstacles(_last_spot_x + obstacle_spacing)


## Places a ground obstacle, a flyer, or both with an opening between them.
func _spawn_obstacles(x: float) -> void:
	_last_spot_x = x
	var floor_y := ground.position.y
	var roll := randf()
	var has_ground := roll < ground_only_chance or roll >= ground_only_chance + air_only_chance
	var has_air := roll >= ground_only_chance
	var ground_top := floor_y

	if has_ground:
		var standing: Obstacle = ground_obstacles.pick_random().instantiate()
		standing.position = Vector2(x, floor_y)
		ground_top = floor_y - standing.get_size().y
		obstacles.add_child(standing)

	if has_air:
		var flyer: Obstacle = air_obstacles.pick_random().instantiate()
		var half := flyer.get_size().y / 2.0 + flyer.bob_height
		var highest := 30.0 + half
		var lowest := floor_y - 250.0
		if has_ground:
			lowest = ground_top - gap_size - half
		# Skip the flyer if the opening would get too small.
		if lowest < highest and has_ground:
			flyer.free()
			return
		# Start further away the faster it is, so that it reaches the team at the same
		# moment as this spot does. That keeps the opening where it was planned.
		var speed_ratio := (scroll_speed + flyer.fly_speed) / scroll_speed
		var start_x := team.position.x + (x - team.position.x) * speed_ratio
		flyer.position = Vector2(start_x, randf_range(highest, maxf(lowest, highest)))
		obstacles.add_child(flyer)


## Keeps the game in landscape and places things according to the screen size.
func _fit_to_screen() -> void:
	var window := get_window()
	var aspect := Window.CONTENT_SCALE_ASPECT_EXPAND
	if float(window.size.x) / window.size.y < MIN_ASPECT:
		aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	if window.content_scale_aspect != aspect:
		window.content_scale_aspect = aspect
	var screen := get_viewport_rect().size
	ground.position.y = screen.y - GROUND_HEIGHT
	ground.queue_redraw()
	background.queue_redraw()
	snow.position.x = screen.x / 2.0
	snow.emission_rect_extents.x = screen.x / 2.0 + 100.0


func _game_over() -> void:
	if state != State.PLAYING:
		return
	state = State.GAME_OVER
	team.active = false
	if score > best:
		best = score
		_save_best()
	message_label.text = "God jul ändå!\n\nSträcka: %d m\nRekord: %d m\n\n%s för att försöka igen" % [score, best, "Tryck" if _is_mobile() else "Klicka"]
	# Short pause to prevent an accidental restart.
	await get_tree().create_timer(0.6).timeout
	can_restart = true


## True for mobile apps and for web builds opened on a phone or tablet.
func _is_mobile() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")


func _load_best() -> int:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return 0
	return config.get_value("score", "best_meters", 0)


func _save_best() -> void:
	var config := ConfigFile.new()
	config.set_value("score", "best_meters", best)
	config.save(SAVE_PATH)
