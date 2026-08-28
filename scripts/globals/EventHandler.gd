extends Node

signal interact_with_object(station: InteractableObjects, interation_index: int, iterator: Minion)
signal entity_died(target: Entity, instigator: Node)
signal entity_hp_altered(target: Entity, instigator: Node, amount: float)
