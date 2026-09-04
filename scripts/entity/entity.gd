class_name Entity extends CharacterBody2D


var _hp: float = 10.0
var max_hp: float = _hp

@export var navigation_agent: NavigationAgent2D
@export var health_bar: ProgressBar

var applied_effects: Array[EntityEffect]

func _connect_signal():
	EventHandler.entity_hp_altered.connect(
		func(target: Entity, instigator: Node, amount: float):
			if target != self:
				return
			if amount > 0:
				heal_entity(amount, instigator)
			else: 
				damage_entity(abs(amount), instigator)
				
			health_bar.value = _hp
	)

func _ready() -> void:
	_connect_signal()




func _die():
	queue_free()

func get_hp():
	return _hp

func damage_entity(amount: float, instigator: Node):
	_hp -= amount
	if _hp < max_hp:
		health_bar.modulate.a = lerp(health_bar.modulate.a, 1.0, 0.5)
		health_bar.value = _hp
	if _hp <= 0:
		EventHandler.entity_died.emit(self, instigator)
		_die()

func heal_entity(amount: float, _instigator: Node):
	_hp += amount
	if _hp >= max_hp:
		health_bar.modulate.a = lerp(health_bar.modulate.a, 0.0, 0.5)
		
	
