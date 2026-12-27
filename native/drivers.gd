class_name PeerList
extends SimulatedIdentity
@export var prefab:PackedScene

func _ready() -> void:
	Simulated.on(Simulated.player_joined,join_driver)
	Simulated.on(Simulated.player_left,drop_driver)

func join_driver(player:int) -> void:
	var driver := prefab.instantiate() as PeerDriver
	driver.give_ownership(player)
	add_sibling(driver)

func drop_driver(player:int) -> void:
	for driver: PeerDriver in Simulated.find_all(PeerDriver):
		if driver.owner_id==player:
			driver.queue_free()
