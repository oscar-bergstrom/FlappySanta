class_name Obstacle
extends Area2D
## One obstacle, on the ground or in the air. The collision shape follows the
## visible parts of the image, so the texture can be swapped without other changes.

## Width of the image in game, so custom art gets the right size at any resolution.
@export var display_width := 100.0
## Ground obstacles stand on their bottom edge, flyers are centered.
@export var on_ground := false
## A flyer's own speed to the left, on top of the scrolling, in pixels per second.
@export var fly_speed := 0.0
## First level where this flyer appears. 0 is from the start.
@export var min_level := 0
## How far a flyer bobs up and down.
@export var bob_height := 0.0

var _base_y := 0.0
var _time := 0.0

@onready var sprite: Sprite2D = $Sprite2D


## Size in game. Works before the node is added to the scene.
func get_size() -> Vector2:
	var image_size := ($Sprite2D as Sprite2D).texture.get_size()
	return image_size * (display_width / image_size.x)


func _ready() -> void:
	_base_y = position.y
	_time = randf() * TAU
	var size := get_size()
	sprite.scale = Vector2.ONE * (display_width / sprite.texture.get_width())
	if on_ground:
		sprite.position.y = -size.y / 2.0
	_build_collision(sprite.position - size / 2.0)


func _process(delta: float) -> void:
	if bob_height > 0.0:
		_time += delta * 3.0
		position.y = _base_y + sin(_time) * bob_height


## Traces the opaque pixels of the image into collision polygons.
func _build_collision(top_left: Vector2) -> void:
	var image := sprite.texture.get_image()
	if image.is_compressed():
		image.decompress()
	var bitmap := BitMap.new()
	bitmap.create_from_image_alpha(image, 0.5)
	var detail := maxf(2.0, image.get_width() * 0.015)
	for outline in bitmap.opaque_to_polygons(Rect2i(Vector2i.ZERO, image.get_size()), detail):
		var points := PackedVector2Array()
		for point in outline:
			points.append(top_left + point * sprite.scale.x)
		var polygon := CollisionPolygon2D.new()
		polygon.polygon = points
		add_child(polygon)
