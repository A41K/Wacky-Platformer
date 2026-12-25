extends Control

@onready var lvl1: Button = $lvl1
@onready var lvl2: Button = $lvl2
@onready var lvl3: Button = $lvl3

func _ready() -> void:
	print("[LevelSelect] completed: ", SaveState.completed_levels)
	_mark_if_completed(lvl1, "level_1")
	_mark_if_completed(lvl2, "level_2")
	_mark_if_completed(lvl3, "level_3")

func _on_lvl_1_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_1.tscn")

func _on_lvl_2_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_2.tscn")

func _on_lvl_3_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_3.tscn")

func _on_lvl_4_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/level_4.tscn")

func _mark_if_completed(button: Button, level_id: String) -> void:
	if not SaveState.is_level_completed(level_id):
		return

	button.modulate = Color(0.75, 1.0, 0.75)
	
	var badge: PanelContainer = PanelContainer.new()
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.25, 0.7, 0.35)
	style.border_color = Color.WHITE
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(6)
	badge.add_theme_stylebox_override("panel", style)
	badge.custom_minimum_size.x = button.size.x - 20
	badge.position = button.position + Vector2(10, button.size.y + 8)
	
	var label: Label = Label.new()
	label.text = "Done"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", button.get_theme_font("font"))
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color(0.1, 0.3, 0.15))
	label.add_theme_constant_override("outline_size", 4)
	
	badge.add_child(label)
	add_child(badge)
	
func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/titlescreen.tscn")
