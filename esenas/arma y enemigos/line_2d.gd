extends Line2D

@export var max_length: float = 5.0 # Exact pixel length of the trail
@export var min_distance: float = 5.0
@export var shrink_speed: float = 1000.0 # Pixels per real-time second it shrinks when stopped

func _ready() -> void:
	top_level = true
	clear_points()

func _process(delta: float) -> void:
	var parent_pos: Vector2 = get_parent().global_position
	var unscaled_delta: float = delta / Engine.time_scale if Engine.time_scale > 0.0 else 0.0

	# Add a point when the player moves min_distance
	if get_point_count() == 0 or points[-1].distance_to(parent_pos) >= min_distance:
		add_point(parent_pos)

	# Keep the trail tip glued smoothly to the player every frame
	if get_point_count() > 1:
		set_point_position(get_point_count() - 1, parent_pos)

	# Trim from the tail if total length exceeds max_length
	_trim_to_length(max_length)

	# Shrink smoothly when the player stops moving
	if get_point_count() > 1 and points[-1].distance_to(points[-2]) < 0.5:
		var current_len := _get_total_length()
		_trim_to_length(max(0.0, current_len - shrink_speed * unscaled_delta))

func _get_total_length() -> float:
	var total := 0.0
	for i in range(get_point_count() - 1):
		total += points[i].distance_to(points[i + 1])
	return total

func _trim_to_length(target_length: float) -> void:
	var total := _get_total_length()
	while total > target_length and get_point_count() > 1:
		var seg_len := points[0].distance_to(points[1])
		if total - seg_len >= target_length:
			remove_point(0)
			total -= seg_len
		else:
			# Slide the tail point partway along the segment for smooth shrinking
			var excess := total - target_length
			var dir := (points[1] - points[0]).normalized()
			set_point_position(0, points[0] + dir * excess)
			break
