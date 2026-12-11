class_name TitleMenu;
extends Control

@onready var dial: AnimatedSprite2D = $Dial;
@onready var title: Label = $Title;
@onready var flash: ColorRect = $Flash;

const TIME := 2.5;
const SHAKE := 8.0;
const IMPACT := 12.0;

var shake := 0.0;
var intro_done := false;

func _ready() -> void:
	title.scale = Vector2.ZERO;
	play_intro();

func _process(_delta: float) -> void:
	position = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake;
	if intro_done:
		title.rotation = sin(Time.get_ticks_msec() / 1000.0 * 3.0) * 0.03;

func play_intro() -> void:
	dial.frame = 0;
	var tween := create_tween().set_parallel(true);
	tween.tween_property(dial, "frame", 10, TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN);
	tween.tween_property(self, "shake", SHAKE, TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN);
	await tween.finished;
	explode();

func explode() -> void:
	flash.color.a = 1.0;
	create_tween().tween_property(flash, "color:a", 0.0, 0.7);
	
	shake = IMPACT;
	create_tween().tween_property(self, "shake", 0.0, 0.6).set_ease(Tween.EASE_OUT);
	
	dial.hide();
	title.pivot_offset = title.size / 2.0;
	
	var pop := create_tween();
	pop.tween_property(title, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT);
	
	await pop.finished;
	intro_done = true;
