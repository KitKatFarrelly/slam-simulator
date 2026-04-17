extends CharacterBody3D

@onready var ray_vis = $ray_visualizer

@export var forward_speed = 10
@export var accel_rate = 1
@export var current_speed = 0
@export var current_dir = 0
@export var rotate_speed = deg_to_rad(1)
@export var current_rotate = 0
@export var total_gravity_vec = Vector3(0, 0, 0)
@export var tof_cam_offset = Vector3(0,1.7,0)

const TOF_MAX_DIST = 30

func _ready():
	_set_velocity(0)
	_set_rotation(0)
	forward_speed = 10
	accel_rate = 1
	current_speed = 0
	current_dir = 0
	rotate_speed = deg_to_rad(1)
	current_rotate = 0
	total_gravity_vec = Vector3(0, 0, 0)

func _physics_process(delta):
	#set velocity first
	current_speed = move_toward(current_speed, forward_speed * current_dir, accel_rate)

	velocity = (Vector3.FORWARD * current_speed)
	
	velocity = velocity.rotated(Vector3.UP, rotation.y)
	
	# Add the gravity.
	if is_on_floor():
		total_gravity_vec = Vector3(0, 0, 0)
	else:
		total_gravity_vec += get_gravity() * delta
		velocity += total_gravity_vec
	
	#set rotate second
	rotate_y(rotate_speed * current_rotate)
	
	_get_tof_data(48.0,48.0,8,8)
	
	move_and_slide()

func _set_velocity(direction):
	current_dir = direction

func _set_rotation(direction):
	current_rotate = direction

func _get_tof_data(deg_x:float, deg_y:float, num_rows: int, num_cols: int) -> Array[Array]:
	var tof_data: Array[Array]
	var deg_per_row: float = (deg_y / float(num_rows))
	var deg_per_col: float = (deg_x / float(num_cols))
	var row_offset = 0.0
	var col_offset = 0.0
	var space_state = get_world_3d().direct_space_state
	if(num_rows % 2 == 0):
		row_offset = deg_per_row / 2.0
	if(num_cols % 2 == 0):
		col_offset = deg_per_col / 2.0
	var ray_init = (Vector3.FORWARD * TOF_MAX_DIST).rotated(Vector3.UP, rotation.y)
	for row in range(num_rows):
		tof_data.append([])
		for col in range(num_cols):
			var current_row_deg = (float(row - (num_rows / 2)) * deg_per_row) + row_offset
			var current_col_deg = (float(col - (num_cols / 2)) * deg_per_col) + col_offset
			var ray_rotated = ray_init.rotated(Vector3(1, 0, 0), deg_to_rad(current_row_deg))
			ray_rotated = ray_rotated.rotated(Vector3(0, 1, 0), deg_to_rad(current_col_deg))
			var query = PhysicsRayQueryParameters3D.create(global_position + tof_cam_offset, global_position + tof_cam_offset + ray_rotated)
			query.exclude = [self]
			var result = space_state.intersect_ray(query)
			if(result.has("position")):
				tof_data[row].append(result["position"].distance_to(global_position + tof_cam_offset))
			else:
				tof_data[row].append(Vector3(0,0,0))
	return tof_data
