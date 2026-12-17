@tool
class_name WeightedCurve
extends Curve
## A weighted unit curve, intended to be used with [method AdvancedTimer.start_curved].[br]

var _weights: PackedFloat32Array

func _init() -> void:
	changed.connect(_weights.clear)


func _validate_property(property: Dictionary) -> void:
	const HIDE: Array[String] = ["min_domain", "max_domain", "min_value", "max_value"]
	if property.name in HIDE:
		property.usage = PROPERTY_USAGE_NONE


func _pick(rng: RandomNumberGenerator) -> float:
	if not _weights.size() == bake_resolution:
		_update_weights()

	var index := rng.rand_weighted(_weights)
	if index == -1:
		push_error("_weights is either empty, or there are negative values in it.")
		return 1.0 # Fallback
	return (index + rng.randf()) / bake_resolution


func _update_weights() -> void:
	_weights.resize(bake_resolution)
	for step in bake_resolution:
		var x: float = (step + 0.5) / bake_resolution
		_weights[step] = clampf(sample_baked(x), 0.0, 1.0)
