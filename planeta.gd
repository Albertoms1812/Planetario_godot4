# planet.gd
extends MeshInstance3D

@export var orbital_radius: float = randf_range(0.01, 0.15)
@export var orbital_speed: float = randf_range(0.01, 0.15)
@export var rotation_speed: float = randf_range(0.5, 3)
@export var sun_position: Vector3 = Vector3.ZERO
@export var min_scale: float = 0.3
@export var max_scale: float = 5.0

var current_orbital_angle: float = 0.0

const PLANET_TEXTURES := [
	"res://Texturas/2k_earth_daymap.jpg",
	"res://Texturas/2k_neptune.jpg",
	"res://Texturas/2k_uranus.jpg",
	"res://Texturas/4k_venus_atmosphere.jpg",
	"res://Texturas/8k_jupiter.jpg",
	"res://Texturas/8k_mars.jpg",
	"res://Texturas/8k_mercury.jpg",
	"res://Texturas/8k_saturn.jpg",
]

func _ready():
	add_to_group("planeta")
	
	_set_random_size()
	_duplicate_material()
	_set_random_texture()
	
	# Calcular el ángulo inicial basado en la posición actual
	var offset = global_position - sun_position
	current_orbital_angle = atan2(offset.z, offset.x)
	orbital_radius = offset.length()
	
	# Asegurarse de que el CollisionShape3D tenga una forma
	var area = $Area3D
	if area:
		var collision = area.get_node("CollisionShape3D")
		if collision and collision.shape == null:
			collision.shape = SphereShape3D.new()
			collision.shape.radius = 1.0

func _set_random_size():
	# Escala uniforme aleatoria entre min_scale y max_scale
	var s = randf_range(min_scale, max_scale)
	scale = Vector3.ONE * s
	
func _duplicate_material():
	var existing = get_active_material(0)
	var new_mat: StandardMaterial3D
	
	if existing is StandardMaterial3D:
		# Duplicar el material existente
		new_mat = existing.duplicate()
	else:
		# Crear uno nuevo si no existe
		new_mat = StandardMaterial3D.new()
	
	# Asignar el material duplicado a este planeta
	set_surface_override_material(0, new_mat)
	
func _set_random_texture():
	if PLANET_TEXTURES.is_empty():
		return
	
	var path = PLANET_TEXTURES[randi() % PLANET_TEXTURES.size()]
	var tex: Texture2D = load(path)
	if tex == null:
		push_warning("No se pudo cargar la textura: " + path)
		return
	
	var mat: StandardMaterial3D
	var existing = get_active_material(0)
	if existing is StandardMaterial3D:
		mat = existing
	else:
		mat = StandardMaterial3D.new()
		set_surface_override_material(0, mat)
	
	mat.albedo_texture = tex
	# Opcional: ajustar color base a blanco para no teñir la textura
	mat.albedo_color = Color(1, 1, 1)

func _process(delta):
	# Rotación sobre su propio eje
	rotate_y(-rotation_speed * delta)

	# Órbita alrededor del sol
	current_orbital_angle += orbital_speed * delta
	var new_x = sun_position.x + orbital_radius * cos(current_orbital_angle)
	var new_z = sun_position.z + orbital_radius * sin(current_orbital_angle)
	global_position = Vector3(new_x, global_position.y, new_z)

func set_orbital_speed(speed: float):
	orbital_speed = speed


func change_texture():
	var mat = get_active_material(0)
	if mat is StandardMaterial3D:
		# Cambiar a un color aleatorio
		mat.albedo_color = Color(randf(), randf(), randf())
	else:
		# Crear un nuevo material si no existe
		var new_mat = StandardMaterial3D.new()
		new_mat.albedo_color = Color(randf(), randf(), randf())
		set_surface_override_material(0, new_mat)
