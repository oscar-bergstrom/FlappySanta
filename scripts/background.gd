extends Node2D
## Night sky with stars and a moon.

var _stars: PackedVector2Array = []


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 24
	# Cover more than the base size so wide and tall screens get stars too.
	for i in 220:
		_stars.append(Vector2(rng.randf_range(0, 1600), rng.randf_range(0, 700)))


func _draw() -> void:
	var screen := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, screen), Color("1b2a52"))
	for star in _stars:
		draw_circle(star, 1.5, Color(1, 1, 0.85, 0.8))
	var moon := Vector2(screen.x - 110.0, 120.0)
	draw_circle(moon, 42.0, Color("fdf3c4"))
	draw_circle(moon - Vector2(18, 12), 36.0, Color("1b2a52"))
