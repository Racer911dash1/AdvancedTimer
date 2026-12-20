@tool
@icon("res://addons/stochastic_timer/st_stochastic_timer.svg")
class_name STStochasticTimer
extends Node
## A timer whose duration is picked by a [STTimeDistribution] each time it starts.
##
## Works like [Timer], but instead of a fixed wait time, the assigned [member time_distribution]
## decides how long each run lasts.

## Emitted when the timer is started, with [param time] being time in seconds until
## [signal timeout] is emitted.
signal timer_started(time: float)
## Emitted when the timer reaches the end.
signal timeout()

const _DEFAULT_STATIC_RANDOMIZATION: bool = false
const _DEFAULT_SEED: Variant = null
const _DEFAULT_PROCESS_CALLBACK := Timer.TimerProcessCallback.TIMER_PROCESS_IDLE
const _DEFAULT_ONE_SHOT: bool = false
const _DEFAULT_AUTOSTART: bool = false
const _DEFAULT_IGNORE_TIME_SCALE: bool = false
const _FALLBACK_TIME: float = 1.0

## Picks the duration each time the timer starts.
##
## [note]If [code]null[/code], [method start] falls back to a [code]1.0[/code]
## second timer.
@export var time_distribution: STTimeDistribution

## If [code]true[/code], the random number generator is [b]static[/b] and shared
## between all [STStochasticTimer] instances.
##
## [note]Setting it reseeds the shared generator with this timer's [member seed],
## which affects every timer that uses it.[/note]
@export var static_generator: bool = _DEFAULT_STATIC_RANDOMIZATION:
	set = set_static_generator

## The seed for the random number generator, for reliable timeouts.
##
## If [code]null[/code], the seed is randomized.
@export var seed: Variant = _DEFAULT_SEED:
	set = set_seed

## Specifies when the timer is updated during the main loop.
@export var process_callback := _DEFAULT_PROCESS_CALLBACK:
	set = set_process_callback,
	get = get_process_callback

## If [code]true[/code], the timer will stop after reaching the end. Otherwise, as by
## default, the timer will automatically restart.
@export var one_shot: bool = _DEFAULT_ONE_SHOT

## If [code]true[/code], the timer will start immediately after it enters the scene tree.
##
## [note]The start is deferred, so [signal timer_started] is emitted after every node's
## [method Node._ready] has run, and listeners can connect in [method Node._ready].[/note]
##
## [note]After the timer enters the tree, this property is automatically set to false.[/note]
@export var autostart: bool = _DEFAULT_AUTOSTART

## If [code]true[/code], the timer will ignore [member Engine.time_scale] and update
## with the real, elapsed time.
@export var ignore_time_scale: bool = _DEFAULT_IGNORE_TIME_SCALE:
	set = set_ignore_time_scale,
	get = get_ignore_time_scale

## If [code]true[/code], the timer is paused. A paused timer does not process until
## this property is set back to [code]false[/code], even when [method start] is called.
## See also [method stop].
var paused: bool:
	set = set_paused,
	get = get_paused

## The timer's remaining time in seconds. This is always [code]0[/code] if the timer is stopped.
##
## [note]This property is read-only and cannot be modified. It is based on [member Timer.wait_time].[/note]
var time_left: float:
	set = set_time_left,
	get = get_time_left

var _timer := Timer.new()
var _active_distribution: STTimeDistribution
var _rng := RandomNumberGenerator.new()
static var _static_rng := RandomNumberGenerator.new()

func _init() -> void:
	if Engine.is_editor_hint():
		return
	add_child(_timer, false, Node.INTERNAL_MODE_FRONT)
	_timer.one_shot = true
	_timer.timeout.connect(_on_timer_timeout)


func _enter_tree() -> void:
	if Engine.is_editor_hint():
		return
	if autostart:
		start.call_deferred()
		autostart = false


func _validate_property(property: Dictionary) -> void:
	if property.name == "seed":
		property.type = TYPE_INT
		property.usage = PROPERTY_USAGE_CHECKABLE | PROPERTY_USAGE_DEFAULT


## Starts the timer, or resets the timer if it was started already. Fails if the
## timer is not inside the scene tree. If [param distribution] is not [code]null[/code],
## this value is used for the wait_time.
##
## [note]This method does not resume a paused timer. See [member paused].[/note]
func start(distribution: STTimeDistribution = null) -> float:
	_active_distribution = distribution if distribution else time_distribution
	var time := _FALLBACK_TIME
	if _active_distribution:
		var rng := _static_rng if static_generator else _rng
		time = _active_distribution.get_time(rng)
	else:
		push_error("STTimeDistribution has not been assigned")
	_timer.start(time)
	timer_started.emit(time)
	return time


## Returns [code]true[/code] if the timer is stopped or has not started.
func is_stopped() -> bool:
	return _timer.is_stopped()


## Stops the timer. See also [member paused]. Unlike [method start], this can safely be called
## if the timer is not inside the scene tree.
##
## [note]Calling [method stop] does not emit the [signal timeout] signal,
## as the timer is not considered to have timed out. If this is desired, use
## [code]$STStochasticTimer.timeout.emit()[/code] after calling [method stop] to
## manually emit the signal.[/note]
func stop() -> void:
	_timer.stop()


func _on_timer_timeout() -> void:
	timeout.emit()
	if not one_shot and _timer.is_stopped():
		start(_active_distribution)


func _set_rng_seed(_seed: Variant) -> void:
	var rng := _static_rng if static_generator else _rng
	if _seed == null:
		rng.randomize()
	else:
		rng.seed = _seed


func set_static_generator(new_static_generator: bool) -> void:
	static_generator = new_static_generator
	_set_rng_seed(seed)


func set_seed(new_seed: Variant) -> void:
	seed = new_seed
	_set_rng_seed(seed)


func set_process_callback(new_process_callback: Timer.TimerProcessCallback) -> void:
	_timer.process_callback = new_process_callback


func get_process_callback() -> Timer.TimerProcessCallback:
	return _timer.process_callback


func set_ignore_time_scale(new_ignore_time_scale: bool) -> void:
	_timer.ignore_time_scale = new_ignore_time_scale


func get_ignore_time_scale() -> bool:
	return _timer.ignore_time_scale


func set_paused(new_paused) -> void:
	_timer.paused = new_paused


func get_paused() -> bool:
	return _timer.paused


func set_time_left(new_time_left: float) -> void:
	# Read-only
	return


func get_time_left() -> float:
	return _timer.time_left
