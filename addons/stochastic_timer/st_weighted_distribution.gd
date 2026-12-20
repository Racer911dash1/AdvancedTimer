class_name STWeightedDistribution
extends STTimeDistribution
## Picks one time from a list of choices, where each choice has its own weight.

const _FALLBACK_TIME: float = 1.0

## Time time and weight pairs to pick from. A time with a weight of [code]2.0[/code]
## is twice as likely as one with [code]1.0[/code].
@export var weighted_times: STWeightedTimeTable

## Returns one of the times in [member weighted_times], influenced by weight.
func get_time(rng: RandomNumberGenerator = null) -> float:
	if not rng:
		push_error("rng is null when it shouldn't be. Returning a fallback time of ",
				_FALLBACK_TIME, " seconds.")
		return _FALLBACK_TIME
	var index := rng.rand_weighted(weighted_times.get_weights())
	if index == -1:
		push_error("weighted_times is either empty, or there are negative values in it. \
				Returning a fallback time of ", _FALLBACK_TIME, " seconds.")
		return _FALLBACK_TIME
	var times := weighted_times.get_times()
	var time := times[index]
	return time
