# Ad Maiorem Dei Gloriam!
class_name Menu
extends CanvasLayer

@onready var settings_menu: SettingsMenu = $SettingsMenu

func _ready() -> void:
	$HBoxContainer/Settings.gui_input.connect(_on_settings_input);
	$HBoxContainer/Exit.gui_input.connect(_on_exit_input);
	
func _process(_delta: float) -> void:
	if settings_menu.visible:
		return;
	if Input.is_action_just_pressed("jump"):
		TransitionManager.transition_to("res://scenes/world.tscn", 1.0)

func _is_click(event: InputEvent) -> bool:
	return event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT;
func _on_settings_input(event: InputEvent) -> void:
	if _is_click(event):
		$HBoxContainer.hide();
		settings_menu.open();
		
func _on_exit_input(event: InputEvent) -> void:
	if _is_click(event):
		get_tree().quit();
