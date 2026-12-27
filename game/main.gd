extends Node3D
const City=preload("res://city.gd")
const Car=preload("res://car.gd")
const Hud=preload("res://hud.gd")
const PLACES=["Ateneul Român","Arcul de Triumf","Palatul Parlamentului","Grădina Cișmigiu","Piața Unirii","Gara de Nord","Piața Victoriei"]
const STOPS=[Vector3(45,0,-103),Vector3(45,0,-403),Vector3(-150,0,202),Vector3(-45,0,0),Vector3(200,0,200),Vector3(-300,0,-195),Vector3(0,0,-300)]
const JOBS=[[0,1],[3,2],[5,4],[1,2],[6,0],[4,5]]
const PAINT=["c5412a","147982","fac75b","314460","e1e4dc"]
var city
var hud
var cam
var car
var actor
var driving=true
var yaw=0.0
var orbit=0.0
var tilt=0.0
var speed=0.0
var pos=Vector3(4,0,46)
var parked=pos
var traffic=[]
var police
var heat=0.0
var elapsed=0.0
var notice=""
var display_time=0.0
var cash=0
var done=0
var paint=0
var loaded=false
var timer=0.
var marker
var walkers=[]
var low=false
var sun
var sound
var phase=0.
var engine
var remote=null
var peers=[]
var shot=false
var benchmark=false
var samples=[]
var last_frame=0

func stop_id(): return JOBS[done%JOBS.size()][int(loaded)]
func goal(): return STOPS[stop_id()]
func say(s):
	notice=s
	display_time=3.
func slot():
	return "user://test.save" if "--smoke" in OS.get_cmdline_user_args() else "user://profile.save"
func save_game():
	var f=FileAccess.open(slot(),FileAccess.WRITE)
	if f: f.store_var([cash,done,paint])
func _ready():
	city=City.new()
	hud=Hud.new()
	cam=Camera3D.new()
	sun=DirectionalLight3D.new()
	sound=AudioStreamPlayer.new()
	var f=FileAccess.open(slot(),FileAccess.READ)
	if f and not "--smoke" in OS.get_cmdline_user_args():
		var s=f.get_var()
		if s is Array and s.size()==3:
			cash=s[0]
			done=s[1]
			paint=s[2]
	var env=Environment.new()
	var sk=Sky.new()
	var sky=ProceduralSkyMaterial.new()
	sky.sky_top_color=Color("4986ba")
	sky.sky_horizon_color=Color("e8c89f")
	sky.sky_curve=.066
	sky.ground_horizon_color=Color("dcc3a2")
	sk.sky_material=sky
	env.background_mode=Environment.BG_SKY
	env.sky=sk
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("bac9df")
	env.ambient_light_energy=.47
	env.fog_enabled=true
	env.fog_light_color=Color("f6d8b8")
	env.fog_density=.0019
	env.tonemap_mode=Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure=.89
	var we=WorldEnvironment.new()
	we.environment=env
	add_child(we)
	sun.rotation_degrees=Vector3(-37,-34,0)
	sun.light_color=Color("ffe0ac")
	sun.light_energy=.58
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=110
	sun.shadow_opacity=.74
	add_child(sun)
	print("Building Bucharest")
	add_child(city)
	print("Districts ready")
	replace_car()
	actor=person(Color("219397"))
	add_child(actor)
	actor.hide()
	add_child(cam)
	cam.fov=65
	cam.far=620
	cam.position=pos+Vector3(0,3.8,7.7)
	cam.current=true
	for i in 38:
		var t=Car.make(Color(PAINT[i%5]),false)
		add_child(t)
		traffic.append(t)
	for i in 65:
		var p=person(Color(PAINT[i%5]))
		add_child(p)
		walkers.append(p)
	police=Car.make(Color("eeeeea"),true,true)
	add_child(police)
	police.hide()
	marker=MeshInstance3D.new()
	var torus=TorusMesh.new()
	torus.inner_radius=3.76
	torus.outer_radius=4.0
	torus.rings=36
	torus.ring_segments=6
	marker.mesh=torus
	var mat=city.paint("ffd242")
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	marker.material_override=mat
	add_child(marker)
	hud.g=self
	add_child(hud)
	var stream=AudioStreamGenerator.new()
	stream.mix_rate=16000
	stream.buffer_length=.12
	sound.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
	sound.stream=stream
	sound.volume_db=-18
	add_child(sound)
	if DisplayServer.get_name()!="headless":
		sound.play()
		engine=sound.get_stream_playback()
	quality(OS.has_feature("web") or OS.has_feature("mobile"))
	if ResourceLoader.exists("res://convoy.tscn"):
		remote=load("res://convoy.tscn").instantiate()
		add_child(remote)
		remote.bind(self)
	print("Drive ready")
	say("BUN VENIT  •  Follow the yellow route")
	for arg in OS.get_cmdline_user_args():
		if arg=="--probe": pos.z=21.
		if arg=="--benchmark":
			benchmark=true
			quality(true)
		if arg=="--smoke": call_deferred("smoke")
		if arg.begins_with("--shot"):
			shot=true
			call_deferred("photograph",arg)

func _exit_tree():
	if sound:
		sound.stop()
		engine=null
		sound.stream=null

func quality(value):
	low=value
	get_viewport().scaling_3d_scale=.75 if low else 1.
	get_viewport().msaa_3d=Viewport.MSAA_DISABLED if low else Viewport.MSAA_2X
	sun.shadow_enabled=not low
	sun.directional_shadow_max_distance=55 if low else 110
	cam.far=270 if low else 378

func replace_car():
	if car: car.queue_free()
	car=Car.make(Color(PAINT[paint]))
	add_child(car)
	car.position=parked
	car.rotation.y=yaw

func person(c):
	var root=Node3D.new()
	for i in 4:
		var part=MeshInstance3D.new()
		var b=BoxMesh.new()
		b.size=[Vector3(.32,.33,.31),Vector3(.52,.67,.29),Vector3(.18,.79,.22),Vector3(.18,.79,.22)][i]
		part.mesh=b
		part.position=[Vector3(0,1.66,0),Vector3(0,1.13,0),Vector3(-.14,.42,0),Vector3(.14,.42,0)][i]
		part.material_override=city.paint([Color("be855d"),c,Color("263344"),Color("263344")][i])
		root.add_child(part)
	return root

func action(k):
	match k:
		KEY_E:
			if driving:
				if abs(speed)>4: return say("Slow down to get out")
				parked=pos
				pos+=Vector3.RIGHT.rotated(Vector3.UP,yaw)*2
			else:
				if pos.distance_to(parked)>4: return say("Walk back to your car")
				pos=parked
				yaw=car.rotation.y
			speed=0.
			driving=not driving
			actor.visible=not driving
		KEY_R:
			pos=Vector3(roundf(pos.x/100.)*100+4,0,roundf(pos.z/100.)*100)
			yaw=0.
			speed=0.
			orbit=0.
			driving=true
			actor.hide()
			parked=pos
		KEY_C:
			if not driving: return
			if cash<100: return say("Respray costs 100 lei")
			cash-=100
			paint=(paint+1)%PAINT.size()
			replace_car()
			save_game()
			say("New paint  •  −100 lei")
		KEY_Q:
			quality(not low)
			say("Economy" if low else "High detail")
		KEY_M: hud.big=not hud.big
		KEY_V: sound.stream_paused=not sound.stream_paused
		KEY_N:
			if remote: remote.menu()
			else: say("Convoy requires the native PurrNet build")

func _unhandled_input(e):
	if e is InputEventKey and e.pressed and not e.echo: action(e.keycode)
	if e is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		orbit-=e.relative.x*.006
		tilt=clampf(tilt+e.relative.y*.01,-1.3,5.)
	if e is InputEventScreenTouch or e is InputEventScreenDrag: hud.touch(e)

func blocked(p):
	if maxf(absf(p.x),absf(p.z))>707: return true
	var cell=Vector2i(floori(p.x/100.),floori(p.z/100.))
	var inside=Vector2(absf(fposmod(p.x,100)-50),absf(fposmod(p.z,100)-50))
	var gap=35.1 if driving else 34.
	if City.PARKS.has(cell) and not driving: return false
	if cell==City.SITES[2]: return inside.x<14 and inside.y<9 and inside.x>3.5
	if cell==City.SITES[1]: gap=27
	if cell==City.SITES[0]: return inside.x<39 and inside.y<32
	return inside.x<gap and inside.y<gap

func move_player(dt,turn,gas,brake):
	var dir=Vector3.FORWARD.rotated(Vector3.UP,yaw)
	if driving:
		if gas!=0:
			speed+=gas*dt*(21. if gas*speed<0 else 10.2)
		speed=move_toward(speed,0.,dt*(24. if brake else (2.1 if gas==0 else .7)))
		speed=clampf(speed,-12.,46.)
		yaw-=turn*dt*minf(1.,absf(speed)*.27)*signf(speed)*(2.2 if brake else 1.55)
		dir=Vector3.FORWARD.rotated(Vector3.UP,yaw)
	else:
		yaw-=turn*dt*2.7
		speed=gas*(7.5 if brake else 4.7)
	var dest=pos+dir*speed*dt
	if blocked(dest):
		if abs(speed)>18: alert()
		speed*=-.23
	else: pos=dest
	if driving:
		car.position=pos
		car.rotation.y=yaw
		car.rotation.z=lerpf(car.rotation.z,-turn*speed*.0014,.1)
		parked=pos
	else:
		actor.position=pos+Vector3.UP*.1
		actor.rotation.y=yaw
		actor.get_child(2).rotation.x=.45*sin(elapsed*12) if speed else 0.
		actor.get_child(3).rotation.x=-actor.get_child(2).rotation.x

func alert():
	if heat<=0.:
		police.position=pos+Vector3.BACK.rotated(Vector3.UP,yaw)*26
		police.show()
		say("PATROL  •  Break contact")
	heat=14.

func patrol(dt):
	if heat<=0: return
	var v=pos-police.position
	var d=v.length()
	var target=pos
	if absf(v.x)>13 and absf(v.z)>13:
		var p=police.position
		var ix=roundf(p.x/100)*100
		var iz=roundf(p.z/100)*100
		if absf(p.x-ix)<absf(p.z-iz): target=Vector3(ix,0,roundf(pos.z/100)*100)
		else: target=Vector3(roundf(pos.x/100)*100,0,iz)
	var u=target-police.position
	if u.length()>.1:
		police.look_at(target)
		police.position=police.position.move_toward(target,dt*15)
	heat-=dt*(2. if d>70 else 1.)
	if d<3:
		cash=maxi(0,cash-80)
		save_game()
		heat=0.
		speed=0.
		say("Stopped by patrol  •  Fine up to 80 lei")
	elif heat<=0.: say("Pursuit escaped")
	if heat<=0.: police.hide()

func population():
	for i in traffic.size():
		var v=traffic[i]
		var side=1 if i%2 else -1
		var a=((i*5)%9-4)*100+4*side
		var b=fposmod(i*173-elapsed*(10+i%6)*side+700,1400)-700
		if i==0: a=-4; b=fposmod(elapsed*11+610,1400)-700
		if i==1: a=4; b=fposmod(682-elapsed*12,1400)-700
		v.position=Vector3(a,0,b) if i<19 else Vector3(-b,0,a)
		v.rotation.y=(0. if side==1 else PI)+(.0 if i<19 else -PI/2)
		var d=v.position.distance_squared_to(pos)
		v.visible=d<36000
		if d<8 and driving and abs(speed)>4:
			speed*=-.38
			alert()
	for i in walkers.size():
		var w=walkers[i]
		var x=(i%7-3)*100+12*(1 if i%2 else -1)
		var z=(i%9-4)*100+50+30*sin(elapsed*.054+i*6.8)
		w.position=Vector3(x,.13,z)
		w.visible=w.position.distance_squared_to(pos)<12000
		if w.visible:
			w.get_child(2).rotation.x=sin(elapsed*6+i)*.32
			w.get_child(3).rotation.x=-w.get_child(2).rotation.x

func job(dt):
	if loaded:
		timer-=dt
		if timer<=0:
			loaded=false
			say("Time expired  •  Collect another parcel")
	marker.position=goal()+Vector3.UP*.08
	if pos.distance_to(goal())<8 and absf(speed)<5. and driving:
		if heat>0: return
		if loaded:
			var reward=180+int(timer)*2
			cash+=reward
			done+=1
			say("Delivered  +%d lei"%reward)
			save_game()
		else:
			timer=85.+pos.distance_to(STOPS[JOBS[done%JOBS.size()][1]])*.06
			say("Parcel aboard  •  Deliver before time runs out")
		loaded=not loaded

func _physics_process(dt):
	elapsed+=dt
	display_time-=dt
	var turn=float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or hud.held(1))-float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or hud.held(0))
	var gas=float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or hud.held(3))-float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or hud.held(2))
	if not shot and not hud.big and not (remote and remote.editing()):
		move_player(dt,turn,gas,Input.is_key_pressed(KEY_SPACE) or hud.held(4))
	city.stream(pos)
	population()
	patrol(dt)
	job(dt)
	if shot: return
	if driving and absf(speed)>2 and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		orbit=lerp_angle(orbit,0.,dt*3)
	var back=Vector3.BACK.rotated(Vector3.UP,yaw+orbit)
	var length=7.6 if driving else 4.3
	while length>1.5 and blocked(pos+back*length): length-=.45
	var desired=pos+back*length+Vector3.UP*((3.55 if driving else 2.45)+tilt)
	cam.position=cam.position.lerp(desired,1-exp(-dt*12.))
	cam.look_at(pos+Vector3.UP*1.12-back*3)
	cam.fov=lerpf(cam.fov,64.+absf(speed)*.33,.06)

func _process(_dt):
	if benchmark:
		pos.z=45.-fmod(elapsed*22.,520.)
		var now=Time.get_ticks_usec()
		if elapsed>1. and last_frame>0: samples.append((now-last_frame)/1000.)
		last_frame=now
		if samples.size()>=90:
			samples.sort()
			print("Economy frame ms median ",samples[45]," p95 ",samples[85]," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," texture bytes ",Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))
			get_tree().quit()
	if engine and not sound.stream_paused and DisplayServer.get_name()!="headless":
		var n=engine.get_frames_available()
		for i in n:
			phase=fmod(phase+TAU*(38.+abs(speed)*2.9)/16000.,TAU)
			var sample=(sin(phase)+sin(phase*2)*.22+sin(phase*3)*.16)*(.12+abs(speed)*.012) if driving else 0.
			engine.push_frame(Vector2.ONE*sample)
	hud.queue_redraw()

func photograph(arg):
	if arg=="--shot-wide":
		cam.position=Vector3(115,120,45)
		cam.look_at(Vector3(-25,0,-180))
		hud.hide()
	elif arg=="--shot-car":
		cam.position=Vector3(8,1.25,51)
		cam.look_at(Vector3(3,1,45))
		hud.hide()
	else: cam.look_at(pos+Vector3(0,1,-3))
	for i in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../build/"+arg.substr(2)+".png"))
	get_tree().quit()

func fail(reason):
	printerr("FAIL ",reason)
	get_tree().quit(1)

func smoke():
	for i in 3: await get_tree().physics_frame
	var prev=pos
	for i in 60: move_player(1./60,0.,1.,false)
	if pos.z>=prev.z: return fail("movement")
	if not blocked(Vector3(250,0,250)): return fail("collision")
	speed=0.
	action(KEY_E)
	if driving: return fail("foot")
	action(KEY_E)
	if not driving: return fail("enter")
	pos=goal()
	job(.1)
	if not loaded: return fail("pickup")
	pos=goal()
	job(.1)
	if loaded or cash<=0: return fail("delivery")
	alert()
	if heat<=0: return fail("patrol")
	patrol(20.)
	if heat>0: return fail("escape")
	var data=FileAccess.open(slot(),FileAccess.READ)
	if not data or data.get_var()[1]!=done: return fail("save")
	for target in [Vector3(-680,0,-680),Vector3(680,0,680),Vector3.ZERO]:
		city.stream(target)
		if city.sectors.size()>49: return fail("stream")
	print("PASS driving, collision, exit/enter, pickup, delivery, pursuit, save. City instances ",city.num_instances)
	get_tree().quit()
