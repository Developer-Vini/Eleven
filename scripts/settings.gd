extends Node

const PATH := "user://settings.cfg"

var master_volume := 0.8;
var mouse_sensitivity := 0.005;
var fullscreen := false;

func _ready() -> void:
	load_settings();
	apply();

func apply() -> void:
	var bus := AudioServer.get_bus_index("Master");
	AudioServer.set_bus_volume_db(bus, linear_to_db(master_volume));
	AudioServer.set_bus_mute(bus, master_volume <= 0.001);
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN);
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED);

func save_settings() -> void:
	var cfg := ConfigFile.new();
	cfg.set_value("audio", "master_volume", master_volume);
	cfg.set_value("input", "mouse_sensitivity", mouse_sensitivity);
	cfg.set_value("video", "fullscreen", fullscreen);
	cfg.save(PATH)

func load_settings() -> void:
	var cfg := ConfigFile.new();
	if cfg.load(PATH) != OK:
		return;
	master_volume = cfg.get_value("audio", "master_volume", master_volume);
	mouse_sensitivity = cfg.get_value("input", "mouse_sensitivity", mouse_sensitivity);
	fullscreen = cfg.get_value("video", "fullscreen", fullscreen);
