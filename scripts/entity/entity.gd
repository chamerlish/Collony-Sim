class_name Entity extends CharacterBody2D


var _hp: float = 10.0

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
	)

func _die():
	queue_free()

func get_hp():
	return _hp

func damage_entity(amount: float, instigator: Node):
	_hp -= amount
	if _hp <= 0:
		EventHandler.entity_died.emit(self, instigator)
		_die()

func heal_entity(amount: float, _instigator: Node):
	_hp += amount
