class_name SleighTeam
extends Node2D
## The player steers the reindeer, which pulls the sleigh after it.

signal crashed

@export var fall_gravity := 1300.0
@export var flap_velocity := -420.0
@export var max_fall_speed := 600.0

@export_group("Sleigh")
## How sluggish the sleigh is, in seconds. Lower is stiffer.
@export var follow_time := 0.08
## Largest height difference between the reindeer and the sleigh.
@export var max_stretch := 35.0
@export var rein_sag := 7.0

var velocity := 0.0
var active := false
var _time := 0.0

@onready var reindeer: TeamMember = $Reindeer
@onready var sleigh: TeamMember = $Sleigh


func _ready() -> void:
	reindeer.crashed.connect(crashed.emit)
	sleigh.crashed.connect(crashed.emit)


func flap() -> void:
	velocity = flap_velocity


func lowest_y() -> float:
	return maxf(reindeer.global_position.y, sleigh.global_position.y)


func _physics_process(delta: float) -> void:
	if active:
		velocity = minf(velocity + fall_gravity * delta, max_fall_speed)
		reindeer.position.y += velocity * delta
		# The ceiling stops you but is not deadly.
		var ceiling := 30.0 - position.y
		if reindeer.position.y < ceiling:
			reindeer.position.y = ceiling
			velocity = 0.0
		reindeer.tilt(velocity)
	elif velocity == 0.0:
		# Bob gently on the start screen.
		_time += delta
		reindeer.position.y = sin(_time * 3.0) * 8.0
	else:
		# Everything stays still after a crash.
		return
	_follow(delta)
	queue_redraw()


func _follow(delta: float) -> void:
	# Exponential smoothing: always moves toward the reindeer, so it never jerks back and forth.
	var weight := 1.0 - exp(-delta / follow_time)
	var target := lerpf(sleigh.position.y, reindeer.position.y, weight)
	target = clampf(target, reindeer.position.y - max_stretch, reindeer.position.y + max_stretch)
	var speed := (target - sleigh.position.y) / delta
	sleigh.position.y = target
	sleigh.tilt(speed if active else 0.0)


## The rein from Santa's hand to the reindeer. It tightens as they pull apart.
func _draw() -> void:
	var from := to_local(sleigh.rein_point.global_position)
	var to := to_local(reindeer.rein_point.global_position)
	var stretch := clampf(absf(reindeer.position.y - sleigh.position.y) / max_stretch, 0.0, 1.0)
	var control := (from + to) / 2.0 + Vector2(0.0, rein_sag * 2.0 * (1.0 - stretch))
	var points: PackedVector2Array = []
	for i in 17:
		var t := i / 16.0
		points.append(from.lerp(control, t).lerp(control.lerp(to, t), t))
	draw_polyline(points, Color("c99a2e"), 2.5, true)
