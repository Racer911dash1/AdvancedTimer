@tool
class_name WeightedCurve
extends Curve
## A unit curve restricted to the 0.0 and 1.0 range, used as a
## probability distribution for [method AdvancedTimer.start_curved].
##
## The height of the curve at a given domain indicates the likelyhood for it
## to be picked.
## The result is a fraction of the distance between
## [member AdvancedTimer.min_wait_time] and [member AdvancedTimer.max_wait_time].
##
## [note]This class only requires you to give the curve a shape and assign it to the timer[/note]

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
