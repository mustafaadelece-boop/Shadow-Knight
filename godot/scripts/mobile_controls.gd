extends CanvasLayer
## Large, thumb-friendly touch controls for landscape tablets and phones.
## Buttons drive the same InputMap actions as keyboard controls.

const BUTTONS := [
	{"label":"◀", "action":"move_left", "anchor":"left", "x":34, "y":-154, "w":78, "h":78},
	{"label":"▶", "action":"move_right", "anchor":"left", "x":122, "y":-154, "w":78, "h":78},
	{"label":"JUMP", "action":"jump", "anchor":"right", "x":-286, "y":-164, "w":82, "h":82},
	{"label":"ATTACK", "action":"attack", "anchor":"right", "x":-190, "y":-112, "w":88, "h":88},
	{"label":"DASH", "action":"dash", "anchor":"right", "x":-96, "y":-164, "w":82, "h":82}
]

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	for data in BUTTONS:
		_add_action_button(root, data)

func _add_action_button(root: Control, data: Dictionary) -> void:
	var button := Button.new()
	button.text = str(data.label)
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(data.w, data.h)
	button.size = Vector2(data.w, data.h)
	button.add_theme_font_size_override("font_size", 17 if data.label.length() > 2 else 30)
	button.add_theme_color_override("font_color", Color("#eafffa"))
	button.add_theme_color_override("font_hover_color", Color("#ffffff"))
	button.add_theme_color_override("font_pressed_color", Color("#9effe8"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.035, 0.09, 0.14, 0.78)
	normal.border_color = Color(0.38, 0.82, 0.77, 0.9)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(18)
	button.add_theme_stylebox_override("normal", normal)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.12, 0.34, 0.34, 0.95)
	button.add_theme_stylebox_override("pressed", pressed)
	if data.anchor == "left":
		button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		button.position = Vector2(data.x, data.y)
	else:
		button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		button.position = Vector2(data.x, data.y)
	root.add_child(button)
	var action := str(data.action)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	button.tree_exiting.connect(func(): Input.action_release(action))
