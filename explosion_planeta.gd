extends Node3D

@onready var luz = $OmniLight3D
@onready var sonido = $AudioStreamPlayer3D

var tiempo_transcurrido = 0.0
var duracion_luz = 3.0
var energia_inicial = 25.0

func _ready():
	luz.light_energy = energia_inicial
	luz.omni_range = 80.0 
	luz.light_color = Color(1.0, 0.7, 0.3) 
	
	sonido.pitch_scale = 0.5 
	sonido.play()
	
	if has_node("GPUParticles3D"):
		$GPUParticles3D.emitting = true

	var camara = get_viewport().get_camera_3d()
	if camara:
		super_vibrar_camara(camara)
	
	await get_tree().create_timer(0.1).timeout 
	var objetos_cerca = $Area3D.get_overlapping_bodies()
	for objeto in objetos_cerca:
		if objeto is RigidBody3D:
			var impulso = (objeto.global_position - global_position).normalized() * 50.0
			objeto.apply_central_impulse(impulso)

func _process(delta):
	if tiempo_transcurrido < duracion_luz:
		tiempo_transcurrido += delta
		luz.light_energy = lerp(energia_inicial, 0.0, tiempo_transcurrido / duracion_luz)
	elif tiempo_transcurrido >= duracion_luz:
		queue_free() 

func super_vibrar_camara(camara_ref: Camera3D):
	var tiempo = 0.0
	while tiempo < 1.5:
		camara_ref.h_offset = randf_range(-1.5, 1.5)
		camara_ref.v_offset = randf_range(-1.5, 1.5)
		tiempo += get_process_delta_time()
		await get_tree().process_frame
	camara_ref.h_offset = 0
	camara_ref.v_offset = 0
