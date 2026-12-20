class_name STStochasticTimerTest
extends GdUnitTestSuite

var timer: STStochasticTimer
const LOOP_COUNT: int = 10

func before_test() -> void:
	timer = auto_free(STStochasticTimer.new())
	add_child(timer)


func after_test() -> void:
	timer.stop()
	Engine.time_scale = 1.0


func test_one_second() -> void:
	timer.time_distribution = STUniformDistribution.new()
	var length := timer.start()
	assert_float(length).is_equal(1.0)


func test_timer_started_emitted() -> void:
	timer.time_distribution = STUniformDistribution.new()
	var signal_assert := assert_signal(timer)
	var length := timer.start()
	await assert_signal(timer).wait_until(1500).is_emitted(timer.timer_started, [length])
	assert_float(length).is_equal(1.0)


func test_timeout_emitted() -> void:
	timer.time_distribution = STUniformDistribution.new()
	var signal_assert := assert_signal(timer)
	var length := timer.start()
	await assert_signal(timer).is_emitted(timer.timeout)
	assert_float(length).is_equal(1.0)


func test_not_emitted_before_start() -> void:
	await assert_signal(timer).wait_until(200).is_not_emitted(timer.timer_started)


func test_null_distribution_fallback() -> void:
	timer.time_distribution = null
	var length := timer.start()
	assert_float(length).is_equal(1.0)


func test_autostart_emits_timer_started() -> void:
	var autostarting: STStochasticTimer = auto_free(STStochasticTimer.new())
	autostarting.time_distribution = STUniformDistribution.new()
	autostarting.autostart = true

	var signal_assert := assert_signal(autostarting)
	add_child(autostarting)

	await signal_assert.wait_until(500).is_emitted(autostarting.timer_started, [1.0])


func test_one_shot_true() -> void:
	timer.time_distribution = STUniformDistribution.new()
	timer.one_shot = true

	var signal_assert := assert_signal(timer)
	var length := timer.start()
	await signal_assert.is_emitted(timer.timeout)
	await signal_assert.is_not_emitted(timer.timer_started)


func test_one_shot_false() -> void:
	timer.time_distribution = STUniformDistribution.new()
	timer.one_shot = false

	var signal_assert := assert_signal(timer)
	var length := timer.start()
	await signal_assert.is_emitted(timer.timeout)
	await signal_assert.is_emitted(timer.timer_started, [length])


func test_time_scale_0_5() -> void:
	timer.time_distribution = STUniformDistribution.new()
	timer.ignore_time_scale = false

	var signal_assert := assert_signal(timer)
	Engine.time_scale = 0.5
	var start_ms := Time.get_ticks_msec()
	var length := timer.start()
	await signal_assert.wait_until(2500).is_emitted(timer.timeout)
	var end_ms := Time.get_ticks_msec() - start_ms
	assert_int(end_ms).is_between(1800, 2200)



func test_time_scale_2() -> void:
	timer.time_distribution = STUniformDistribution.new()
	timer.ignore_time_scale = false

	var signal_assert := assert_signal(timer)
	Engine.time_scale = 2.0
	var start_ms := Time.get_ticks_msec()
	var length := timer.start()
	await signal_assert.wait_until(750).is_emitted(timer.timeout)
	var end_ms := Time.get_ticks_msec() - start_ms
	assert_int(end_ms).is_between(400, 600)


func test_floored_rounding() -> void:
	timer.time_distribution = STUniformDistribution.new()
	timer.time_distribution.rounded = true
	timer.time_distribution.rounding_type = STRangeDistribution.Rounding.FLOOR
	timer.time_distribution.min_wait_time = 1.0
	timer.time_distribution.max_wait_time = 2.0

	for count in LOOP_COUNT:
		var length := timer.start()
		assert_float(length).is_equal(1.0)


func test_rounded_rounding() -> void:
	timer.time_distribution = STUniformDistribution.new()
	timer.time_distribution.rounded = true
	timer.time_distribution.rounding_type = STRangeDistribution.Rounding.ROUND
	timer.time_distribution.min_wait_time = 1.0
	timer.time_distribution.max_wait_time = 2.0

	for count in LOOP_COUNT:
		var length := timer.start()
		assert_float(length).is_in([1.0, 2.0])


func test_ceiled_rounding() -> void:
	timer.time_distribution = STUniformDistribution.new()
	timer.time_distribution.rounded = true
	timer.time_distribution.rounding_type = STRangeDistribution.Rounding.CEIL
	timer.time_distribution.min_wait_time = 1.0
	timer.time_distribution.max_wait_time = 2.0

	for count in LOOP_COUNT:
		var length := timer.start()
		assert_float(length).is_equal(2.0)


func test_clamped_rounding() -> void:
	timer.time_distribution = STUniformDistribution.new()
	timer.time_distribution.rounded = true
	timer.time_distribution.clamped = true
	timer.time_distribution.min_wait_time = 1.2
	timer.time_distribution.max_wait_time = 1.8

	for count in LOOP_COUNT:
		var length := timer.start()
		assert_float(length).is_in([1.2, 1.8])


func test_step_size() -> void:
	var dist := STUniformDistribution.new()
	dist.rounded = true
	dist.step_size = 0.5
	dist.min_wait_time = 1.0
	dist.max_wait_time = 2.0
	timer.time_distribution = dist

	for count in LOOP_COUNT:
		var length := timer.start()
		assert_float(length).is_in([1.0, 1.5, 2.0])


func test_clamped_step_size() -> void:
	var dist := STUniformDistribution.new()
	dist.rounded = true
	dist.clamped = true
	dist.step_size = 0.5
	dist.min_wait_time = 1.2
	dist.max_wait_time = 1.8
	timer.time_distribution = dist

	for count in LOOP_COUNT:
		var length := timer.start()
		assert_float(length).is_in([1.2, 1.5, 1.8])


func test_seed() -> void:
	var dist := STUniformDistribution.new()
	dist.min_wait_time = 1.0
	dist.max_wait_time = 2.0
	timer.seed = 42
	timer.time_distribution = dist
	var length := timer.start()
	assert_float(length).is_equal_approx(1.118370, 0.00001)


func test_static_seed() -> void:
	var dist := STUniformDistribution.new()
	dist.min_wait_time = 1.0
	dist.max_wait_time = 2.0
	timer.static_generator = true
	timer.seed = 42
	timer.time_distribution = dist
	var length := timer.start()
	assert_float(length).is_equal_approx(1.118370, 0.00001)


func test_static_seed_between_timers() -> void:
	var timer2: STStochasticTimer = auto_free(STStochasticTimer.new())
	add_child(timer2)

	var dist := STUniformDistribution.new()
	dist.min_wait_time = 1.0
	dist.max_wait_time = 2.0
	timer.static_generator = true
	timer.seed = 1337
	timer.time_distribution = dist
	var dist2 := STUniformDistribution.new()
	dist2.min_wait_time = 1.0
	dist2.max_wait_time = 2.0
	timer2.static_generator = true
	timer2.seed = 1337
	timer2.time_distribution = dist2

	var length := timer.start()
	var length2 := timer2.start()
	assert_float(length).is_not_equal(length2)
	assert_float(length).is_equal_approx(1.404459, 0.00001)
	assert_float(length2).is_equal_approx(1.721850, 0.00001)


func test_seed_between_timers() -> void:
	var timer2: STStochasticTimer = auto_free(STStochasticTimer.new())
	add_child(timer2)

	var dist := STUniformDistribution.new()
	dist.min_wait_time = 1.0
	dist.max_wait_time = 2.0
	timer.static_generator = false
	timer.seed = 1337
	timer.time_distribution = dist
	var dist2 := STUniformDistribution.new()
	dist2.min_wait_time = 1.0
	dist2.max_wait_time = 2.0
	timer2.static_generator = false
	timer2.seed = 1337
	timer2.time_distribution = dist2

	var length := timer.start()
	var length2 := timer2.start()
	assert_float(length).is_equal(length2)
	assert_float(length).is_equal_approx(1.404459, 0.00001)
	assert_float(length2).is_equal_approx(1.404459, 0.00001)


func test_start_arg() -> void:
	var dist := STUniformDistribution.new()
	dist.min_wait_time = 1.0
	dist.max_wait_time = 2.0
	var dist2 := STUniformDistribution.new()
	dist2.min_wait_time = 3.0
	dist2.max_wait_time = 4.0

	timer.time_distribution = dist
	var length := timer.start(dist2)
	assert_float(length).is_between(3.0, 4.0)


func test_step_size_larger_than_range() -> void:
	var dist := STUniformDistribution.new()
	dist.min_wait_time = 3.0
	dist.max_wait_time = 6.0
	dist.rounded = true
	dist.step_size = 100.0
	timer.time_distribution = dist
	var length := timer.start()
	for count in LOOP_COUNT:
		assert_float(length).is_in([3.0, 6.0])


func test_step_size_0() -> void:
	var dist := STUniformDistribution.new()
	dist.min_wait_time = 1.0
	dist.max_wait_time = 2.0
	dist.rounded = true
	dist.rounding_type = STUniformDistribution.Rounding.FLOOR
	dist.step_size = 0.0
	timer.time_distribution = dist
	var length := timer.start()
	for count in LOOP_COUNT:
		assert_float(length).is_between(1.0, 2.0)


func test_clamped_step_size_0() -> void:
	var dist := STUniformDistribution.new()
	dist.min_wait_time = 1.0
	dist.max_wait_time = 2.0
	dist.rounded = true
	dist.rounding_type = STUniformDistribution.Rounding.FLOOR
	dist.step_size = 0.0
	dist.clamped = true
	timer.time_distribution = dist
	var length := timer.start()
	for count in LOOP_COUNT:
		assert_float(length).is_between(1.0, 2.0)


func test_stop_after_timeout() -> void:
	timer.time_distribution = STUniformDistribution.new()
	timer.one_shot = true
	timer.timeout.connect(
			func() -> void:
				timer.stop()
	)
	var signal_assert := assert_signal(timer)
	var length := timer.start()
	await assert_signal(timer).is_emitted(timer.timeout)
	assert_bool(timer.is_stopped()).is_true()
