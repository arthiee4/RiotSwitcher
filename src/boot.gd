extends Control

# First-run setup screen: asks for the Riot Client installation folder and saves it through the ConfigManager.

const COLOR_BRAND_RED := Color(0.757, 0.0, 0.116, 1.0)
const COLOR_LCU_BG := Color(0.0039, 0.0392, 0.0745, 1.0)

@onready var _bg: ColorRect = $bg
@onready var _hextech_bg: TextureRect = $hextech_bg
@onready var _glow: TextureRect = $glow
@onready var _content: Control = $content
@onready var _switcher_label: Label = $content/title/switcher
@onready var _browse_button: Button = $content/create_button # Named so Main styles it as a primary button.
@onready var _error: Label = $content/error
@onready var _file_dialog: FileDialog = $FileDialog

var _config_manager: Node
var _entrance_tween: Tween
var _glow_tween: Tween


# Injected by Main before this screen is shown.
func set_config_manager(config_manager: Node) -> void:
	_config_manager = config_manager


func _ready() -> void:
	_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	_file_dialog.title = "Select your Riot Client folder"
	_error.visible = false
	_browse_button.pressed.connect(_on_browse_button_pressed)
	_file_dialog.dir_selected.connect(_on_dir_selected)
	if visible:
		_play_animations()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and is_node_ready():
		if is_visible_in_tree():
			_play_animations()
		else:
			_stop_animations()


# Called by Main whenever the theme changes. Uses self_modulate, which Main's recoloring never touches.
func apply_accent_color(accent: Color) -> void:
	var ui_style := String(ConfigManager.get_value("UIStyle", "clean")).to_lower()
	var is_league := ui_style == "league_client"
	var brand := COLOR_BRAND_RED if ui_style == "clean" or is_league else accent
	_switcher_label.self_modulate = brand
	_glow.self_modulate = accent if is_league else brand
	_bg.color = COLOR_LCU_BG if is_league else Color.BLACK
	_hextech_bg.visible = ui_style != "clean"


func _stop_animations() -> void:
	for tween: Tween in [_entrance_tween, _glow_tween]:
		if tween and tween.is_valid():
			tween.kill()
	_content.modulate.a = 1.0
	_glow.modulate.a = 1.0


# Fades the content in and keeps a slow pulse on the glow behind the logo.
func _play_animations() -> void:
	_stop_animations()
	_content.modulate.a = 0.0
	_entrance_tween = create_tween()
	_entrance_tween.tween_property(_content, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	const PULSE_DURATION := 2.6
	_glow_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_glow_tween.tween_property(_glow, "modulate:a", 0.65, PULSE_DURATION)
	_glow_tween.tween_property(_glow, "modulate:a", 1.0, PULSE_DURATION)


func _on_browse_button_pressed() -> void:
	_file_dialog.popup_centered()


func _on_dir_selected(dir_path: String) -> void:
	var exe_path := dir_path.path_join("RiotClientServices.exe")
	if not FileAccess.file_exists(exe_path):
		_error.visible = true
		SfxManager.error()
		return

	_error.visible = false
	if not _config_manager:
		printerr("Boot: ConfigManager not set; cannot save the client location.")
		return
	if not _config_manager.set_value_and_save("RiotClientLocation", dir_path):
		printerr("Boot: Failed to save the Riot Client location.")
