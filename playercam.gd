extends Camera3D
@onready var Main = $".."
var cam = get_parent()
@onready var main = $".."
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	flashlight.visible = flashlight_enabled
const ROTATION_90: float = PI / 2.0
const ROTATION_180: float = PI
var flashlight_enabled: bool = false
const MAX_AIM_DIST: float = 100.0
@onready var flashlight = $SpotLight3D
signal incams

# Called every frame. 'delta' is the elapsed time since thffde previous frame.
func _process(delta: float) -> void:
	if flashlight_enabled:
		aim_flashlight_at_cursor()
		main.power -= 0.01
func aim_flashlight_at_cursor() -> void:
	var mouse_pos = get_viewport().get_mouse_position()
	
	# 1. Project a starting point and a directional vector from the camera through the cursor
	var ray_origin = project_ray_origin(mouse_pos)
	var ray_normal = project_ray_normal(mouse_pos)
	var ray_end = ray_origin + (ray_normal * MAX_AIM_DIST)
	
	# 2. Access the 3D physics world to look for a collision
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	
	# Optional: Exclude the player's own body collision if needed
	# query.exclude = [get_parent().get_rid()] 
	
	var result = space_state.intersect_ray(query)
	
	# 3. Determine the target point to look at
	var target_point: Vector3
	if not result.is_empty():
		# Hit a wall, floor, or object
		target_point = result.position
	else:
		# Hit nothing (looking at the skybox), default to maximum range
		target_point = ray_end
		
	# 4. Make the flashlight rotate toward the target point smoothly
	flashlight.look_at(target_point, Vector3.UP)
func _input(event):
	if event.is_action_pressed("180spin"):
		rotate_y(ROTATION_180)
		if Main.lookedside == 0:
			Main.lookedside = 2
		elif Main.lookedside == 2:
			Main.lookedside = 0
		elif Main.lookedside == 1:
			Main.lookedside = 3
		elif Main.lookedside == 3:
			Main.lookedside = 1

	elif event.is_action_pressed("spinleft"):
		rotate_y(ROTATION_90)
		if Main.lookedside == 0:
			Main.lookedside = 1
		elif Main.lookedside == 1:
			Main.lookedside = 2
		elif Main.lookedside == 2:
			Main.lookedside = 3
		elif Main.lookedside == 3:
			Main.lookedside = 0

	elif event.is_action_pressed("spinright"):
		rotate_y(-ROTATION_90)
		if Main.lookedside == 0:
			Main.lookedside = 3
		elif Main.lookedside == 3:
			Main.lookedside = 2
		elif Main.lookedside == 2:
			Main.lookedside = 1
		elif Main.lookedside == 1:
			Main.lookedside = 0
	elif event.is_action_pressed("flashlight"):
		flashlight_enabled = !flashlight_enabled
		print("INPUT FOR FLASH RECIEVED")
		flashlight.visible = flashlight_enabled
	elif event.is_action_pressed("opencams"):
		incams.emit()
		print("you in cams now boi")


func _on_cam_6_btn_pressed() -> void:
	pass # Replace with function body.
