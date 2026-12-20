@abstract
class_name STTimeDistribution
extends Resource
## Base Class for resources that decide how long [STStochasticTimer] waits.

## Returns the next duration in seconds, using [param rng] for the randomness.
@abstract func get_time(rng: RandomNumberGenerator = null) -> float
