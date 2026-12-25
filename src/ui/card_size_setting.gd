class_name CardSizeSettingController
extends OptionButton

# Size picker for the profile cards on the home screen. ProfileGridController applies it when the config changes.

const LABELS: Array[String] = ["Small cards", "Medium cards", "Large cards"]


func _ready() -> void:
	clear()
	for i in range(LABELS.size()):
		add_item(LABELS[i], i)
	select(clampi(int(ConfigManager.get_value(ProfileGridController.CONFIG_KEY_CARD_SIZE, 0)), 0, LABELS.size() - 1))
	item_selected.connect(_on_item_selected)


func _on_item_selected(index: int) -> void:
	if not ConfigManager.set_value_and_save(ProfileGridController.CONFIG_KEY_CARD_SIZE, index):
		printerr("CardSizeSetting: Failed to save the card size.")
