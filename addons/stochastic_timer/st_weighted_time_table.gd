@tool
class_name STWeightedTimeTable
extends Resource
## A Resource pairing timer durations with selection weights, used by
## [STWeightedDistribution].

const _MIN_TIME: float = 0.001
const _MIN_WEIGHT: float = 0.0

## The time/weight pairs, where a key is the duration in seconds and the corresponding value
## its weight. A time with a weight of [code]2.0[/code] is twice as likely as one
## with a weight of [code]1.0[/code].
##
## Keys below [code]0.001[/code] are raised to [code]0.001[/code].
##
## Values below [code]0.0[/code] are raised to [code]0.0[/code].
@export var time_weights: Dictionary[float, float]:
	set = set_time_weights


## Add or replace an entry to [member time_weights] with limit checking.
##
## If [param time] is below [code]0.001[/code] number, it is raised to [code]0.001[/code] first.
##
## If [param weight] is negative, it is raised to [code]0.0[/code] first.
func add_time(time: float, weight: float) -> void:
	var new_time := maxf(time, _MIN_TIME)
	var new_weight := maxf(weight, _MIN_WEIGHT)
	time_weights[new_time] = new_weight


## Remove [param time] from [member time_weights].
##
## Returns [code]true[/code] if successfully removed, [code]false[/code] otherwise.
func remove_time(time: float) -> bool:
	return time_weights.erase(time)


## Returns [code]true[/code] if [param time] is found in [member time_weights].
func has_time(time: float) -> bool:
	return time_weights.has(time)


## Returns all keys of [member time_weights].
func get_times() -> PackedFloat64Array:
	return PackedFloat64Array(time_weights.keys())


## Returns all values of [member time_weights].
func get_weights() -> PackedFloat64Array:
	return PackedFloat64Array(time_weights.values())


func set_time_weights(new_time_weights: Dictionary[float, float]) -> void:
	if new_time_weights == time_weights:
		return

	var clamped: Dictionary[float, float] = {}
	for key: float in new_time_weights:
		var new_key := maxf(key, _MIN_TIME)
		var new_value := maxf(new_time_weights[key], _MIN_WEIGHT)
		clamped[new_key] = new_value
	time_weights = clamped
