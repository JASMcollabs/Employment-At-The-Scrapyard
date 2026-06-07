extends Node3D
@export var powerpersecond := 15
@export var kps:= 5 #the amount of E presses you can do to get powerpersecond
var powerperhit := powerpersecond / kps
@onready var Main = $"../.."
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the eleeapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _input(event):
	if event.is_action_pressed("generatorwind"):
		if Main.lookedside == 0:
			Main.power += powerperhit
			
