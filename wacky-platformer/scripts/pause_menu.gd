extends CanvasLayer

const TITLE_SCREEN: String = "uid://bwg3bqf2qex0r"
const NO_PAUSE_SCENES: Array[String] = ["Mainscene", "LevelSelect"]
const FONT_PATH: String = "res://assets/BitcountGridDouble-VariableFont_CRSV,ELSH,ELXP,slnt,wght.ttf"

var resume_button: Button
var main_menu_button: Button
var quit_button: Button


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	if get_node_or_null("%Resume") == null:
		_build_ui()
	else:
		resume_button = get_node("%Resume")
		main_menu_button = get_node("%MainMenu")
		quit_button = get_node("%Quit")
	resume_button.pressed.connect(_resume)
	main_menu_button.pressed.connect(_to_main_menu)
	quit_button.pressed.connect(_quit_game)
	quit_button.visible = not OS.has_feature("web")
	hide()


func _build_ui() -> void:
	var font: Font = load(FONT_PATH)

	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	center.add_child(box)

	var title: Label = Label.new()
	title.text = "Paused"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	title.add_theme_constant_override("outline_size", 10)
	if font != null:
		title.add_theme_font_override("font", font)
	box.add_child(title)

	resume_button = _make_button("Resume", font)
	main_menu_button = _make_button("Main menu", font)
	quit_button = _make_button("Quit game", font)
	box.add_child(resume_button)
	box.add_child(main_menu_button)
	box.add_child(quit_button)


func _make_button(text: String, font: Font) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(300, 52)
	b.add_theme_font_size_override("font_size", 32)
	if font != null:
		b.add_theme_font_override("font", font)
	b.add_theme_stylebox_override("normal", _box(0.0))
	b.add_theme_stylebox_override("hover", _box(0.239))
	b.add_theme_stylebox_override("pressed", _box(0.176))
	return b


func _box(c: float) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(c, c, c, 1)
	sb.set_corner_radius_all(10)
	return sb


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("esc"):
		return
	if visible:
		get_viewport().set_input_as_handled()
		_resume()
	elif _can_pause():
		get_viewport().set_input_as_handled()
		_pause()


func _can_pause() -> bool:
	var scene: Node = get_tree().current_scene
	return scene != null and not (String(scene.name) in NO_PAUSE_SCENES)


func _pause() -> void:
	get_tree().paused = true
	show()
	resume_button.grab_focus()


func _resume() -> void:
	get_tree().paused = false
	hide()


func _to_main_menu() -> void:
	_resume()
	get_tree().change_scene_to_file(TITLE_SCREEN)


func _quit_game() -> void:
	get_tree().quit()
