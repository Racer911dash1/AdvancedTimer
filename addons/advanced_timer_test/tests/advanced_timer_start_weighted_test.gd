class_name AdvancedTimerStartWeightedTest
extends GdUnitTestSuite

var timer: AdvancedTimer
var time_table: WeightedTimeTable

func before_test() -> void:
	timer = auto_free(AdvancedTimer.new())
	add_child(timer)
	time_table = auto_free(WeightedTimeTable.new())
	timer.weighted_times = time_table


func test_single_entry() -> void:
	time_table.time_weights[0.1] = 2.0

	var length = timer.start_weighted()
	assert_float(length).is_equal_approx(0.1, 0.000001)


func test_multiple_entries() -> void:
	time_table.time_weights[1.0] = 2.0
	time_table.time_weights[2.0] = 1.0
	time_table.time_weights[4.0] = 5.0

	for idx in 10:
		var length = timer.start_weighted()
		assert_float(length).is_in([1.0, 2.0, 4.0])


func test_weight_0_single_entry() -> void:
	time_table.time_weights[0.1] = 0.0

	var length = timer.start_weighted()
	assert_float(length).is_equal_approx(0.1, 0.000001)


func test_weight_0_multiple_entry() -> void:
	time_table.time_weights[1.0] = 0.0
	time_table.time_weights[2.0] = 0.0

	var length = timer.start_weighted()
	assert_float(length).is_in([1.0, 2.0])


func test_null() -> void:
	var length = timer.start_weighted()
	assert_float(length).is_equal(1.0)


func test_empty() -> void:
	var length = timer.start_weighted()
	assert_float(length).is_equal(1.0)


func test_args() -> void:
	var times := PackedFloat32Array([1.0, 2.0, 4.0])
	var weights := PackedFloat32Array([1.5, 2.5, 4.5])
	for idx in 10:
		var length = timer.start_weighted(times, weights)
		assert_float(length).is_in([1.0, 2.0, 4.0])


func test_args_times_larger() -> void:
	var times := PackedFloat32Array([1.0, 2.0, 4.0])
	var weights := PackedFloat32Array([1.5, 2.5])
	for idx in 10:
		var length = timer.start_weighted(times, weights)
		assert_float(length).is_in([1.0, 2.0])


func test_args_weights_larger() -> void:
	var times := PackedFloat32Array([1.0, 2.0])
	var weights := PackedFloat32Array([1.5, 2.5, 4.5])
	var length = timer.start_weighted(times, weights)
	assert_float(length).is_in([1.0, 2.0])


func test_non_positive_keys() -> void:
	time_table.add_time(-0.1, 1.0)
	time_table.add_time(0.0, 1.0)
	assert_bool(time_table.has_time(-0.1)).is_false()
	assert_bool(time_table.has_time(0.001)).is_true()
	assert_bool(time_table.has_time(0.0)).is_false()


func test_negative_values() -> void:
	time_table.add_time(1.0, -0.1)
	time_table.add_time(2.0, 0.0)
	assert_bool(time_table.time_weights[1.0] == -0.1).is_false()
	assert_bool(time_table.time_weights[1.0] == 0.0).is_true()
	assert_bool(time_table.time_weights[2.0] == 0.0).is_true()
