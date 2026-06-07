extends Node3D

@export var Maxtemp := 120.0
@export var Mintemp := 60.0
@export var Activepowerusage := 10.0      
@export var Activetempchange := 7.50      
@export var Passivetempchange := 2.50     

@onready var main = $".."
@onready var camera_system = $"../CameraSystem"

# UI Node References - DRAG THESE IN VIA THE INSPECTOR PANEL
@export var target_temp_label: Label
@export var ac_layer_display: Control     

@export var office_btn: Button
@export var building_1_btn:Button
@export var building_2_btn: Button
@export var building_4_btn: Button

@export var ac_up_btn: TextureButton
@export var ac_down_btn: TextureButton
@export var power_ac_btn: Button
@export var heater_btn: Button

var current_selected_building: int = 0
var ac_menu_open := false

var buildings: Array[Dictionary] = [
	{"name": "Office", "temp": 75.0, "ac_mode": 0, "target": 75.0, "penalty": 0.0, "penalty_timer": 0.0},
	{"name": "Building 1", "temp": 60.0, "ac_mode": 0, "target": 60.0, "penalty": 0.0, "penalty_timer": 0.0},
	{"name": "Building 2", "temp": 60.0, "ac_mode": 0, "target": 60.0, "penalty": 0.0, "penalty_timer": 0.0},
	{"name": "Building 4", "temp": 60.0, "ac_mode": 0, "target": 60.0, "penalty": 0.0, "penalty_timer": 0.0}
]

func _ready() -> void:
	if "officeheat" in main:
		buildings[0].temp = main.officeheat
		
	if ac_layer_display:
		ac_layer_display.visible = false
		
	# FORCE CODE-BASED CONNECTIONS (This bypasses the broken visual Editor signals completely!)
	if office_btn: office_btn.pressed.connect(func(): select_building(0))
	if building_1_btn: building_1_btn.pressed.connect(func(): select_building(1))
	if building_2_btn: building_2_btn.pressed.connect(func(): select_building(2))
	if building_4_btn: building_4_btn.pressed.connect(func(): select_building(3))
	
	if ac_up_btn: ac_up_btn.pressed.connect(func(): adjust_current_target(5.0))
	if ac_down_btn: ac_down_btn.pressed.connect(func(): adjust_current_target(-5.0))
	
	if power_ac_btn: power_ac_btn.pressed.connect(_on_cooler_clicked)
	if heater_btn: heater_btn.pressed.connect(_on_heater_clicked)

	update_ui_display()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("openAC"):
		if camera_system and camera_system.incams:
			return
		toggle_ac_menu(false)

func _process(delta: float) -> void:
	process_active_ac(delta)
	process_natural_ventilation(delta)
	process_penalties(delta)
	
	if "officeheat" in main:
		main.officeheat = buildings[0].temp

func process_active_ac(delta: float) -> void:
	for b in buildings:
		if b.ac_mode == 0: 
			if b.penalty > 0:
				b.penalty = max(0.0, b.penalty - (0.5 * delta))
			continue
			
		main.power -= Activepowerusage * delta
		b.temp = move_toward(b.temp, b.target, Activetempchange * delta)

func process_natural_ventilation(delta: float) -> void:
	equalize_heat(0, 1, delta) 
	equalize_heat(0, 2, delta) 
	equalize_heat(1, 3, delta) 
	equalize_heat(2, 3, delta) 

func equalize_heat(id_a: int, id_b: int, delta: float) -> void:
	var b_a = buildings[id_a]
	var b_b = buildings[id_b]
	
	var allow_a = true
	var allow_b = true
	
	if b_a.ac_mode != 0:
		if b_a.ac_mode == 1 and b_b.temp >= b_a.temp: allow_a = false
		if b_a.ac_mode == 2 and b_b.temp <= b_a.temp: allow_a = false
		
	if b_b.ac_mode != 0:
		if b_b.ac_mode == 1 and b_a.temp >= b_b.temp: allow_b = false
		if b_b.ac_mode == 2 and b_a.temp <= b_b.temp: allow_b = false

	var temp_diff = b_b.temp - b_a.temp
	var rate = Passivetempchange * delta
	
	var dynamic_rate_a = rate + (b_b.penalty * 0.1 * delta)
	var dynamic_rate_b = rate + (b_a.penalty * 0.1 * delta)
	
	if allow_a: b_a.temp += temp_diff * dynamic_rate_a
	if allow_b: b_b.temp -= temp_diff * dynamic_rate_b
		
	b_a.temp = clamp(b_a.temp, Mintemp, Maxtemp)
	b_b.temp = clamp(b_b.temp, Mintemp, Maxtemp)

func process_penalties(delta: float) -> void:
	for b in buildings:
		if b.temp >= Maxtemp or b.temp <= Mintemp:
			b.penalty_timer += delta
			if b.penalty_timer >= 5.0:
				var excess_time = b.penalty_timer - 5.0
				b.penalty = floor(excess_time / 3.0)
		else:
			b.penalty_timer = 0.0

func toggle_ac_menu(force_close: bool) -> void:
	if force_close:
		ac_menu_open = false
		if ac_layer_display: ac_layer_display.visible = false
		return
	ac_menu_open = !ac_menu_open
	if ac_layer_display: ac_layer_display.visible = ac_menu_open

func update_ui_display() -> void:
	var b = buildings[current_selected_building]
	if target_temp_label:
		target_temp_label.text = b.name + " Target: " + str(round(b.target)) + " °F"
		
	if heater_btn and power_ac_btn:
		heater_btn.modulate = Color.WHITE
		power_ac_btn.modulate = Color.WHITE
		if b.ac_mode == 1: power_ac_btn.modulate = Color(0.3, 0.6, 1.0)
		elif b.ac_mode == 2: heater_btn.modulate = Color(1.0, 0.3, 0.3)

func select_building(id: int) -> void:
	current_selected_building = id
	update_ui_display()
	print("Swapped selection context completely to array index: ", id, " (", buildings[id].name, ")")

func adjust_current_target(amount: float) -> void:
	var b = buildings[current_selected_building]
	b.target = clamp(b.target + amount, Mintemp, Maxtemp)
	update_ui_display()

func _on_cooler_clicked() -> void:
	var b = buildings[current_selected_building]
	if b.ac_mode == 1: b.ac_mode = 0
	else:
		b.ac_mode = 1
		b.target = Mintemp
	update_ui_display()

func _on_heater_clicked() -> void:
	var b = buildings[current_selected_building]
	if b.ac_mode == 2: b.ac_mode = 0
	else:
		b.ac_mode = 2
		b.target = Maxtemp
	update_ui_display()
