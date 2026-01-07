extends Node3D

func _ready():
	# Espera el tiempo de vida de las partículas y borra la escena
	await get_tree().create_timer(1.5).timeout
	queue_free()
