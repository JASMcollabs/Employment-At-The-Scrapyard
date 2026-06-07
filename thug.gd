extends MeshInstance3D

@export var AI : int
var killtimer = 25 - AI
@onready var KTLOG = $killtimer
var dealtwith = false
var deactive := false
@onready var timer = $"Movement timer"
@onready var flashlight = $"../Playercam/SpotLight3D"
# Reference the Playercam directly to use its raycasting projection functions
@onready var playercam: Camera3D = $"../Playercam" 
@onready var main = $".."
@export var path : Array[Marker3D]
var atdoor = false
@onready var parent = $"."

var index = 0 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not main.customnight == true:
		if main.nightnumber == 1:
			AI = 5
		elif main.nightnumber == 2:
			AI = 8
		elif main.nightnumber == 3:
			AI = 12
		else:
			AI = 20
			
	if AI == 0:
		deactive = true
	else:
		timer.start()
		KTLOG.wait_time = killtimer
		parent.global_position = path[0].global_position

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if deactive != true and atdoor == true and dealtwith == false:
		if is_flashlight_shining_on_me():
			dealtwith = true
			KTLOG.stop() # Stop him from killing the player
			print("Threat blinded by flashlight! Sending back to start...")
			
			# Trigger the retreat sequence!
			send_back_to_start()
		else:
			# Only start the kill timer if the flashlight isn't actively hitting them
			if KTLOG.is_stopped():
				KTLOG.start()

func send_back_to_start() -> void:
	# 1. Reset positional data back to the beginning
	index = 0
	atdoor = false
	parent.global_position = path[0].global_position
	
	# 2. Reset states so he can start moving again
	dealtwith = false 
	
	# 3. Make sure his timers are running smoothly
	KTLOG.stop()
	timer.start()
	
	print("Thug successfully reset to path index 0!")

func is_flashlight_shining_on_me() -> bool:
	if not flashlight.visible:
		return false
		
	var ray_origin = flashlight.global_position
	var forward_direction = -flashlight.global_transform.basis.z
	var max_range = 100.0
	var ray_end = ray_origin + (forward_direction * max_range)

	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	
	query.collide_with_areas = true
	query.collide_with_bodies = true 
	
	var result = space_state.intersect_ray(query)
	
	if not result.is_empty():
		var hit_collider = result.collider
		
		if hit_collider == self or hit_collider.get_parent() == self or self.is_ancestor_of(hit_collider):
			return true
		else:
			print("Flashlight hit something else: ", hit_collider.name)
			
	return false

func _on_main_powerout() -> void:
	deactive = true

func _on_main_overheat() -> void:
	deactive = true

func _on_main_nightwon() -> void:
	deactive = true

func _on_killtimer_timeout() -> void:
	main.state = "dead"

func _on_movement_timer_timeout() -> void:
	# If he's already at the door or blinded, don't calculate map moves
	if atdoor or deactive:
		timer.start()
		return

	var check = randi_range(0, 25)
	if check <= AI:
		var next_index = index + 1
		
		if next_index >= path.size():
			atdoor = true
			if KTLOG.is_stopped():
				KTLOG.start()
			print("Threat has reached the door!")
		else:
			index = next_index
			parent.global_position = path[index].global_position 
			print('thug has moved to ' + str(parent.global_position))
			
	timer.start()
