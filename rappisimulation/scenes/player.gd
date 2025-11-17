class_name Player
extends CharacterBody2D

@onready var nav_agent = $NavigationAgent2D

var velocidad: float = 100.0
var velocidad_inicial: float = self.velocidad 
var ajuste_velocidad: float = 1.0

var lugar_pedido: Vector2 = Vector2.ZERO
var lugar_entrega: Vector2 = Vector2.ZERO
var entregando = false
var recogiendo = false
var entrega_terminada = false

func _physics_process(delta):
	if lugar_pedido != Vector2.ZERO and recogiendo:
		nav_agent.target_position = lugar_pedido
	
	if lugar_entrega != Vector2.ZERO and entregando:
		nav_agent.target_position = lugar_entrega
	
	if nav_agent.is_navigation_finished():
		if entregando:
			entrega_terminada = true
			entregando = false
		
		if recogiendo:
			entregando = true
			recogiendo = false
			
		if entrega_terminada:
			recogiendo = false
		
		return

	var next_position = nav_agent.get_next_path_position()
	var next_position2 = Vector2(next_position)
	
	if int(next_position2.x) % 10 != 0:
		next_position2.x -= int(next_position2.x) % 10
	if int(next_position2.y) % 10 != 0:
		next_position2.y -= int(next_position2.y) % 10 
	
	var direction = (next_position - global_position).normalized()
	
	velocity = direction * (self.velocidad / self.ajuste_velocidad)
	move_and_slide()
