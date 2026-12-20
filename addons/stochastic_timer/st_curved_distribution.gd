@tool
class_name STCurvedDistribution
extends STRangeDistribution
## Picks times between [member STRangeDistribution.min_wait_time] and
## [member STRangeDistribution.max_wait_time], where the height of a [STWeightedCurve]
## decides how likely each time is.

## The curve that shapes the odds.
@export var weighted_curve: STWeightedCurve

## Returns a time between [member STRangeDistribution.min_wait_time] and
## [member STRangeDistribution.max_wait_time], weighted by [member weighted_curve]
## and rounded if [member STRangeDistribution.rounded] is [code]true[/code].
func get_time(rng: RandomNumberGenerator = null) -> float:
	if not rng:
		push_error("rng is null when it shouldn't be. Returning a fallback time of ",
				_FALLBACK_TIME, " seconds.")
		return _FALLBACK_TIME
	var pick := weighted_curve.pick(rng)
	var time := lerpf(min_wait_time, max_wait_time, pick)
	if rounded:
		time = round_time(time, min_wait_time, max_wait_time)
	return time
