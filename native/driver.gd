class_name PeerDriver
extends SimulatedIdentity
var px := 4.0
var pz := 46.0
var heading := 0.0
var walking := false

func _ready() -> void:
	Simulated.command(report).with_ownership()

func report(x:float,z:float,angle:float,on_foot:bool) -> void:
	if abs(x)>708.0 or abs(z)>708.0:
		return
	px=x
	pz=z
	heading=angle
	walking=on_foot
