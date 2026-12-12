extends RefCounted
## Shared mesh and material constructors for the original set and characters.

static var balls: Dictionary = {}
static var boxes: Dictionary = {}


static func solid(hex: String, roughness: float = 0.63, metallic: float = 0.0) -> StandardMaterial3D:
	var surface := StandardMaterial3D.new()
	surface.albedo_color = Color(hex)
	surface.roughness = roughness
	surface.metallic = metallic
	return surface


static func lit(hex: String, strength: float = 1.0) -> StandardMaterial3D:
	var surface := solid(hex)
	surface.emission_enabled = true
	surface.emission = Color(hex)
	surface.emission_energy_multiplier = strength
	return surface


static func shader_surface(program: Shader) -> ShaderMaterial:
	var surface := ShaderMaterial.new()
	surface.shader = program
	return surface


static func mesh(parent: Node3D, shape: Mesh, surface: Material, location: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = shape
	part.material_override = surface
	part.position = location
	parent.add_child(part)
	return part


static func box(parent: Node3D, dimensions: Vector3, location: Vector3, surface: Material) -> MeshInstance3D:
	if not boxes.has(dimensions):
		var shape := BoxMesh.new()
		shape.size = dimensions
		boxes[dimensions] = shape
	return mesh(parent, boxes[dimensions], surface, location)


static func sphere(parent: Node3D, radii: Vector3, location: Vector3, surface: Material,
		detail: int = 24) -> MeshInstance3D:
	var radius:=radii[radii.max_axis_index()]
	if radius<.056:
		detail=mini(detail,10)
	elif radius<.136:
		detail=mini(detail,16)
	if OS.has_feature("web"):
		detail=clampi(detail*2/3,8,30)
	if not balls.has(detail):
		var shape := SphereMesh.new()
		shape.radius = 1.0
		shape.height = 2.0
		shape.radial_segments = detail
		shape.rings = maxi(4, detail / 2)
		balls[detail] = shape
	var part := mesh(parent, balls[detail], surface, location)
	part.scale = radii
	return part


static func cylinder(parent: Node3D, bottom: float, top: float, height: float,
		location: Vector3, surface: Material, sides: int = 24) -> MeshInstance3D:
	if OS.has_feature("web"):
		sides=mini(12,sides)
	var shape := CylinderMesh.new()
	shape.bottom_radius = bottom
	shape.top_radius = top
	shape.height = height
	shape.radial_segments = sides
	shape.rings = 0
	return mesh(parent, shape, surface, location)


static func bar(parent: Node3D, start: Vector3, end: Vector3, radius: float,
		surface: Material, sides: int = 12) -> MeshInstance3D:
	var part := cylinder(parent, radius, radius, start.distance_to(end),
		(start + end) * 0.5, surface, sides)
	var direction := (end - start).normalized()
	var axis := Vector3.UP.cross(direction)
	if axis.length_squared() > 0.000001:
		part.rotation = Basis(axis.normalized(), acos(clampf(direction.y, -1.0, 1.0))).get_euler()
	return part


static func ring(parent: Node3D, major: float, minor: float, location: Vector3,
		surface: Material) -> MeshInstance3D:
	var shape := TorusMesh.new()
	shape.inner_radius = major - minor
	shape.outer_radius = major + minor
	shape.rings = 14 if OS.has_feature("web") or major<.086 else 24
	shape.ring_segments = 5 if OS.has_feature("web") or minor<.015 else 8
	return mesh(parent, shape, surface, location)


static func group(parent: Node3D, tag: String, location: Vector3 = Vector3.ZERO) -> Node3D:
	var item := Node3D.new()
	item.name = tag
	item.position = location
	parent.add_child(item)
	return item


static func static_floor(parent: Node3D, dimensions: Vector3, location: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = location
	var material := PhysicsMaterial.new()
	material.friction = 0.52
	body.physics_material_override = material
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collider.shape = shape
	body.add_child(collider)
	parent.add_child(body)


static func profile(parent: Node3D, contour: Array[Vector2], location: Vector3,
		surface: Material, sides: int = 36) -> MeshInstance3D:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in range(contour.size()):
		for side in range(sides):
			var angle := float(side) * TAU / float(sides)
			var point := contour[row]
			tool.set_uv(Vector2(float(side) / sides, float(row) / contour.size()))
			tool.add_vertex(Vector3(point.y * cos(angle), point.x, point.y * sin(angle)))
	for row in range(contour.size() - 1):
		for side in range(sides):
			var a := row * sides + side
			var b := row * sides + (side + 1) % sides
			var c := a + sides
			var d := b + sides
			tool.add_index(a)
			tool.add_index(b)
			tool.add_index(c)
			tool.add_index(c)
			tool.add_index(b)
			tool.add_index(d)
	tool.generate_normals()
	return mesh(parent, tool.commit(), surface, location)



static func fabric(hex:String,pile:float=0.,pattern:bool=false,
		repeats:float=14.,trim:String="ffd780",rough:float=.79) -> ShaderMaterial:
	var mat:=shader_surface(preload("res://assets/shaders/fabric.gdshader"))
	mat.set_shader_parameter("dye",Color(hex))
	var swatch:=3
	if hex in ["971125","d71b2c","781126"]:
		swatch=0
	elif hex in ["fbe3b7","fff3db","fff1d9","efc892"]:
		swatch=1
	elif hex in ["381e20","69352d"]:
		swatch=2
	mat.set_shader_parameter("swatch",swatch)
	mat.set_shader_parameter("atlas",preload("res://assets/textiles.png"))
	mat.set_shader_parameter("trim",Color(trim))
	mat.set_shader_parameter("stripe",1.0 if pattern else 0.)
	mat.set_shader_parameter("pile",pile)
	mat.set_shader_parameter("repeat",repeats)
	mat.set_shader_parameter("sheen",rough)
	return mat


# Loft a varying elliptical profile along a Catmull-Rom path. Each knot carries
# a center and radius. Transport the cross-section frame to follow sharp folds.
static func loft(parent:Node3D,knots:Array,material:Material,depth:float=1.,
		flutes:float=0.,sides:int=28,steps:int=4,twist:float=.0) -> MeshInstance3D:
	if OS.has_feature("web"):
		steps=maxi(2,roundi(steps*.51))
		sides=clampi(roundi(sides*.63),7,46)
	elif sides<=20:
		steps=mini(steps,2)
	elif sides<54:
		steps=mini(steps,3)
	var samples:Array[Vector4]=[]
	for n in range(knots.size()-1):
		var a:Vector4=knots[maxi(0,n-1)]
		var b:Vector4=knots[n]
		var c:Vector4=knots[n+1]
		var d:Vector4=knots[mini(knots.size()-1,n+2)]
		for j in range(steps):
			var t:=float(j)/steps
			samples.append(b+.5*t*((c-a)+t*((2.*a-5.*b+4.*c-d)+t*(3.*(b-c)+d-a))))
	samples.append(knots.back())
	var tool:=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tangent:=Vector3.RIGHT
	for i in range(samples.size()):
		var v:=float(i)/(samples.size()-1)
		var c:=samples[i]
		var center:=Vector3(c.x,c.y,c.z)
		var dir:=samples[mini(i+1,samples.size()-1)]-samples[maxi(0,i-1)]
		var axis:=Vector3(dir.x,dir.y,dir.z).normalized()
		if absf(tangent.dot(axis))>.999:
			tangent=Vector3.FORWARD
		tangent=(tangent-axis*tangent.dot(axis)).normalized()
		var cross:=tangent.cross(axis).normalized()
		for j in range(sides+1):
			var u:=float(j)/sides
			var a:=u*TAU+twist*v
			var fold:=sin(a*7.+v*4.)*.53+sin(11.*a-5.*v)*.27+.29*cos(5.*a+1.8*sin(9.*v))
			var radius:=maxf(.0001,c.w)*(1.+flutes*fold)
			var at:=center+radius*(cos(a)*tangent+sin(a)*cross*depth)
			tool.set_uv(Vector2(u,v))
			tool.add_vertex(at)
			if j<sides and i<samples.size()-1:
				var k:=i*(sides+1)+j
				for idx in [k,k+1,k+sides+1,k+sides+1,k+1,k+sides+2]:
					tool.add_index(idx)
	tool.generate_normals()
	return mesh(parent,tool.commit(),material,Vector3.ZERO)



# Keep independent pivots for every animated body part. Combine the fixed
# children sharing a material once, so the renderer can submit them together.
static func bake(anchor:Node3D, pivots:Array) -> void:
	var buckets:={}
	_collect(anchor,Transform3D.IDENTITY,pivots,buckets)
	for key in buckets:
		var group:Array=buckets[key]
		if group.size()<2:
			continue
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for pair in group:
			var part:MeshInstance3D=pair[0]
			st.append_from(part.mesh,0,pair[1])
		var baked:=mesh(anchor,st.commit(),key[0],Vector3.ZERO)
		baked.name="Combined"
		baked.cast_shadow=key[1]
		for pair in group:
			pair[0].free()


static func _collect(node:Node3D,relative:Transform3D,pivots:Array,buckets:Dictionary)->void:
	for child in node.get_children():
		if not child is Node3D or child in pivots or not child.visible:
			continue
		var xf:Transform3D=relative*child.transform
		if child is MeshInstance3D and child.material_override and child.mesh:
			if child.mesh.get_surface_count()!=1 or xf.basis.determinant()<0.:
				continue
			var size:Vector3=(xf*child.get_aabb()).size
			# Pinholes, ornament studs and narrow wires don't need shadow maps.
			if size.length_squared()<.017 or size[size.min_axis_index()]<.012 or (child.material_override is StandardMaterial3D and child.material_override.emission_enabled):
				child.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var key:=[child.material_override,child.cast_shadow,child.mesh is PrimitiveMesh]
			if not buckets.has(key):
				buckets[key]=[]
			buckets[key].append([child,xf])
		else:
			_collect(child,xf,pivots,buckets)

