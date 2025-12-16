extends Node3D

@onready var camera = $Camera3D
@onready var contenedor_planetas = $contenedor_planetas
@onready var contenedor_asteroides = $contenedor_asteroides
@onready var ui_panel = $Interfaz_grafica/Control
@onready var sol = $Sol
@onready var ray = $Camera3D/RayCast3D

@export var escena_planeta: PackedScene
@export var escena_asteroide: PackedScene

var selected_object: Node3D = null
var current_mode: String = "crear_planeta"

func _ready():
	# Conectar señales de la UI
	$Interfaz_grafica/Control/VBoxContainer/BotonesCreacion/Crear_planeta.pressed.connect(_on_crear_planeta_button_pressed)
	$Interfaz_grafica/Control/VBoxContainer/BotonesCreacion/Crear_asteroide.pressed.connect(_on_crear_asteroide_button_pressed)
	$Interfaz_grafica/Control/VBoxContainer/Acciones/Eliminar_seleccionado.pressed.connect(_on_delete_selected_button_pressed)
	$Interfaz_grafica/Control/VBoxContainer/Acciones/Cambiar_textura.pressed.connect(_on_change_texture_button_pressed)

func _handle_left_click(mouse_pos: Vector2):
	var from = camera.project_ray_origin(mouse_pos)
	var to = from + camera.project_ray_normal(mouse_pos) * 10000.0
	
	print("Antes del raycast")
	
	ray.global_position = from
	ray.look_at(to)
	ray.target_position = Vector3(0, 0, -1000)
	ray.force_raycast_update()
	if ray.is_colliding():
		var objeto = ray.get_collider()
		print("Colisión con: ", objeto.name)
		if objeto.name == "StaticBody3D Plano":
			_create_object_at(ray.get_collision_point())

func _create_object_at(position: Vector3):
	print("🔍 Intentando crear objeto...")
	print("   Modo actual: ", current_mode)
	print("   Escena planeta: ", escena_planeta)
	print("   Escena asteroide: ", escena_asteroide)
	print("   Posición: ", position)
	
	var scene_to_instance: PackedScene = null
	var parent_container: Node3D = null

	match current_mode:
		"crear_planeta":
			scene_to_instance =  escena_planeta
			parent_container = contenedor_planetas
		"crear_asteroide":
			scene_to_instance = escena_asteroide
			parent_container = contenedor_asteroides

	if scene_to_instance == null:
		print("⚠️ Error: No se ha asignado la escena para ", current_mode)
		print("   Asegúrate de arrastrar Planet.tscn y Asteroid.tscn al Inspector del nodo raíz")
		return

	var obj = scene_to_instance.instantiate()
	obj.global_position = position
	parent_container.add_child(obj)
	
	# Pasar la posición del sol al objeto
	if obj.has_method("set"):
		obj.set("sun_position", sol.global_position)
	
	print("✅ Creado: ", obj.name, " en posición ", position)

func _select_object(collider: Node):
	_deselect_object()

	# El collider puede ser Area3D (planeta) o RigidBody3D (asteroide)
	# Necesitamos encontrar el nodo raíz que tenga el grupo
	var target = collider
	
	# Si es Area3D, el padre es el planeta (MeshInstance3D)
	if collider is Area3D:
		target = collider.get_parent()
	
	# Si es RigidBody3D, ya es el asteroide
	if target.is_in_group("planeta") or target.is_in_group("asteroide"):
		selected_object = target
		_highlight_object(selected_object, true)
		_update_ui_selected()
		return
	
	_deselect_object()

func _deselect_object():
	if selected_object:
		_highlight_object(selected_object, false)
		selected_object = null
		_update_ui_selected()

func _highlight_object(obj: Node3D, highlight: bool):
	if highlight:
		print("🎯 Objeto seleccionado: ", obj.name)
	else:
		print("⭕ Objeto deseleccionado: ", obj.name)

func _update_ui_selected():
	if selected_object:
		ui_panel.get_node("VBoxContainer/Label").text = "Seleccionado: " + selected_object.name
	else:
		ui_panel.get_node("VBoxContainer/Label").text = "Ningún objeto seleccionado"

# Funciones para los botones de la UI
func _on_crear_planeta_button_pressed():
	current_mode = "crear_planeta"
	print("🌍 Modo: Crear Planeta")

func _on_crear_asteroide_button_pressed():
	current_mode = "crear_asteroide"
	print("☄️ Modo: Crear Asteroide")

func _on_delete_selected_button_pressed():
	if selected_object:
		var obj_name = selected_object.name
		selected_object.queue_free()
		_deselect_object()
		print("🗑️ Objeto eliminado: ", obj_name)

func _on_change_texture_button_pressed():
	if selected_object and selected_object.has_method("change_texture"):
		selected_object.change_texture()
		print("🎨 Cambiando textura de ", selected_object.name)

func _on_scale_slider_value_changed(value: float):
	if selected_object:
		selected_object.scale = Vector3.ONE * value
		print("📏 Escala de ", selected_object.name, ": ", value)

func _on_orbital_speed_slider_value_changed(value: float):
	if selected_object and selected_object.has_method("set_orbital_speed"):
		selected_object.set_orbital_speed(value)
		print("🚀 Velocidad orbital de ", selected_object.name, ": ", value)
