extends CanvasLayer
var game
var panel=HBoxContainer.new()
var address=LineEdit.new()
var info=Label.new()
var clock=0.0
var others={}
var reported=false
func bind(root):
	game=root
	Purr.godot_network=true
	panel.position=Vector2(45,180)
	add_child(panel)
	address.text="127.0.0.1:7777"
	address.custom_minimum_size.x=270
	panel.add_child(address)
	for cmd in ["Host LAN","Join","Solo","Close"]:
		var b=Button.new()
		b.text=cmd
		panel.add_child(b)
		b.pressed.connect(perform.bind(cmd))
	panel.add_child(info)
	panel.hide()
	for arg in OS.get_cmdline_user_args():
		if arg=="--host": perform("Host LAN")
		if arg=="--join": perform("Join")
func perform(cmd):
	match cmd:
		"Host LAN": Session.open(7777)
		"Join": Session.join(address.text.strip_edges())
		"Solo": Session.start()
		"Close": menu()
func menu():
	panel.visible=not panel.visible
	if not panel.visible: address.release_focus()
func editing(): return panel.visible
func _process(dt):
	if not game: return
	info.text="  "+Session.room+"  |  "+str(Session.players.size())+" players"
	clock+=dt
	var send=clock>.08 and Session.players.size()>1
	if send: clock=0.
	var seen={}
	for peer in game.get_children():
		if not peer is PeerDriver: continue
		if peer.is_owner:
			if send: Simulated.send_command(peer.report,[game.pos.x,game.pos.z,game.yaw,not game.driving])
			continue
		if not peer.owner_id: continue
		var id=peer.owner_id
		seen[id]=true
		if not others.has(id):
			var car=game.Car.make(Color("44cfe6"),false)
			var walker=game.person(Color("44cfe6"))
			game.add_child(car)
			game.add_child(walker)
			others[id]=[car,walker]
		var pair=others[id]
		pair[0].visible=not peer.walking
		pair[1].visible=peer.walking
		var node=pair[int(peer.walking)]
		node.position=node.position.lerp(Vector3(peer.px,0,peer.pz),minf(dt*14,1.))
		node.rotation.y=peer.heading
		if not reported and peer.pz!=46.:
			reported=true
			print("CONVOY verified remote position ",peer.px," ",peer.pz)
	for id in others.keys():
		if not seen.has(id):
			for n in others[id]: n.queue_free()
			others.erase(id)
