@tool
class_name WeightedCurve
extends Curve

@export var step_resolution: int = 100:
	set = set_step_resolution

var _weights: PackedFloat32Array

func _init() -> void:
	changed.connect(_update_weights)


func _validate_property(property: Dictionary) -> void:
	const HIDE: Array[String] = ["min_domain", "max_domain", "min_value", "max_value"]
	if property.name in HIDE:
		property.usage = PROPERTY_USAGE_NONE


func pick(rng: RandomNumberGenerator) -> float:
	if _weights.is_empty():
		_update_weights()

	var index := rng.rand_weighted(_weights)
	if index == -1:
		push_error("_weights is either empty, or there are negative values in it.")
		return 0.5 # Fallback
	return (index + rng.randf()) / step_resolution


func set_step_resolution(new_step_resolution: int) -> void:
	if step_resolution == new_step_resolution or new_step_resolution < 1:
		return
	step_resolution = new_step_resolution
	_update_weights()


func _update_weights() -> void:
	_weights.resize(step_resolution)
	for step in step_resolution:
		var x: float = (step + 0.5) / step_resolution
		_weights[step] = clampf(sample(x), 0.0, 1.0)
