extends Node3D

@export var intensidad_sacudida: float = 0.6
@export var duracion_sacudida: float = 0.5

func _ready():
	if has_node("GPUParticles3D"):
		$GPUParticles3D.emitting = true
	
	var camara = get_viewport().get_camera_3d()
	if camara:
		vibrar_camara(camara)
	
	await get_tree().create_timer(2.0).timeout
	queue_free()

func vibrar_camara(camara_ref: Camera3D):
	var posicion_original = camara_ref.h_offset
	var tiempo = 0.0
	while tiempo < duracion_sacudida:
		camara_ref.h_offset = randf_range(-intensidad_sacudida, intensidad_sacudida)
		camara_ref.v_offset = randf_range(-intensidad_sacudida, intensidad_sacudida)
		tiempo += get_process_delta_time()
		await get_tree().process_frame
	camara_ref.h_offset = 0
	camara_ref.v_offset = 0
