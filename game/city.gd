extends Node3D
const Landmarks = preload("res://landmarks.gd")
const SITES = [Vector2i(-2,1),Vector2i(0,-2),Vector2i(0,-5)]
const PARKS = [Vector2i(-1,-1),Vector2i(1,-5),Vector2i(-3,-2),Vector2i(2,2),Vector2i(-4,3)]
var rng = RandomNumberGenerator.new()
var batches = {}
var mats = {}
var shapes = {}

var num_instances=0

func paint(c,rough=.84):
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(c)
	m.roughness=rough
	return m

func add(k,p,s,c=Color.WHITE,rot=0.0):
	if not batches.has(k): batches[k]=[]
	var b=Basis(Vector3.UP,rot).scaled_local(s)
	batches[k].append([Transform3D(b,p),c])

func flush():
	for k in batches:
		var list=batches[k]
		var mesh=MultiMesh.new()
		mesh.transform_format=MultiMesh.TRANSFORM_3D
		mesh.use_colors=true
		mesh.mesh=shapes.get(k,shapes.box)
		mesh.instance_count=list.size()
		num_instances+=list.size()
		for i in list.size():
			mesh.set_instance_transform(i,list[i][0])
			mesh.set_instance_color(i,list[i][1])
		var node=MultiMeshInstance3D.new()
		node.multimesh=mesh
		node.material_override=mats.get(k,mats.box)
		if k in ["flat","line","leaf","pole"]: node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if k in ["line","pole","detail"]:
			node.visibility_range_end=310
			node.visibility_range_end_margin=35
		sector.add_child(node)
	batches.clear()

func facade(tone,style):
	var im=Image.create(256,256,false,Image.FORMAT_RGBA8)
	im.fill(tone)
	var rim=tone.lightened(.23)
	var shades=["324557","476075","243a4b","597481","314655","75909a","928675"]
	for j in 4:
		for i in 4:
			var x=i*64
			var y=j*64
			var glass=Color(shades[rng.randi_range(0,6)])
			var w=[28,38,44,32][style]
			var off=32-(w>>1)
			im.fill_rect(Rect2i(x,y,64,3),tone.darkened(.19))
			im.fill_rect(Rect2i(x,y+3,64,2),rim)
			im.fill_rect(Rect2i(x+off-3,y+10,w+6,43),rim)
			im.fill_rect(Rect2i(x+off,y+12,w,39),glass)
			im.fill_rect(Rect2i(x+off,y+12,w,6),glass.darkened(.32))
			im.fill_rect(Rect2i(x+31,y+12,2,39),rim)
			im.fill_rect(Rect2i(x+off,y+22,w,2),rim)
			im.fill_rect(Rect2i(x+off-4,y+52,w+8,4),tone.darkened(.3))
			if style==1 or (style==3 and i%2==0):
				im.fill_rect(Rect2i(x+4,y+39,56,3),Color("35444b"))
				for a in 10: im.fill_rect(Rect2i(x+5+a*6,y+42,1,11),Color("35444b"))
				im.fill_rect(Rect2i(x+3,y+53,58,5),rim)
	im.generate_mipmaps()
	var m=paint("ffffff",.72)
	m.albedo_texture=ImageTexture.create_from_image(im)
	m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.uv1_triplanar=true
	m.uv1_world_triplanar=true
	m.uv1_scale=Vector3.ONE/16.0
	return m

func tree(p):
	var h=rng.randf_range(4.5,8)
	var tint=Color(["54753e","719143","396844","899c46","427457","939e45"][rng.randi_range(0,5)])
	add("pole",p+Vector3.UP*h*.36,Vector3(.32,h*.72,.32),Color("554132"))
	add("leaf",p+Vector3.UP*h*.9,Vector3(h*.75,h,h*.73),tint,rng.randf()*6)
	add("leaf",p+Vector3(h*.22,h*.74,.5),Vector3(h*.58,h*.62,h*.6),tint.lightened(.07))

func square(x,z):
	rng.seed=1848+(x+7)*100+z
	var p=Vector3(x*100+50,0,z*100+50)
	var cell=Vector2i(x,z)
	var park=PARKS.has(cell) or SITES.has(cell)
	add("flat",p+Vector3.UP*.045,Vector3(79,.12,79),Color("d4ccb9"))
	add("flat",p+Vector3.UP*.11,Vector3(72,.07,72),Color("8da556") if park else Color("878684"))
	if SITES.has(cell):
		var id=SITES.find(cell)
		var site=Landmarks.make(id)
		sector.add_child(site)
		site.position=p+Vector3.UP*.16
		add("flat",p+Vector3.UP*.15,Vector3(69,.04,66),Color("dcd2bf"))
	elif park:
		for i in 23: tree(p+Vector3(rng.randf_range(-32,32),.15,rng.randf_range(-32,32)))
		add("flat",p+Vector3.UP*.16,Vector3(5,.05,72),Color("e9cfaa"))
		add("flat",p+Vector3.UP*.16,Vector3(72,.05,5),Color("e9cfaa"))
	else:
		for a in [-1,1]:
			for b in [-1,1]:
				var pos=p+Vector3(a*17,0,b*17)
				var h=4.0*rng.randi_range(3,7 if z<2 else 5)
				var t=rng.randi_range(0,7)
				if x>2 and rng.randf()<.26:
					h=4.*rng.randi_range(9,18)
					t=6
				var shade=Color.WHITE.darkened(rng.randf_range(.0,.11))
				add(t,pos+Vector3.UP*(h/2),Vector3(33,h,33),shade)
				add("box",pos+Vector3.UP*(h+.2),Vector3(34,.52,34),Color("efe3c9"))
				add("box",pos+Vector3.UP*(h+1.23),Vector3(31,1.8,31),Color(["76574a","ac674a","5c6065","815039"][t%4]))
				add("glass",pos+Vector3.UP*2,Vector3(33.3,4,33.3),Color("3c5059"))
				add("detail",pos+Vector3.UP*4,Vector3(34,.4,34),Color("e5cfaf"))
				add("detail",pos+Vector3.UP*(h+2.7),Vector3(5,2,7),Color("b1aca1"))
	for a in 4:
		if not park:
			var face=Basis(Vector3.UP,a*PI/2)
			for unit in [-1,1]:
				var at=p+face*Vector3(33.9,0,unit*17)
				var awning=Color(["96382c","20534e","c28230","30405a","8c4135"][absi(x+3*z+a+unit)%5])
				add("detail",at+Vector3.UP*3.4,Vector3(1.7,.34,15),awning,a*PI/2)
				for offset in [-14,0,14]:
					add("detail",at+face*Vector3(-.2,2,offset),Vector3(.58,4.1,.7),Color("cec4ac"),a*PI/2)
				for floor_id in [1,2]:
					add("detail",at+Vector3.UP*(4*floor_id+.6),Vector3(1.4,.25,7),Color("d9cdb7"),a*PI/2)
					add("detail",at+face*Vector3(.6,4*floor_id+1.15,0),Vector3(.14,.86,7),Color("435862"),a*PI/2)
		var dir=Basis(Vector3.UP,a*PI/2)
		for j in 3:
			var base=p+dir*Vector3(37.4,.15,j*23-23)
			if j==1:
				add("pole",base+Vector3.UP*3.5,Vector3(.16,7,.16),Color("374754"))
				add("pole",base+Vector3.UP*7+dir*Vector3.RIGHT,Vector3(2.4,.18,.27),Color("374754"),a*PI/2)
				add("pole",base+Vector3.UP*6.86+dir*Vector3.RIGHT*2,Vector3(1,.17,.48),Color("ffefb5"),a*PI/2)
			else: tree(base)
		for j in 7:
			add("line",p+dir*Vector3(40,.021,j*10-30),Vector3(.14,.02,6),Color("eee6cd"),a*PI/2)
	# Lane markings and crossings belong to the south and east sides only.
	for a in [0,1]:
		var dir=Basis(Vector3.UP,a*PI/2)
		var v=p+dir*Vector3(50,.023,0)
		for j in 8: add("line",v+dir*Vector3(0,0,j*9-32),Vector3(.18,.02,4),Color("fcf4da"),a*PI/2)
		for j in 10: add("line",v+dir*Vector3(j*1.9-8.55,0,36),Vector3(1,.02,3.8),Color("f9f4e3"),a*PI/2)

var sectors={}
var focus=Vector2i(99,99)
var sector:Node3D
func stream(center:Vector3):
	var key=Vector2i(floori(center.x/200),floori(center.z/200))
	if key==focus: return
	focus=key
	for old in sectors.keys():
		if (old-key).length_squared()>13:
			sectors[old].queue_free()
			sectors.erase(old)
	for a in range(-2,3):
		for b in range(-2,3):
			var id=key+Vector2i(a,b)
			if sectors.has(id): continue
			sector=Node3D.new()
			sectors[id]=sector
			add_child(sector)
			for x in range(maxi(-7,id.x*2),mini(7,id.x*2+2)):
				for z in range(maxi(-7,id.y*2),mini(7,id.y*2+2)): square(x,z)
			flush()

func _ready():
	rng.seed=1848
	shapes.box=BoxMesh.new()
	var sphere=SphereMesh.new()
	sphere.radial_segments=7
	sphere.rings=3
	sphere.height=1
	shapes.leaf=sphere
	mats.glass=ShaderMaterial.new()
	mats.glass.shader=preload("res://glass.gdshader")
	mats.box=paint("ffffff")
	mats.box.vertex_color_use_as_albedo=true
	var palette=["dec19e","e3d8ba","bcafa0","f0d7b8","dcab8e","ccb699","658293","c2c7bf"]
	for i in 8: mats[i]=facade(Color(palette[i]),i%4)
	var asphalt=MeshInstance3D.new()
	var plane=PlaneMesh.new()
	plane.size=Vector2(1700,1700)
	asphalt.mesh=plane
	var shader=ShaderMaterial.new()
	shader.shader=preload("res://street.gdshader")
	var grit=Image.create(256,256,false,Image.FORMAT_L8)
	for y in 256:
		for x in 256:
			var v=rng.randf()
			grit.set_pixel(x,y,Color(v,v,v))
	grit.generate_mipmaps()
	shader.set_shader_parameter("grit",ImageTexture.create_from_image(grit))
	asphalt.material_override=shader
	add_child(asphalt)
	stream(Vector3(4,0,46))

