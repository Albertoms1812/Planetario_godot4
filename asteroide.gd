# asteroid.gd
extends RigidBody3D

@export var sun_position: Vector3 = Vector3.ZERO
@export var gravity_strength: float = 10.0

func _ready():
	add_to_group("asteroide")
	
	var collision = $CollisionShape3D
	if collision and collision.shape == null:
		collision.shape = SphereShape3D.new()
		collision.shape.radius = 0.5
	
	# Darle una velocidad inicial aleatoria
	linear_velocity = Vector3(randf_range(-5, 5), 0, randf_range(-3, 3))

func _physics_process(delta):
	# Simular gravedad hacia el sol
	var direction = (sun_position - global_position).normalized()
	var distance = global_position.distance_to(sun_position)
	
	# Evitar división por cero y que se pegue al sol
	if distance > 2.0:
		var force = direction * gravity_strength / (distance * 0.1)
		apply_central_force(force)

func change_texture():
	var mesh_instance = $MeshInstance3D
	if mesh_instance:
		var mat = mesh_instance.get_active_material(0)
		if mat is StandardMaterial3D:
			mat.albedo_color = Color(randf(), randf(), randf())
		else:
			var new_mat = StandardMaterial3D.new()
			new_mat.albedo_color = Color(randf(), randf(), randf())
			mesh_instance.set_surface_override_material(0, new_mat)
