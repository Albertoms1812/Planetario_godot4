extends StaticBody3D

@export var radio_orbital: float = randf_range(0.01, 0.15)
@export var velocidad_orbital: float = randf_range(0.01, 0.15)
@export var velocidad_rotacion: float = randf_range(0.5, 3)
@export var posicion_sol: Vector3 = Vector3.ZERO
@export var escala_minima: float = 0.8
@export var escala_maxima: float = 4
@export var posibilidad_luna: float = 0.5

var angulo_orbital_actual: float = 0.0

const LUNA_SCENE = preload("res://luna.tscn")
const GRAN_EXPLOSION = preload("res://explosion_planeta.tscn")
const TEXTURAS_PLANETA := [
	"res://Texturas/2k_earth_daymap.jpg",
	"res://Texturas/2k_neptune.jpg",
	"res://Texturas/2k_uranus.jpg",
	"res://Texturas/2k_venus_surface.jpg",
	"res://Texturas/2k_jupiter.jpg",
	"res://Texturas/2k_mars.jpg",
	"res://Texturas/2k_mercury.jpg",
	"res://Texturas/2k_saturn.jpg",
]

func _ready():
	add_to_group("planeta")
	
	_tamaño_aleatorio()
	_duplicar_material()
	_texturas_aleatorias()
	
	var desfase = global_position - posicion_sol
	angulo_orbital_actual = atan2(desfase.z, desfase.x)
	radio_orbital = desfase.length()
	
	if randf() < posibilidad_luna:
		_generar_lunas()
	
	var area_nodo = $Area3D
	if area_nodo:
		area_nodo.area_entered.connect(_on_planet_area_entered) 
		

func _on_planet_area_entered(otra_area: Area3D):
	var otro_planeta = otra_area.get_parent() 
	
	if otro_planeta.is_in_group("planeta") and otro_planeta != self:
		_crear_gran_explosion()
		otro_planeta.queue_free()
		queue_free()

func _crear_gran_explosion():
	var exp_instancia = GRAN_EXPLOSION.instantiate()
	
	get_tree().root.add_child(exp_instancia)
	exp_instancia.global_position = global_position
	
	exp_instancia.scale = Vector3.ONE * 15.0 
	
	if exp_instancia.has_node("OmniLight3D"):
		var luz = exp_instancia.get_node("OmniLight3D")
		luz.light_energy = 20.0
		luz.omni_range = 50.0
	
	var camara = get_viewport().get_camera_3d()
	if camara and exp_instancia.has_method("vibrar_camara"):
		exp_instancia.intensidad_sacudida = 2.0 
		exp_instancia.duracion_sacudida = 1.0
		
	print("¡COLISIÓN PLANETARIA DETECTADA!")
	
func _tamaño_aleatorio():
	var valor_escala = randf_range(escala_minima, escala_maxima)
	$planeta.scale = Vector3.ONE * valor_escala
	$CollisionShape3D.scale = Vector3.ONE * valor_escala
	$Area3D.scale = Vector3.ONE * valor_escala
	
func _duplicar_material():
	var nodo_malla = $planeta 
	var existente = nodo_malla.get_active_material(0)
	var nuevo_material: StandardMaterial3D
	
	if existente is StandardMaterial3D:
		nuevo_material = existente.duplicate()
	else:
		nuevo_material = StandardMaterial3D.new()
	
	nodo_malla.set_surface_override_material(0, nuevo_material)
	
func _texturas_aleatorias():
	if TEXTURAS_PLANETA.is_empty():
		return
	
	var ruta = TEXTURAS_PLANETA[randi() % TEXTURAS_PLANETA.size()]
	var textura: Texture2D = load(ruta)
	
	var nodo_malla = $planeta
	var material = nodo_malla.get_active_material(0)
	
	if not material is StandardMaterial3D:
		material = StandardMaterial3D.new()
		nodo_malla.set_surface_override_material(0, material)
	
	material.albedo_texture = textura
	material.albedo_color = Color(1, 1, 1)

func _process(delta):
	$planeta.rotate_y(-velocidad_rotacion * delta)

	angulo_orbital_actual += velocidad_orbital * delta
	var nuevo_x = posicion_sol.x + radio_orbital * cos(angulo_orbital_actual)
	var nuevo_z = posicion_sol.z + radio_orbital * sin(angulo_orbital_actual)
	global_position = Vector3(nuevo_x, global_position.y, nuevo_z)

func set_orbital_speed(velocidad: float):
	velocidad_orbital = velocidad

func _generar_lunas():
	var numero_lunas = randi_range(1, 3)
	var escala_base_planeta = $planeta.scale.x 
	
	for i in numero_lunas:
		var nueva_luna = LUNA_SCENE.instantiate()
		add_child(nueva_luna) 
		
		nueva_luna.scale = Vector3.ONE * randf_range(0.1, 0.2)
		
		var distancia = (escala_base_planeta * 1.5) + randf_range(1.0, 2.0)
		var angulo_inicio = randf() * TAU
		
		nueva_luna.position = Vector3(cos(angulo_inicio) * distancia, 0, sin(angulo_inicio) * distancia)
