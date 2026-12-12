extends Control

@onready var labels: Array[Label] = [
	$Label2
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
	hide();
	closed.emit();
	
func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	get_viewport().set_input_as_handled();
	if event.is_action_pressed("ui_accept"):
		activate();
	elif event.is_action_pressed("ui_cancel"):
		close()
		return
	refresh();
	


func refresh() -> void:
	var texts: Array[String] = [
		"back"
	]
	for i in labels.size():
		var prefix := "> " if i == selected else "  "
		labels[i].text = prefix + texts[i];
	
func activate() -> void:
	match  selected:
		0: close();
