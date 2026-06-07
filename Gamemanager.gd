extends Node
signal nightwon
signal powerout
signal overheat
@export var power: float = 100:#starting power
	set(value):
		power = clamp(value, 0, 200)
@export var officeheat := 60: #starting heat
	set(value):
		if not nightnumber == 8:
			officeheat = clamp(value, 0, 150)
		else:
			officeheat = clamp(value, 60, 150)
@export var powergainmult := 1.00 #the multiplier of power gained
@export var powerlossmult := 1.00 #the multiplier of power lost
@export var heatgainmult := 1.00 #the mutliplier to heat gained
@export var heatlossmult := 1.00 #the multiplier to heat lost
@export var nightlengthmins := 6 #the length of the night in minutes
@export var nightnumber : int:
	set(value):
		nightnumber = clamp(value, 1, 7)
@export var heatercostpersecond := 5
@export var powerACcostpersecond := 5
@export var powerlabel: Label 
@export var heatLabel: Label
@export var customnight := false
var state = "alive"
var timeelapsed := 0
var lookedside := 0: #0 is window, 1 is left, 3 is right, 2 is back
	set(value):
		lookedside = clamp(value, 0, 3)
		print("LOOKED CHANGED TO " + str(lookedside))

# Called when the node enters the scene tree for the first time.
func _ready():
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	if power == 200:
		powerlabel.text = "POWER: " + str(power) + " (MAX)"
	else:
		powerlabel.text = "POWER: " + str(power)
	
	heatLabel.text = str(officeheat) + "°"
	if timeelapsed >= nightlengthmins * 60 and power > 0 and officeheat < 120:
		emit_signal("nightwon")
		state = "won"
	if power < 0:
		emit_signal("powerout")
		state = "dead"
	if officeheat > 120 or officeheat < 10:
		emit_signal("overheat")
		state = "dead"
	if secsincepowerloss > 1:
		power -= 3*powerlossmult
	

var secsincepowerloss: int

func _on_Timer_timeout():
	timeelapsed += 1
	secsincepowerloss += 1
	
		
		
		
