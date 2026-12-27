extends RefCounted

# Four quarter arcs per level. Each ring is (height, half width, front, rear, corner radius).
static func ring(spec,segments):
	var points=[]
	var r=spec[4]
	for side in 4:
		var center=Vector3((spec[1]-r)*(1 if side in [0,3] else -1),spec[0],spec[3]-r if side<2 else spec[2]+r)
		for n in segments+1:
			var a=(side+float(n)/segments)*PI/2
			points.append(center+Vector3(cos(a),0,sin(a))*r)
	return points

static func loft(parent,specs,material,segments=3):
	var mesh=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev=[]
	for spec in specs:
		var rim=ring(spec,segments)
		if prev.size():
			for i in rim.size():
				var j=(i+1)%rim.size()
				for v in [prev[i],prev[j],rim[i],rim[i],prev[j],rim[j]]: mesh.add_vertex(v)
		prev=rim
	for i in range(1,prev.size()-1):
		for v in [prev[0],prev[i],prev[i+1]]: mesh.add_vertex(v)
	mesh.generate_normals()
	mesh.index()
	part(parent,mesh.commit(),Vector3.ZERO,material)

static func mat(c,rough=.5,metal=.0):
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(c)
	m.roughness=rough
	m.metallic=metal
	return m

static func part(parent,mesh,p,m):
	var n=MeshInstance3D.new()
	n.mesh=mesh
	n.position=p
	n.material_override=m
	parent.add_child(n)
	return n

static func box(root,p,s,m):
	var b=BoxMesh.new()
	b.size=s
	return part(root,b,p,m)

static func cylinder(root,p,r,w,m,segments=18):
	var t=CylinderMesh.new()
	t.top_radius=r
	t.bottom_radius=r
	t.height=w
	t.radial_segments=segments
	var node=part(root,t,p,m)
	node.rotation.z=PI/2
	return node

static func make(paint:Color,detail:bool=true,police:bool=false)->Node3D:
	var car=Node3D.new()
	var coat=mat(paint,.26,.23)
	if detail:
		coat=ShaderMaterial.new()
		coat.shader=preload("res://enamel.gdshader")
		coat.set_shader_parameter("lacquer",paint)
	var glass=mat("152738",.19)
	var rubber=mat("17191e",.82)
	var rim=mat("b5bfc2",.32,.72)
	var tail=mat("d61412",.22)
	tail.emission_enabled=true
	tail.emission=Color("ad0804")
	var slices=4 if detail else 1
	loft(car,[[.20,.82,-2.05,2.09,.16],[.27,.905,-2.17,2.18,.19],[.48,.93,-2.22,2.22,.19],[.79,.925,-2.19,2.19,.15],[.88,.89,-2.1,2.13,.14],[.92,.82,-1.7,2.06,.14]],coat,slices)
	loft(car,[[.914,.841,-1.26,1.67,.16],[1.365,.708,-.54,1.02,.16]],glass,slices)
	loft(car,[[1.36,.712,-.56,1.04,.15],[1.411,.687,-.49,.99,.16],[1.44,.55,-.33,.81,.19]],coat,slices)
	for side in [-1,1]:
		for z in [-1.4,1.41]:
			var center=Vector3(side*.854,.34,z)
			cylinder(car,center,.343,.215,rubber,24 if detail else 10)
			if detail:
				var outer=center+Vector3.RIGHT*side*.108
				cylinder(car,outer,.228,.018,rim)
				cylinder(car,outer+Vector3.RIGHT*side*.013,.155,.012,rubber)
				for i in 4:
					box(car,outer+Vector3.RIGHT*side*.023,Vector3(.013,.39,.032),rim).rotation.x=i*PI/4
		box(car,Vector3(side*.575,.708,2.204),Vector3(.518,.176,.045),tail)
		box(car,Vector3(side*.57,.651,-2.205),Vector3(.48,.16,.052),mat("fff2d6",.28))
		if detail:
			box(car,Vector3(side*.56,.694,2.232),Vector3(.4,.025,.009),mat("ffb442"))
			box(car,Vector3(side*.925,.547,0),Vector3(.019,.047,3.54),rubber)
			box(car,Vector3(side*.924,.81,.41),Vector3(.018,.035,.16),rim)
			box(car,Vector3(side*.93,1.,-.91),Vector3(.28,.11,.147),coat)
			box(car,Vector3(side*.778,1.142,.232),Vector3(.043,.476,.106),rubber).rotation.z=side*.29
			for end in [-1,1]:
				var pillar=box(car,Vector3(side*.746,1.14,1.29 if end>0 else -.86),Vector3(.107,.081,.9),coat)
				pillar.rotation.x=end*.59
				pillar.rotation.y=side*end*.22
			cylinder(car,Vector3(side*.59,.216,2.183),.058,.18,rim).rotation=Vector3(PI/2,0,0)
	if detail:
		box(car,Vector3(0,.41,2.19),Vector3(1.75,.09,.095),rubber)
		box(car,Vector3(0,.34,2.196),Vector3(1.73,.024,.072),rim)
		box(car,Vector3(0,.61,2.222),Vector3(.526,.133,.019),mat("e5e6db"))
		box(car,Vector3(-.233,.61,2.233),Vector3(.045,.133,.01),mat("134291"))
		var license=Label3D.new()
		license.text="B  48  VLT"
		license.position=Vector3(.016,.61,2.24)
		license.pixel_size=.002
		license.font_size=40
		license.outline_size=0
		license.modulate=Color("101925")
		car.add_child(license)
		box(car,Vector3(0,.925,2.024),Vector3(1.58,.052,.118),coat)
		box(car,Vector3(0,.647,-2.217),Vector3(.63,.17,.052),rubber)
	if police:
		for i in [-1,1]:
			box(car,Vector3(i*.25,1.5,0),Vector3(.5,.126,.22),mat("ff2535" if i<0 else "3266fc"))
	return car
