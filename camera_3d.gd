extends Camera3D

@onready var rayo = $RayCast3D

const NUEVO_PLANETA = preload("res://planeta.tscn")
const NUEVO_ASTEROIDE = preload("res://asteroide.tscn")

@export var velocidad_movimiento: float = 30.0

var creando_planeta_activo: bool = false
var eliminando_planeta_activo: bool = false
var creando_asteroide_activo: bool = false
var eliminando_asteroide_activo: bool = false
var cambiar_textura_planeta_activo: bool = false

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _input(evento):
	var posicion_raton = get_viewport().get_mouse_position()
	var origen = project_ray_origin(posicion_raton)
	var destino = origen + project_ray_normal(posicion_raton) * 1000.0
	
	if (creando_planeta_activo or eliminando_planeta_activo or creando_asteroide_activo or cambiar_textura_planeta_activo or eliminando_asteroide_activo) and \
		evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
		
		rayo.global_position = origen
		rayo.look_at(destino)
		rayo.target_position = Vector3(0, 0, -1000)
		rayo.force_raycast_update()
		
		if rayo.is_colliding():
			var objeto = rayo.get_collider()

			if creando_planeta_activo and objeto.name == "StaticBody3D Plano":
				crear_planeta_en(rayo.get_collision_point())
					
			elif eliminando_planeta_activo and objeto.is_in_group("planeta"):
				objeto.queue_free()
					
			elif eliminando_asteroide_activo and objeto.is_in_group("asteroide"):
				objeto.queue_free()
			
			elif creando_asteroide_activo and objeto.name == "StaticBody3D Plano":
				crear_asteroide_en(rayo.get_collision_point())
			
			elif cambiar_textura_planeta_activo and objeto.is_in_group("planeta"):
				if objeto.has_method("_texturas_aleatorias"):
					objeto._texturas_aleatorias()

func _process(delta):
	var direccion_entrada = Vector3.ZERO
	
	if Input.is_key_pressed(KEY_W):
		direccion_entrada.z -= 1
	if Input.is_key_pressed(KEY_S):
		direccion_entrada.z += 1
	if Input.is_key_pressed(KEY_A):
		direccion_entrada.x -= 1
	if Input.is_key_pressed(KEY_D):
		direccion_entrada.x += 1
	if Input.is_key_pressed(KEY_Q):
		direccion_entrada.y += 1
	if Input.is_key_pressed(KEY_E):
		direccion_entrada.y -= 1

	if direccion_entrada != Vector3.ZERO:
		direccion_entrada = direccion_entrada.normalized()
		global_position += (transform.basis * direccion_entrada) * velocidad_movimiento * delta

func crear_planeta_en(posicion):
	var planeta_nuevo = NUEVO_PLANETA.instantiate()
	planeta_nuevo.position = posicion + Vector3.UP * 0.5 
	get_tree().current_scene.add_child(planeta_nuevo)
	
func crear_asteroide_en(posicion):
	var asteroide_nuevo = NUEVO_ASTEROIDE.instantiate()
	asteroide_nuevo.position = posicion + Vector3.UP * 0.5 
	get_tree().current_scene.add_child(asteroide_nuevo)

func _on_crear_planeta_pressed():
	_reset_states()
	creando_planeta_activo = true

func _on_eliminar_seleccionado_pressed():
	_reset_states()
	eliminando_planeta_activo = true

func _on_crear_asteroide_pressed():
	_reset_states()
	creando_asteroide_activo = true

func _on_cambiar_textura_pressed():
	_reset_states()
	cambiar_textura_planeta_activo = true

func _on_eliminar_asteroide_pressed():
	_reset_states()
	eliminando_asteroide_activo = true

func _reset_states():
	creando_planeta_activo = false
	eliminando_planeta_activo = false
	creando_asteroide_activo = false
	eliminando_asteroide_activo = false
	cambiar_textura_planeta_activo = false
