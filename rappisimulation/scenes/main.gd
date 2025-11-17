extends Node2D

@onready var tienda_mascotas_pedido: Node2D = %tienda_mascotas_pedido
@onready var restaurante_pedido: Node2D = %restaurante_pedido
@onready var departamentos_1_entrega: Node2D = %departamentos1_entrega
@onready var ferreteria_pedido: Node2D = %ferreteria_pedido
@onready var panaderia_pedido: Node2D = %panaderia_pedido
@onready var supermercado_pedido: Node2D = %supermercado_pedido
@onready var casa_1_entrega: Node2D = %casa1_entrega
@onready var pasteleria_pedido: Node2D = %pasteleria_pedido
@onready var casa_2_entrega: Node2D = %casa2_entrega
@onready var zapateria_pedido: Node2D = %zapateria_pedido
@onready var casa_3_entrega: Node2D = %casa3_entrega
@onready var parque_entrega: Node2D = %"parque entrega"
@onready var edificio_1_entrega: Node2D = %edificio1_entrega
@onready var iglesia_entrega: Node2D = %iglesia_entrega
@onready var cine_entrega: Node2D = %cine_entrega
@onready var edificio_2_entrega: Node2D = %edificio2_entrega
@onready var departamento_2_entrega: Node2D = %departamento2_entrega
@onready var casa_4_entrega: Node2D = %casa4_entrega
@onready var hospital_pedido: Node2D = %hospital_pedido
@onready var floreria_pedido: Node2D = %floreria_pedido
@onready var carniceria_pedido: Node2D = %carniceria_pedido
@onready var vecindario_entrega: Node2D = %vecindario_entrega
@onready var tienda_ropa_pedido: Node2D = %tienda_ropa_pedido

@onready var tiempo: Label = %tiempo
@onready var cantidad_pedidos_pendientes: Label = %cantidad_pedidos_pendientes
@onready var tipo_evento: Label = %tipo_evento
@onready var tipo_transporte: Label = %tipo_transporte
@onready var cantidad_pedidos_entregados: Label = %cantidad_pedidos_entregados
@onready var estado: Label = %estado

@onready var player: Player = %Player

const PEDIDO = preload("res://scenes/PaquetePedido.tscn")

var contador_tiempo: float = 0.0
var tiempo_simulacion: float = 0.5
var tiempo_transcurrido: int = 0
var random = RandomNumberGenerator.new()

var ubicaciones_pedidos = []
var ubicaciones_entregas = []
var ubicaciones_pedidos_disponibles = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
var ubicaciones_entregas_disponibles = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]
var pedidos_pendientes = []
var paquetes = []
var pedidos_entregados: int = 0


func _ready() -> void:
	randomize()
	self.ubicaciones_entregas = [casa_1_entrega, casa_2_entrega, casa_3_entrega, casa_3_entrega, edificio_1_entrega, edificio_2_entrega, departamentos_1_entrega, departamento_2_entrega, vecindario_entrega, iglesia_entrega, cine_entrega, parque_entrega]
	self.ubicaciones_pedidos = [tienda_mascotas_pedido, restaurante_pedido, ferreteria_pedido, panaderia_pedido, supermercado_pedido, pasteleria_pedido, zapateria_pedido, floreria_pedido, carniceria_pedido, tienda_ropa_pedido, hospital_pedido]
	if self.player.is_inside_tree():
		self.player.ajuste_velocidad = self.tiempo_simulacion
		var prob_vehiculo = random.randf()
		if prob_vehiculo < 0.33:
			player.velocidad = 100
			player.velocidad_inicial = 100
			self.tipo_transporte.text = "Transporte: Bicicleta"
		elif prob_vehiculo < 0.66:
			player.velocidad = 200
			player.velocidad_inicial = 200
			self.tipo_transporte.text = "Transporte: Carro"
		else:
			player.velocidad = 300
			player.velocidad_inicial = 300
			self.tipo_transporte.text = "Transporte: Motocicleta"


func _process(delta: float) -> void:
	self.contador_tiempo += delta
	
	if self.contador_tiempo >= self.tiempo_simulacion:
		self.contador_tiempo = 0.0
		self.tiempo_transcurrido += 1
		self.tiempo.text = "Tiempo: " + str(tiempo_transcurrido) + " seg"
		self.cantidad_pedidos_pendientes.text = "# ped. pend.: " + str(len(pedidos_pendientes))
		self.cantidad_pedidos_entregados.text = "# ped. entr.: " + str(pedidos_entregados)
		_generar_pedido()
		_proceso_entrega_pedido()


func _generar_pedido() -> void:
	if self.tiempo_transcurrido % 2 == 0:
		if self.random.randf() <= 0.5:
			if len(ubicaciones_pedidos_disponibles) > 0:
				var lugar_pedido = ubicaciones_pedidos_disponibles.pick_random()
				ubicaciones_pedidos_disponibles.erase(lugar_pedido)
				
				var lugar_entrega = ubicaciones_entregas_disponibles.pick_random()
				ubicaciones_entregas_disponibles.erase(lugar_entrega)
				
				pedidos_pendientes.append([lugar_pedido, lugar_entrega])
				self.cantidad_pedidos_pendientes.text = "# ped. pend.: " + str(len(pedidos_pendientes))
				
				var paquete: Pedido = PEDIDO.instantiate()
				paquete.position = ubicaciones_pedidos[lugar_pedido].position
				paquetes.append(paquete)
				self.add_child(paquete)


func _proceso_entrega_pedido() -> void:
	if self.tiempo_transcurrido % 10 == 0:
		var prob_evento = random.randf()
		if prob_evento < 0.2:
			player.velocidad /= 2
			self.tipo_evento.text = "Evento: Trafico"
		elif prob_evento < 0.4:
			player.velocidad *= .8
			self.tipo_evento.text = "Evento: Lluvias"
		else: 
			player.velocidad = player.velocidad_inicial
			self.tipo_evento.text = "Evento: Tranquilo"
	
	if len(pedidos_pendientes) > 0 and !player.recogiendo:
		player.lugar_pedido = ubicaciones_pedidos[pedidos_pendientes[0][0]].position
		player.lugar_entrega = ubicaciones_entregas[pedidos_pendientes[0][1]].position
		player.recogiendo = true
		self.estado.text = "Estado: Recogiendo"
	
	
	if len(pedidos_pendientes) > 0 and player.entregando:
		self.estado.text = "Estado: Entregando"
		self.paquetes[0].visible = false
	
	if len(pedidos_pendientes) > 0 and player.entrega_terminada:
		ubicaciones_pedidos_disponibles.append(pedidos_pendientes[0][0])
		ubicaciones_entregas_disponibles.append(pedidos_pendientes[0][1])
		pedidos_pendientes.remove_at(0)
		pedidos_entregados += 1
		paquetes[0].queue_free()
		paquetes.remove_at(0)
		player.entrega_terminada = false
