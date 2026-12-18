class_name AdvancedTimerStartCurvedTest
extends GdUnitTestSuite

var timer: AdvancedTimer

func before_test() -> void:
	timer = auto_free(AdvancedTimer.new())
	add_child(timer)


func test_straight_horizontal_line() -> void:
	var curve := WeightedCurve.new()
	curve.add_point(Vector2(0.0, 1.0))
	curve.add_point(Vector2.ONE)
	var length = timer.start_curved(curve)
	assert_float(length).is_equal(1.0)


func test_null_curve() -> void:
	var length = timer.start_curved(null, 2.0, 4.0)
	assert_float(length).is_equal(1.0)


func test_zero_curve() -> void:
	var curve := WeightedCurve.new()
	curve.add_point(Vector2(0.0, 0.0))
	curve.add_point(Vector2(1.0, 0.0))
	var length := timer.start_curved(curve)
	assert_float(length).is_equal(1.0)
