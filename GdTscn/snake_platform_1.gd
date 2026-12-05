extends AnimatableBody2D


@export var travel_distance: float = 60.0
@export var travel_speed: float = 160.0

var _start_y: float
var _direction: float = 1.0

func _ready() -> void:
	_start_y = position.y
	sync_to_physics = true

func _physics_process(delta: float) -> void:
	var top_limit := _start_y - travel_distance
	var bottom_limit := _start_y + travel_distance
	var next_y := position.y + _direction * travel_speed * delta

	if next_y >= bottom_limit:
		next_y = bottom_limit
		_direction = -1.0
	elif next_y <= top_limit:
		next_y = top_limit
		_direction = 1.0

	position.y = next_y
