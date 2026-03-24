extends CharacterBody3D

@export var forward_speed = 10
@export var accel_rate = 1
@export var current_speed = 0
@export var current_dir = 0
@export var rotate_speed = deg_to_rad(1)
@export var current_rotate = 0

func _ready():
	_set_velocity(0)
	_set_rotation(0)

func _physics_process(delta):
	#set velocity first
	current_speed = move_toward(current_speed, forward_speed * current_dir, accel_rate)

	velocity = (Vector3.FORWARD * current_speed)
	
	velocity = velocity.rotated(Vector3.UP, rotation.y)
	
	#set rotate second
	rotate_y(rotate_speed * current_dir)
	
	move_and_slide()

func _set_velocity(direction):
	current_dir = direction

func _set_rotation(direction):
	current_dir = direction
