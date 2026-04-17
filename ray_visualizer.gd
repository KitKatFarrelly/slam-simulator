extends Node
@onready var mesh_instance: MeshInstance3D = $MeshInstance3D

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _draw_ray(robot_pos, new_ray):
	mesh_instance.mesh.clear_surfaces()
	mesh_instance.mesh.surface_begin(Mesh.PRIMITIVE_LINES)

	mesh_instance.mesh.surface_add_vertex(robot_pos)

	mesh_instance.mesh.surface_add_vertex(robot_pos + new_ray)

	mesh_instance.mesh.surface_end()
