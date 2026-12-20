@tool
class_name STWeightedCurve
extends Curve
## A unit curve restricted to the 0.0 and 1.0 range, used as a
## probability distribution for [method STSTStochasticTimer.start_curved].
##
## The left edge of the curve maps to the minimum time and the right edge to the maximum.
## Peaks produce common times and dips produce rare ones.
##
## The result is a fraction of the distance between
## [member STStochasticTimer.min_wait_time] and [member STStochasticTimer.max_wait_time].
##
## [note]This class only requires you to give the curve a shape and assign it to the timer[/note]

const _FALLBACK_TIME: float = 1.0

var _weights: PackedFloat32Array

func _init() -> void:
	changed.connect(_weights.clear)


func _validate_property(property: Dictionary) -> void:
	const HIDE: Array[String] = ["min_domain", "max_domain", "min_value", "max_value"]
	if property.name in HIDE:
		property.usage = PROPERTY_USAGE_NONE


## Returns a random position between [code]0.0[/code] and [code]1.0[/code],
## where the height of the curve at a position decides its likelyhood.
func pick(rng: RandomNumberGenerator) -> float:
	if not rng:
		push_error("rng is null when it shouldn't be. Returning a fallback time of ",
				_FALLBACK_TIME, " seconds.")
		return _FALLBACK_TIME
	if not _weights.size() == bake_resolution:
		_update_weights()

	var index := rng.rand_weighted(_weights)
	if index == -1:
		push_error("_weights is either empty, or there are negative values in it.")
		return _FALLBACK_TIME
	return (index + rng.randf()) / bake_resolution


func _update_weights() -> void:
	_weights.resize(bake_resolution)
	for step in bake_resolution:
		var x: float = (step + 0.5) / bake_resolution
		_weights[step] = clampf(sample_baked(x), 0.0, 1.0)
