class_name TeamMember
extends Area2D
## One part of the team: the reindeer or the sleigh.

signal crashed

## Width of the image in game, so custom art gets the right size at any resolution.
@export var display_width := 70.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var rein_point: Marker2D = $ReinPoint


func _ready() -> void:
	sprite.scale = Vector2.ONE * (display_width / sprite.texture.get_width())
	area_entered.connect(_on_area_entered)


## Tilts the figure according to how fast it rises or falls.
func tilt(vertical_speed: float) -> void:
	rotation = clampf(vertical_speed / 900.0, -0.35, 0.6)


func _on_area_entered(area: Area2D) -> void:
	if area is Obstacle:
		crashed.emit()
