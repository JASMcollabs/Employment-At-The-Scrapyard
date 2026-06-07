extends Node3D

var incams = false
@onready var Main = $".."
@export var campowerdrain := 1

const seconds = 1.0 # Set to 1.0 for drain-per-second, or 60.0 for drain-per-minute
var counter = 0.0

# 1. Reference your Player Camera so we can switch back to it
@export var player_camera: Camera3D

# 2. An array to hold all your security cameras
# You can populate this automatically in _ready() if they are children
@export var security_cams: Array[Node3D] = []
var current_cam_index := 0

@onready var minimap_display = $"../Camlayer/Control/TextureRect" # Adjust this path to match your scene tree

func _ready() -> void:
	# Make sure the minimap starts hidden when the game boots up
	minimap_display.visible = false

func _on_playercam_incams() -> void:
	incams = !incams
	
	if incams:
		# Show the layout layout
		minimap_display.visible = true
		
		# CRASH PROTECTION FOR INITIALIZATION
		if security_cams.size() == 0:
			print("CRITICAL: Cannot open cameras because your security_cams array is completely empty!")
			return
			
		var camera_wrapper = security_cams[0]
		if camera_wrapper == null:
			print("ERROR: Slot 0 is empty.")
			return
		
		# Dig inside the instantiated scene to find its Camera3D node
		var target_cam = camera_wrapper.get_node_or_null("Camera3D")
		if target_cam == null:
			print("ERROR: Found scene at slot ", "0", " but it has no child named 'Camera3D'!")
			return
		
		current_cam_index = 0
		target_cam.make_current()
		print("Switched to camera scene at index: ", "0")
	else:
		# Hide the layout completely and look back out through the player's eyes
		minimap_display.visible = false
		if player_camera:
			player_camera.make_current()

func _process(delta: float) -> void:
	# Cleaned up time-tracking
	if incams:
		counter += delta
		if counter >= seconds:
			Main.power -= campowerdrain
			counter = 0.0



# 3. Call this function from your UI Buttons!
# Pass the camera number (0 for Cam 1, 1 for Cam 2, etc.)
func switch_to_camera(index: int) -> void:
	if not incams: return 
	
	if index < 0 or index >= security_cams.size():
		print("ERROR: Index out of bounds.")
		return

	var camera_wrapper = security_cams[index]
	if camera_wrapper == null:
		print("ERROR: Slot ", index, " is empty.")
		return
		
	# Dig inside the instantiated scene to find its Camera3D node
	var target_cam = camera_wrapper.get_node_or_null("Camera3D")
	if target_cam == null:
		print("ERROR: Found scene at slot ", index, " but it has no child named 'Camera3D'!")
		return
		
	current_cam_index = index
	target_cam.make_current()
	print("Switched to camera scene at index: ", index)

func _on_cam_1_btn_pressed() -> void:
	switch_to_camera(0)

func _on_cam_2_btn_pressed() -> void:
	switch_to_camera(1)

func _on_cam_2b_btn_pressed() -> void:
	switch_to_camera(2)

func _on_cam_2c_btn_pressed() -> void:
	switch_to_camera(7)

func _on_cam_3_btn_pressed() -> void:
	switch_to_camera(3)

func _on_cam_3b_btn_pressed() -> void:
	switch_to_camera(4)

func _on_cam_4_btn_pressed() -> void:
	switch_to_camera(5)

func _on_cam_4b_btn_pressed() -> void:
	switch_to_camera(6)

func _on_cam_5_btn_pressed() -> void:
	switch_to_camera(9)

func _on_cam_6_btn_pressed() -> void:
	switch_to_camera(8)

func _on_cam_7_btn_pressed() -> void:
	switch_to_camera(11)

func _on_cam_8_btn_pressed() -> void:
	switch_to_camera(10)

func _on_cam_9_btn_pressed() -> void:
	switch_to_camera(12)

func _on_cam_10_btn_pressed() -> void:
	switch_to_camera(13)
