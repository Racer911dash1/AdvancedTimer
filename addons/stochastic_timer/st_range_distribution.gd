@abstract
class_name STRangeDistribution
extends STTimeDistribution
## Base class for distributions that pick a time between a minimum and a maximum.

enum Rounding {
	## Round down to the nearest [member step_size].
	FLOOR,
	## Round to the nearest [member step_size].
	ROUND,
	## Round up to the nearest [member step_size].
	CEIL,
}

const _DEFAULT_MIN_WAIT_TIME: float = 1.0
const _DEFAULT_MAX_WAIT_TIME: float = 1.0
const _DEFAULT_ROUNDED: bool = false
const _DEFAULT_ROUNDING_TYPE: Rounding = Rounding.ROUND
const _DEFAULT_STEP_SIZE: float = 1.0
const _DEFAULT_CLAMPED: bool = false
const _FALLBACK_TIME: float = 1.0
const _MIN_TIME: float = 0.001

## The shortest possible time, in seconds.
##
## [note]Never greater than [member max_wait_time]. Raises the maximum if going
## above it.[/note]
@export_range(0.001, 4096.0, 0.001, "or_greater", "suffix:s", "exp")
var min_wait_time: float = _DEFAULT_MIN_WAIT_TIME:
	set = set_min_wait_time

## The longest possible time, in seconds.
##
## [note]Never less than [member min_wait_time]. Lowers the minimum if going
## below it.[/note]
@export_range(0.001, 4096.0, 0.001, "or_greater", "suffix:s", "exp")
var max_wait_time: float = _DEFAULT_MAX_WAIT_TIME:
	set = set_max_wait_time

## If [code]true[/code], picked times are snapped to a multiple of [member step_size].
## [codeblock]
## # With min_wait_time = 1.0, max_wait_time = 10.0 and step_size = 1.0
## rounded = false # 1.154, 7.676, 5.934, ...
## rounded = true # 1.0, 7.0, 6.0, ...
## [/codeblock]
@export
var rounded: bool = _DEFAULT_ROUNDED:
	set = set_rounded

## How picked times are rounded.
##
## [note]Only used if [member rounded] is [code]true[/code].[/note]
## [codeblock]
## # With min_wait_time = 1.0, max_wait_time = 2.0 and step_size = 1.0
## rounding_type = Rounding.FLOOR # 1.0
## rounding_type = Rounding.ROUND # Either 1.0 or 2.0
## rounding_type = Rounding.CEIL # 2.0
## [/codeblock]
var rounding_type: Rounding = _DEFAULT_ROUNDING_TYPE:
	set = set_rounding_type

## If [code]true[/code], rounded times are kept between [member min_wait_time]
## and [member max_wait_time].
##
## [note]Only used if [member rounded] is [code]true[/code].[/note]
## [codeblock]
## # With min_wait_time = 1.2, max_wait_time = 1.8 and step_size = 1.0
## clamped = false # Either 1.0 or 2.0
## clamped = true # Either 1.2 or 1.8
## [/codeblock]
var clamped: bool = _DEFAULT_CLAMPED:
	set = set_clamped

## The interval that times are rounded to.
##
## [note]Only used if [member rounded] is [code]true[/code].[/note]
##
## [note]Setting the value to [code]0.0[/code] disables rounding.[/note]
##
## [tip]Useful for rounding to specific decimal places.[/tip]
## [codeblock]
## # With min_wait_time = 1.0, max_wait_time = 2.0
## step_size = 1.0 # Either 1.0 or 2.0
## step_size = 0.5 # Either 1.0, 1.5 or 2.0
## [/codeblock]
var step_size: float = _DEFAULT_STEP_SIZE:
	set = set_step_size


func _validate_property(property: Dictionary) -> void:
	if property.name == "rounding_type":
		property.type = TYPE_INT
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = "Floor,Round,Ceil"
		property.usage = PROPERTY_USAGE_STORAGE
		if rounded:
			property.usage |= PROPERTY_USAGE_EDITOR

	if property.name == "clamped":
		property.type = TYPE_BOOL
		property.usage = PROPERTY_USAGE_STORAGE
		if rounded:
			property.usage |= PROPERTY_USAGE_EDITOR

	if property.name == "step_size":
		property.type = TYPE_FLOAT
		property.usage = PROPERTY_USAGE_STORAGE
		if rounded:
			property.usage |= PROPERTY_USAGE_EDITOR


## Return [param time] rounded according to [member rounding_type] and [member step_size].
##
## [member step_size] is never larger than the difference between [param min_time]
## and [param max_time].
func round_time(time: float, min_time: float, max_time: float) -> float:
	var step := _get_effective_step(step_size, min_time, max_time)
	if step <= 0.0:
		return maxf(time, _MIN_TIME)

	var result: float
	match rounding_type:
		Rounding.FLOOR:
			result = _snappedf_floor(time, step)
		Rounding.ROUND:
			result = snappedf(time, step)
		Rounding.CEIL:
			result = _snappedf_ceil(time, step)

	if clamped:
		result = clampf(result, min_time, max_time)
		if is_equal_approx(result, min_time):
			return min_time
		if is_equal_approx(result, max_time):
			return max_time
		return result
	return maxf(result, _MIN_TIME)


func _get_effective_step(step: float, min_time: float, max_time: float) -> float:
	if step <= 0.0:
		return 0.0
	return minf(step_size, max_time - min_time)


func _snappedf_floor(value: float, step: float) -> float:
	return floorf(value / step) * step


func _snappedf_ceil(value: float, step: float) -> float:
	return ceilf(value / step) * step


#region Setters and Getters
func set_min_wait_time(new_min_wait_time: float) -> void:
	if new_min_wait_time == min_wait_time:
		return
	min_wait_time = maxf(new_min_wait_time, _MIN_TIME)
	max_wait_time = maxf(min_wait_time, max_wait_time)


func set_max_wait_time(new_max_wait_time: float) -> void:
	if new_max_wait_time == max_wait_time:
		return
	max_wait_time = maxf(new_max_wait_time, _MIN_TIME)
	min_wait_time = minf(max_wait_time, min_wait_time)


func set_rounded(new_rounded: bool) -> void:
	if new_rounded == rounded:
		return
	rounded = new_rounded
	notify_property_list_changed()


func set_rounding_type(new_rounding_type: Rounding) -> void:
	rounding_type = new_rounding_type
	if not rounded and not rounding_type == _DEFAULT_ROUNDING_TYPE:
		push_warning(
				"'rounding_type' is changed, but 'rounded' is false, \
				meaning rounding has no effect."
			)


func set_clamped(new_clamped: bool) -> void:
	clamped = new_clamped
	if not rounded and clamped:
		push_warning(
				"'clamped' is set to true, but 'rounded' is false, \
				meaning clamping has no effect."
			)


func set_step_size(new_step_size: float) -> void:
	step_size = new_step_size
	if not rounded and not step_size == _DEFAULT_STEP_SIZE:
		push_warning(
				"'step_size' is changed, but 'rounded' is false, \
				meaning step_size has no effect."
			)
#endregion Setters and Getters
