class_name TitleMenu;
extends Control;

@onready var dial: AnimatedSprite2D = $Dial;
@onready var title: Label = $Title;
@onready var flash: ColorRect = $Flash;
@onready var options: VBoxContainer = $Options;
@onready var settings_menu: SettingsMenu = $SettingsMenu;
@onready var credits_menu: Control = $Credits
@onready var labels: Array[Label] = [
	$Options/PlayLabel,
	$Options/SettingsLabel,
	$Options/ExitLabel,
	$Options/CreditsLabel, # please god help me with this 
	
];


const NAMES: Array[String] = ["play", "settings", "exit", "credits"];
const COLOR := Color(1.0, 0.85, 0.1);
const TIME := 2.5;
const SHAKE := 8.0;
const IMPACT := 12.0;

var shake := 0.0;
var intro_done := false;
var selected := 0;
var menu_active := false;

func _ready() -> void:
	title.scale = Vector2.ZERO;
	options.modulate.a = 0.0;
	settings_menu.closed.connect(_on_settings_closed);
	credits_menu.closed.connect(_on_settings_closed);
	refresh();
	play_intro();

func _process(_delta: float) -> void:
	position = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake;
	if intro_done: 
		title.rotation = sin(Time.get_ticks_msec() / 1000.0 * 3.0) * 0.03

func play_intro() -> void:
	dial.frame = 0
	var tween := create_tween().set_parallel(true)
	tween.tween_property(dial, "frame", 10, TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN);
	tween.tween_property(self, "shake", SHAKE, TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN);
	await tween.finished
	await get_tree().create_timer(0.5).timeout
	explode()

func explode() -> void:
	flash.color.a = 1.0;
	create_tween().tween_property(flash, "color:a", 0.0, 0.7);

	shake = IMPACT;
	create_tween().tween_property(self, "shake", 0.0, 0.6).set_ease(Tween.EASE_OUT);

	dial.hide();
	title.pivot_offset = title.size / 2.0;
	var pop := create_tween();
	pop.tween_property(title, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT);

	var final_y := options.position.y;
	options.position.y = final_y + 60.0;
	var slide := create_tween().set_parallel(true);
	slide.tween_property(options, "position:y", final_y, 0.5).set_delay(0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT);
	slide.tween_property(options, "modulate:a", 1.0, 0.4).set_delay(0.4);
	await pop.finished
	intro_done = true;
	menu_active = true;

func _unhandled_input(event: InputEvent) -> void:
	if not menu_active:
		return;
	if event.is_action_pressed("ui_down"):
		selected = (selected + 1) % labels.size();
	elif event.is_action_pressed("ui_up"):
		selected = (selected - 1 + labels.size()) % labels.size();
	elif event.is_action_pressed("ui_accept"):
		activate();
	else:
		return;
	get_viewport().set_input_as_handled();
	refresh();

func activate() -> void:
	match selected:
		0:
			menu_active = false;
			TransitionManager.transition_to("res://scenes/tutorial_world.tscn", 1.0);
		1:
			menu_active = false;
			options.hide();
			settings_menu.open();
		2: get_tree().quit();
		3:
			menu_active = false;
			options.hide()
			credits_menu.show()

func _on_settings_closed() -> void:
	options.show();
	menu_active = true;


func _on_credits_closed() -> void:
	options.show();
	menu_active = true;

func refresh() -> void:
	for i in labels.size():
		var is_selected := i == selected;
		labels[i].text = ("> " + NAMES[i] + " <") if is_selected else ("  " + NAMES[i] + "  ");
		labels[i].add_theme_color_override("font_color", COLOR if is_selected else Color.WHITE);


func _on_tut_song_finished() -> void:
	$TutSong.play()
	pass # Replace with function body.
