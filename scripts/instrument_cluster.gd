extends Control

var speed_value := 0.0
var rpm_value := 850.0
var redline_value := 7600.0
var gear_text := "1"
var speed_unit := "km/h"

const DIAL_BG := Color(0.018, 0.027, 0.038, 0.88)
const DIAL_EDGE := Color(0.48, 0.57, 0.65, 0.82)
const ACCENT := Color(0.34, 0.79, 0.91)
const NEEDLE := Color(0.96, 0.42, 0.27)
const TEXT_MAIN := Color(0.91, 0.95, 0.98)
const TEXT_MUTED := Color(0.52, 0.63, 0.71)

func _ready() -> void:
	custom_minimum_size = Vector2(236, 112)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func set_values(speed: float, current_rpm: float, redline_rpm: float, current_gear: String, unit: String, shown: bool) -> void:
	speed_value = maxf(speed, 0.0)
	rpm_value = maxf(current_rpm, 0.0)
	redline_value = maxf(redline_rpm, 1000.0)
	gear_text = current_gear
	speed_unit = unit
	visible = shown
	queue_redraw()

func _draw() -> void:
	var font := ThemeDB.fallback_font
	if font == null:
		return
	draw_rect(Rect2(Vector2(2, 3), Vector2(232, 106)), DIAL_BG, true, 12.0)
	_draw_gauge(Vector2(60, 55), 43.0, false, font)
	_draw_gauge(Vector2(176, 55), 43.0, true, font)
	draw_string(font, Vector2(118, 17), gear_text, HORIZONTAL_ALIGNMENT_CENTER, 28.0, 13, ACCENT)
	draw_string(font, Vector2(118, 103), "ROADLIFE", HORIZONTAL_ALIGNMENT_CENTER, 62.0, 8, TEXT_MUTED)

func _draw_gauge(center: Vector2, radius: float, is_rpm: bool, font: Font) -> void:
	var start_angle := deg_to_rad(135.0)
	var end_angle := deg_to_rad(405.0)
	draw_arc(center, radius, start_angle, end_angle, 48, DIAL_EDGE, 3.0, true)
	draw_arc(center, radius - 5.0, start_angle, end_angle, 48, Color(0.13, 0.20, 0.26, 0.9), 1.0, true)
	var fraction := clampf(rpm_value / redline_value, 0.0, 1.0) if is_rpm else clampf(speed_value / 320.0, 0.0, 1.0)
	for tick in range(11):
		var t := float(tick) / 10.0
		var angle := start_angle + (end_angle - start_angle) * t
		var outer := center + Vector2(cos(angle), sin(angle)) * (radius - 2.0)
		var inner := center + Vector2(cos(angle), sin(angle)) * (radius - (10.0 if tick % 2 == 0 else 6.0))
		var tick_color := NEEDLE if is_rpm and t >= 0.82 else ACCENT
		draw_line(inner, outer, tick_color, 1.4 if tick % 2 == 0 else 1.0, true)
	var needle_angle := start_angle + (end_angle - start_angle) * fraction
	var needle_end := center + Vector2(cos(needle_angle), sin(needle_angle)) * (radius - 15.0)
	draw_line(center, needle_end, NEEDLE, 2.2, true)
	draw_circle(center, 4.0, TEXT_MAIN)
	draw_circle(center, 1.8, NEEDLE)
	var value_text := str(int(rpm_value)) if is_rpm else str(int(speed_value))
	draw_string(font, center + Vector2(0, 21), value_text, HORIZONTAL_ALIGNMENT_CENTER, 54.0, 10, TEXT_MAIN)
	var caption := "RPM" if is_rpm else speed_unit
	draw_string(font, center + Vector2(0, 32), caption, HORIZONTAL_ALIGNMENT_CENTER, 54.0, 7, TEXT_MUTED)
