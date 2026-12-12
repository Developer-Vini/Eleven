class_name SettingsMenu
extends Control

@onready var labels: Array[Label] = [
	$Options/VolumeLabel,
	$Options/SensLabel,
	$Options/FullscreenLabel,
	$Options/BackLabel,
]

var selected := 0;
signal closed;

func _ready() -> void:
	refresh();

func open() -> void:
	selected = 0;
	refresh();
	show();

func close() -> void:
	Settings.save_settings();
	hide();
	closed.emit();
	
func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	get_viewport().set_input_as_handled();
	if event.is_action_pressed("ui_down"):
		selected = (selected + 1) % labels.size()
	elif event.is_action_pressed("ui_up"):
		selected = (selected - 1 + labels.size()) % labels.size();
	elif event.is_action_pressed("ui_left"):
		change(-1);
	elif event.is_action_pressed("ui_right"):
		change(1);
	elif event.is_action_pressed("ui_accept"):
		activate();
	elif event.is_action_pressed("ui_cancel"):
		close()
		return
	refresh();
	
	
	
func change(direction: int) -> void:
	match selected:
		0: Settings.master_volume = clampf(snappedf(Settings.master_volume + direction * 0.1, 0.1), 0.0, 1.0);
		1: Settings.mouse_sensitivity = clampf(snappedf(Settings.mouse_sensitivity + direction * 0.001, 0.001), 0.001, 0.01);
		
		2: Settings.fullscreen = not Settings.fullscreen;
	Settings.apply();
	Global.sensi = Settings.mouse_sensitivity

func refresh() -> void:
	var texts: Array[String] = [
		"volume: %d%%" % roundi(Settings.master_volume * 100),
		"sensitivity: %d" % roundi(Settings.mouse_sensitivity * 1000),
		"fullscreen: " + ("on" if Settings.fullscreen else "off"),
		"back",
	]
	for i in labels.size():
		var prefix := "> " if i == selected else "  "
		labels[i].text = prefix + texts[i];
	
func activate() -> void:
	match  selected:
		2: change(1);
		3: close();
