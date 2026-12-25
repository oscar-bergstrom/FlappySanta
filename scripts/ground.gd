extends Node2D
## Snow-covered ground scrolling past. The surface is uneven and always lies a
## little above the ground line, so that houses and trees stand firmly in the snow.

## The surface and the lumps repeat after this distance.
const PERIOD := 960.0
const STEP := 8.0
const SNOW := Color("f4f8ff")
const SHADE := Color("d5e0f2")

var _offset := 0.0
## Small lumps of snow: x = position within the period, y = depth, z = radius.
var _lumps: Array[Vector3] = []


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 40:
		_lumps.append(Vector3(rng.randf_range(0.0, PERIOD), rng.randf_range(0.0, 3.0), rng.randf_range(2.5, 6.0)))


func scroll(distance: float) -> void:
	_offset = fmod(_offset + distance, PERIOD)
	queue_redraw()


## Height of the snow at a point in the period. Negative is above the ground line.
func _surface(x: float) -> float:
	var angle := TAU * x / PERIOD
	return -9.0 + 3.5 * sin(angle * 5.0) + 2.0 * sin(angle * 13.0 + 1.3) + 1.2 * sin(angle * 29.0 + 2.0)


func _draw() -> void:
	var screen := get_viewport_rect().size
	var bottom := screen.y - position.y
	var top := PackedVector2Array()
	var x := -STEP
	while x <= screen.x + STEP:
		top.append(Vector2(x, _surface(x + _offset)))
		x += STEP

	var fill := top.duplicate()
	fill.append(Vector2(top[-1].x, bottom))
	fill.append(Vector2(top[0].x, bottom))
	draw_colored_polygon(fill, SNOW)

	# A soft shadow line further down gives the snow some depth.
	var shade := PackedVector2Array()
	for point in top:
		shade.append(Vector2(point.x, 22.0 + _surface(point.x + _offset + 300.0)))
	draw_polyline(shade, SHADE, 4.0, true)

	for lump in _lumps:
		var lump_x := fposmod(lump.x - _offset, PERIOD) - PERIOD
		while lump_x < screen.x + PERIOD:
			var center := Vector2(lump_x, _surface(lump.x) + lump.y)
			draw_circle(center, lump.z, SNOW, true, -1.0, true)
			lump_x += PERIOD
