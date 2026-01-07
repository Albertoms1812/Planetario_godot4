extends Node3D

var angulo = 0.0
var velocidad = 1.0
var radio = 1.0

func _ready():
	await get_tree().process_frame 
	radio = position.length()
	angulo = atan2(position.z, position.x)
	velocidad = randf_range(1.0, 2.5)

func _process(delta):
	angulo += velocidad * delta
	var new_pos = Vector3(cos(angulo) * radio, 0, sin(angulo) * radio)
	position = new_pos
