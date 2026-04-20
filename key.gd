extends Area3D

func _on_body_entered(body):
	print("Algo tocó la llave:", body.name)

	if body.name == "Player":
		body.has_key = true
		print("Llave recogida")
		queue_free()
