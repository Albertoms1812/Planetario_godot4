extends Camera3D
@onready var ray = $RayCast3D

const NUEVO_PLANETA = preload("res://planeta.tscn")
const NUEVO_ASTEROIDE = preload("res://asteroide.tscn")

var creando_planeta_activo: bool = false
var eliminando_planeta_activo: bool = false
var creando_asteroide_activo: bool = false
var eliminando_asteroide_activo: bool = false
var cambiar_textura_planeta_activo: bool = false


func _input(event):
	var mouse_pos = get_viewport().get_mouse_position()
	var from = project_ray_origin(mouse_pos)
	var to = from + project_ray_normal(mouse_pos) * 1000.0
	
	if (creando_planeta_activo or eliminando_planeta_activo or creando_asteroide_activo or cambiar_textura_planeta_activo or eliminando_asteroide_activo) and \
		event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		
		ray.global_position = from
		ray.look_at(to)
		ray.target_position = Vector3(0, 0, -1000)
		ray.force_raycast_update()
		
		if ray.is_colliding():
			var objeto = ray.get_collider()
			print("Colisión con: ", objeto.name)

			if creando_planeta_activo:
				if objeto.name == "StaticBody3D Plano":
					crear_planeta_en(ray.get_collision_point())
					print("Creado planeta en:", ray.get_collision_point())
					
			elif eliminando_planeta_activo:
				if objeto.name == "Area3D planeta":
					objeto.get_parent().queue_free()
					print("Planeta eliminado.")
					
			elif eliminando_asteroide_activo:
				if objeto.is_in_group("asteroide"):
					objeto.queue_free()
					print("Asteroide eliminado.")
			
			elif creando_asteroide_activo:
				if objeto.name == "StaticBody3D Plano":
					crear_asteroide_en(ray.get_collision_point())
					print("Creado asteroide en:", ray.get_collision_point())
			
			elif cambiar_textura_planeta_activo:
				if objeto.name == "Area3D planeta":
					cambiar_textura(objeto)
					print("Planeta eliminado.")

func crear_planeta_en(pos):
	var nuevo_planeta = NUEVO_PLANETA.instantiate()
	nuevo_planeta.position = pos + Vector3.UP * 0.5 
	get_tree().get_current_scene().add_child(nuevo_planeta)
	
func crear_asteroide_en(pos):
	var nuevo_asteroide = NUEVO_ASTEROIDE.instantiate()
	nuevo_asteroide.position = pos + Vector3.UP * 0.5 
	get_tree().get_current_scene().add_child(nuevo_asteroide)
	
func cambiar_textura(objeto):
	var planeta_instance = objeto.get_parent()
	if planeta_instance and planeta_instance.has_method("_set_random_texture"):
		planeta_instance._set_random_texture()

func _on_crear_planeta_pressed() -> void:
	eliminando_asteroide_activo = false
	eliminando_planeta_activo = false
	creando_asteroide_activo = false
	cambiar_textura_planeta_activo = false
	creando_planeta_activo = !creando_planeta_activo 
	
	if creando_planeta_activo:
		print("Modo de creación de planeta ACTIVADO.")
	else:
		print("Modo de creación de planeta DESACTIVADO.")

func _on_eliminar_seleccionado_pressed() -> void:
	eliminando_asteroide_activo = false
	creando_planeta_activo = false
	creando_asteroide_activo = false
	cambiar_textura_planeta_activo = false
	eliminando_planeta_activo = !eliminando_planeta_activo
	
	if eliminando_planeta_activo:
		print("Modo de eliminación de planeta ACTIVADO. Haz clic en un planeta.")
	else:
		print("Modo de eliminación de planeta DESACTIVADO.")


func _on_crear_asteroide_pressed() -> void:
	eliminando_planeta_activo = false
	eliminando_asteroide_activo = false
	creando_planeta_activo = false
	cambiar_textura_planeta_activo = false
	creando_asteroide_activo = !creando_asteroide_activo 
	
	if creando_asteroide_activo:
		print("Modo de creación de asteroide ACTIVADO.")
	else:
		print("Modo de creación de asteroide DESACTIVADO.")


func _on_cambiar_textura_pressed() -> void:
	eliminando_planeta_activo = false
	eliminando_asteroide_activo = false
	creando_planeta_activo = false
	creando_asteroide_activo = false
	cambiar_textura_planeta_activo = !cambiar_textura_planeta_activo
	
	if cambiar_textura_planeta_activo:
		print("Modo de cambio de textura ACTIVADO.")
	else:
		print("Modo de cambio de textura DESACTIVADO.")


func _on_eliminar_asteroide_pressed() -> void:
	eliminando_planeta_activo = false
	cambiar_textura_planeta_activo = false
	creando_planeta_activo = false
	creando_asteroide_activo = false
	eliminando_asteroide_activo = !eliminando_asteroide_activo
	
	if eliminando_asteroide_activo:
		print("Modo de eliminación de asteroide ACTIVADO.")
	else:
		print("Modo de eliminación de asteroide DESACTIVADO.")
