@tool
class_name STUniformDistribution
extends STRangeDistribution
## Picks times with equal probablity between [member STRangeDistribution.min_wait_time] and
## [member STRangeDistribution.max_wait_time].
##
## [codeblock]
## var distribution := STUniformDistribution.new()
## distribution.min_wait_time = 2.0
## distribution.max_wait_time = 6.0
## stochastic_timer.time_distribution = distribution
## [/codeblock]

## Returns a random time between [member STRangeDistribution.min_wait_time] and
## [member STRangeDistribution.max_wait_time], rounded if
## [member STRangeDistribution.rounded] is [code]true[/code].
func get_time(rng: RandomNumberGenerator = null) -> float:
	if not rng:
		push_error("rng is null when it shouldn't be. Returning a fallback time of ",
				_FALLBACK_TIME, " seconds.")
		return _FALLBACK_TIME
	var time := rng.randf_range(min_wait_time, max_wait_time)
	if rounded:
		time = round_time(time, min_wait_time, max_wait_time)
	return time
