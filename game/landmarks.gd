extends RefCounted

# Bucuresti Drive - procedurally modelled Bucharest landmarks (geometric primitives, meters).
# No external assets. Extends RefCounted; static make(kind) returns a Node3D at origin y=0 facing +Z.

const KIND_PARLIAMENT = 0   # Palace of Parliament   (max 76 x 60 m)
const KIND_ATHENAEUM = 1    # Romanian Athenaeum     (max 50 x 50 m)
const KIND_ARCUL = 2        # Arcul de Triumf        (max 26 x 14 m)

const COLOR_IVORY = Color(0.97, 0.95, 0.90)
const COLOR_STONE = Color(0.86, 0.83, 0.79)
const COLOR_GOLD  = Color(1.00, 0.82, 0.28)
const COLOR_ROOF  = Color(0.70, 0.60, 0.50)
const COLOR_FLAG_BLUE  = Color(0.00, 0.28, 0.70)
const COLOR_FLAG_YELLOW= Color(1.00, 0.80, 0.00)
const COLOR_FLAG_RED   = Color(0.80, 0.02, 0.10)

# -----------------------------------------------------------------------------------
# Material / mesh factories
# -----------------------------------------------------------------------------------

static func _mat(color: Color) -> StandardMaterial3D:
	var m = StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = 0.0
	m.roughness = 0.7
	return m

static func _box(wx: float, wy: float, wz: float) -> Mesh:
	var m = BoxMesh.new()
	m.size = Vector3(wx, wy, wz)
	return m

static func _cyl(r: float, h: float) -> Mesh:
	var m = CylinderMesh.new()
	m.top_radius = r
	m.bottom_radius = r
	m.radial_segments=24
	m.height = h
	return m

static func _sph(r: float) -> Mesh:
	var m = SphereMesh.new()
	m.radius = r
	m.height=2*r
	return m

static func _cap(r: float, h: float) -> Mesh:
	var m = CapsuleMesh.new()
	m.radius = r
	m.height = h
	return m

# Append one instanced transform (origin at object center, meters).
static func _xform(out: Array[Transform3D], x: float, y: float, z: float,
                   _sx: float = 1.0,_sy:float=1.0,_sz:float=1.0,ry_deg: float=0.0):
	var basis = Basis()
	if ry_deg != 0.0:
		basis = Basis(Vector3.UP, deg_to_rad(ry_deg))
	out.append(Transform3D(basis,Vector3(x,y,z)))

# Batch repeated primitives into one MultiMeshInstance3D per mesh/material.
static func _batch(mesh: Mesh, material: StandardMaterial3D, transforms: Array, root: Node3D):
	if transforms.size() == 0:
		return
	var mm = MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = transforms.size()
	for i in transforms.size():
		mm.set_instance_transform(i, transforms[i])
	var inst = MultiMeshInstance3D.new()
	inst.multimesh = mm
	inst.material_override = material
	root.add_child(inst)

static func _parliament() -> Node3D:
	var root = Node3D.new()

	# Terraced mass: each tier narrower than the one below, ivory stone.
	var tiers = [
		[76.0, 10.0, 60.0, 0.0],   # base  (max width 76 m, depth 60 m)
		[70.0, 12.0, 54.0, 10.0],
		[64.0, 14.0, 48.0, 22.0],
		[58.0, 16.0, 42.0, 34.0],
		[50.0, 18.0, 34.0, 50.0],  # top mass
	]
	# Terraced ivory mass: each tier is a unique size, so each gets its own single-instance batch.
	for t in tiers:
		var tf = [Transform3D(Basis(), Vector3(0.0, t[3] + t[1] * 0.5, 0.0))]
		_batch(_box(t[0], t[1], t[2]), _mat(COLOR_IVORY), tf, root)

	var panes=[]
	for tier in tiers:
		var count=int(tier[0]/4)
		for side in [-1,1]:
			for row in int(tier[1]/4):
				for i in count:
					panes.append(Transform3D(Basis(),Vector3((i-(count-1)*.5)*4,tier[3]+2+row*4,side*(tier[2]/2+.04))))
			if side==1: _batch(_box(tier[0]+.5,.7,tier[2]+.5),_mat(COLOR_STONE),[Transform3D(Basis(),Vector3(0,tier[3]+tier[1]-.35,0))],root)
	_batch(_box(1.7,2.4,.15),_mat(Color("395469")),panes,root)
	for c in 3:
		_batch(_box(1.8,3,.12),_mat([COLOR_FLAG_BLUE,COLOR_FLAG_YELLOW,COLOR_FLAG_RED][c]),[Transform3D(Basis(),Vector3(1+c*1.8,73,0))],root)
	_batch(_cyl(.13,8),_mat(COLOR_GOLD),[Transform3D(Basis(),Vector3(0,72,0))],root)
	root.scale.y=.68
	return root

# -----------------------------------------------------------------------------------
# kind 1 - Romanian Athenaeum (drum, dome, pediment, columns, max 50 x 50 m)
# -----------------------------------------------------------------------------------

static func _athenaeum() -> Node3D:
	var root = Node3D.new()

	# Drum (circular colonnaded hall), diameter 44 m, height 20 m.
	var drum_r = 22.0
	var drum_h = 20.0
	var drum_t = [Transform3D(Basis(), Vector3(0.0, drum_h * 0.5, 0.0))]
	_batch(_cyl(drum_r, drum_h), _mat(COLOR_IVORY), drum_t, root)

	# Entablature band atop drum.
	var band_t = [Transform3D(Basis(), Vector3(0.0, drum_h + 2.0, 0.0))]
	_batch(_box(24.0, 4.0, 24.0), _mat(COLOR_STONE), band_t, root)

	# Dome: flattened sphere sitting on the drum (top at ~ drum_h + 16 m).
	var dome_r = 16.0
	var dome_t = [Transform3D(Basis(), Vector3(0.0, drum_h, 0.0))]
	_batch(_sph(dome_r), _mat(Color("547a78")), dome_t, root)
	# Oculus / crown ring at dome apex.
	var crown_t = [Transform3D(Basis(), Vector3(0.0, drum_h + 16.0, 0.0))]
	_batch(_cyl(3.0, 0.6), _mat(COLOR_GOLD), crown_t, root)

	# Pediment at the front (+Z face).
	var ped_t = [Transform3D(Basis(), Vector3(0.0, drum_h, 22.0 + 1.0))]
	_batch(_box(34.0, 3.0, 4.0), _mat(COLOR_STONE), ped_t, root)

	# Columns encircling the drum.
	var col_count = 16
	var col_r_orbit = 22.0
	var col_r = 0.85
	var col_h = 18.0
	var col_tforms: Array[Transform3D] = []
	for i in range(col_count):
		var a = 2.0 * PI * i / col_count
		var x = cos(a) * col_r_orbit
		var z = sin(a) * col_r_orbit
		_xform(col_tforms, x, drum_h * 0.5 - 1.0, z, col_r, col_h, col_r)
	_batch(_cyl(col_r, col_h), _mat(COLOR_STONE), col_tforms, root)

	# Front portico columns (extra grandeur on the +Z facade).
	var portico_tforms: Array[Transform3D] = []
	var px = -14.0
	while px <= 14.0:
		_xform(portico_tforms, px, drum_h * 0.5 - 1.0, 24.5, col_r, col_h, col_r)
		px += 7.0
	_batch(_cyl(col_r, col_h), _mat(COLOR_STONE), portico_tforms, root)

	return root

# -----------------------------------------------------------------------------------
# kind 2 - Arcul de Triumf (span arch opening and cornices, max 26 x 14 m)
# -----------------------------------------------------------------------------------

static func _arcul() -> Node3D:
	var root = Node3D.new()

	var span = 26.0          # max width
	var height = 14.0        # max height
	var depth = 5.0
	var pillar_w = 3.0
	var pillar_h = 14.0
	var pillar_d = 4.0
	var opening = 14.0       # clear arch opening between pillars
	var cornice_h = 1.6

	# Outer width check: 2 pillars + gap.
	var half_span = span * 0.5
	var inner_x = opening * 0.5
	var pillar_x = inner_x + pillar_w * 0.5   # centre of each pillar

	# Two main pillars.
	var pillar_tforms: Array[Transform3D] = []
	_xform(pillar_tforms, -pillar_x, pillar_h * 0.5, 0.0, pillar_w, pillar_h, pillar_d)
	_xform(pillar_tforms, pillar_x, pillar_h * 0.5, 0.0, pillar_w, pillar_h, pillar_d)
	_batch(_box(pillar_w, pillar_h, pillar_d), _mat(COLOR_IVORY), pillar_tforms, root)

	# Arch opening: reveal / archivolt around the void (two side reveals + soffit).
	var reveal_w = 0.7
	var reveal_tforms: Array[Transform3D] = []
	_xform(reveal_tforms, -inner_x - reveal_w * 0.5, pillar_h * 0.5, 0.0, reveal_w, pillar_h, pillar_d + 0.5)
	_xform(reveal_tforms, inner_x + reveal_w * 0.5, pillar_h * 0.5, 0.0, reveal_w, pillar_h, pillar_d + 0.5)
	_batch(_box(reveal_w, pillar_h, pillar_d + 0.5), _mat(COLOR_STONE), reveal_tforms, root)

	# Lintel / cornice spanning across the top of the opening.
	var lintel_w = opening + reveal_w * 2.0 + 2.0
	var lintel_t = [Transform3D(Basis(), Vector3(0.0, pillar_h - cornice_h * 0.5, 0.0))]
	_batch(_box(lintel_w, cornice_h, pillar_d + 1.0), _mat(COLOR_STONE), lintel_t, root)

	_batch(_box(26,5,12),_mat(COLOR_IVORY),[Transform3D(Basis(),Vector3(0,pillar_h+2.5,0))],root)
	for band_y in [pillar_h,pillar_h+5]:
		_batch(_box(26.5,.65,13),_mat(COLOR_STONE),[Transform3D(Basis(),Vector3(0,band_y,0))],root)
	for i in 12:
		var a=(i+.5)*PI/12
		var b=Basis(Vector3.BACK,a)
		_batch(_box(2,1.4,10),_mat(COLOR_STONE),[Transform3D(b,Vector3(cos(a)*inner_x,pillar_h-6+sin(a)*inner_x,0))],root)
	return root

# -----------------------------------------------------------------------------------
# Entry point
# -----------------------------------------------------------------------------------

static func make(kind: int) -> Node3D:
	match kind:
		KIND_PARLIAMENT: return _parliament()
		KIND_ATHENAEUM: return _athenaeum()
		KIND_ARCUL: return _arcul()
		_: return Node3D.new()

