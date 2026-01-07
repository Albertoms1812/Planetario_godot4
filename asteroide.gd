extends RigidBody3D

@export var velocidad_maxima: float = 15.0
@export var posicion_sol: Vector3 = Vector3.ZERO
@export var fuerza_gravedad: float = 20.0
@export var factor_atraccion_planeta: float = 50.0

const EFECTO_EXPLOSION = preload("res://explosion_asteroide.tscn") 

var planetas_actuales: Array[Node3D] = []

func _ready():
	body_entered.connect(_on_body_entered)
	
	var detector_area = $Asteroide/Area3D_asteroide
	detector_area.body_entered.connect(_on_area_3d_body_entered)
	detector_area.body_exited.connect(_on_area_3d_body_exited)
	
	linear_velocity = Vector3(randf_range(-5, 5), 0, randf_range(-3, 3))

func _physics_process(delta):
	var direccion_sol = (posicion_sol - global_position).normalized()
	var distancia_sol = global_position.distance_to(posicion_sol)
	
	if distancia_sol > 1.0:
		var fuerza_sol = direccion_sol * (fuerza_gravedad / (distancia_sol * distancia_sol))
		apply_central_force(fuerza_sol * 150)

	for planeta in planetas_actuales:
		if is_instance_valid(planeta):
			var direccion = (planeta.global_position - global_position).normalized()
			var distancia = global_position.distance_to(planeta.global_position)
			var fuerza = factor_atraccion_planeta / distancia 
			apply_central_force(direccion * (fuerza / 1.15))
	
	if linear_velocity.length() > velocidad_maxima:
		linear_velocity = linear_velocity.normalized() * velocidad_maxima
		
func _instanciar_explosion(posicion: Vector3):
	if EFECTO_EXPLOSION:
		var instancia = EFECTO_EXPLOSION.instantiate()
		get_tree().root.add_child(instancia) 
		instancia.global_position = posicion
		print("¡BOOM!")

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("planeta"):
		_instanciar_explosion(global_position)
		body.queue_free() 
		queue_free()
		
	elif body.name.to_lower().contains("sol"):
		_instanciar_explosion(global_position)
		queue_free()

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("planeta"):
		planetas_actuales.append(body)

func _on_area_3d_body_exited(body: Node3D) -> void:
	if body in planetas_actuales:
		planetas_actuales.erase(body)
