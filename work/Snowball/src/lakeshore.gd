extends Node3D
const S=preload("res://src/sculpt.gd")
const LAKE=preload("res://assets/superior.png")
var bank:=S.shader_surface(preload("res://assets/shaders/drifts.gdshader"))
var sky: ShaderMaterial
var frost:=S.solid("adcefd",.915)
var shadow:=S.solid("253860",.81)
var wire:=S.solid("24324a",.83)
var wood:=S.solid("603429",.72)
var gild:=S.solid("f3ae53",.36,.49)
var light:=S.lit("ffce78",2.5)
var copper:=S.solid("9d5e2b",.352,.58)
var mint:=S.lit("00cebd",1.41)
var plum:=S.lit("ff243a",1.8)
var rng:=RandomNumberGenerator.new()
var dust: MultiMeshInstance3D
var snow_shader:=S.shader_surface(preload("res://assets/shaders/flakes.gdshader"))
var ice:=S.shader_surface(preload("res://assets/shaders/ice.gdshader"))
var camera: Camera3D
var ride:=preload("res://src/riot.gd").new()
var canvas: CanvasLayer
var sun:DirectionalLight3D
var highlights:Array[OmniLight3D]=[]


func build(parent: Node) -> void:
	name="Keweenaw"
	parent.add_child(self)
	rng.seed=587
	camera=Camera3D.new()
	add_child(camera)
	camera.current=true
	camera.near=.065
	camera.far=90
	var world:=WorldEnvironment.new()
	var environment:=Environment.new()
	environment.background_mode=Environment.BG_CANVAS
	environment.background_canvas_max_layer=-1
	environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color=Color("96adf4")
	environment.ambient_light_energy=.32
	environment.ssao_enabled=RenderingServer.get_current_rendering_method()=="forward_plus"
	environment.ssao_radius=.486
	environment.ssao_intensity=3.3
	environment.ssao_detail=1.5
	environment.ssao_light_affect=.625
	environment.ssr_enabled=RenderingServer.get_current_rendering_method()=="forward_plus"
	environment.ssr_max_steps=72
	environment.ssr_depth_tolerance=.21
	environment.tonemap_mode=Environment.TONE_MAPPER_ACES
	environment.tonemap_exposure=.92
	environment.tonemap_white=5.3
	environment.glow_enabled=not OS.has_feature("web")
	environment.glow_intensity=.47
	environment.glow_strength=1.1
	environment.glow_bloom=.025
	environment.glow_hdr_threshold=1.52
	world.environment=environment
	add_child(world)
	canvas=CanvasLayer.new()
	canvas.layer=-10
	parent.add_child(canvas)
	var view:=ColorRect.new()
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sky=S.shader_surface(preload("res://assets/shaders/sky.gdshader"))
	sky.set_shader_parameter("lake",LAKE)
	view.material=sky
	view.mouse_filter=Control.MOUSE_FILTER_IGNORE
	canvas.add_child(view)
	var key:=DirectionalLight3D.new()
	key.light_color=Color("ffe8ce")
	key.light_energy=.84
	key.rotation_degrees=Vector3(-48,-32,0)
	key.light_specular=.36
	sun=key
	key.shadow_enabled=true
	key.shadow_bias=.025
	key.shadow_normal_bias=.44
	key.directional_shadow_max_distance=25
	key.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL if OS.has_feature("web") else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	key.shadow_opacity=.73
	key.shadow_blur=1.45
	add_child(key)
	var fill:=DirectionalLight3D.new()
	fill.light_energy=1.01
	fill.light_color=Color("74b2ff")
	fill.rotation_degrees=Vector3(-36,138,0)
	fill.light_specular=.06
	add_child(fill)
	make_ice()
	banks()
	sled()
	snow()


func glow_at(point: Vector3, tint: Color, strength: float, distance: float) -> void:
	var bulb:=OmniLight3D.new()
	bulb.position=point
	bulb.light_color=tint
	bulb.light_energy=strength*.87
	bulb.light_specular=.32
	bulb.omni_range=distance
	bulb.omni_attenuation=1.56
	add_child(bulb)
	highlights.append(bulb)


func make_ice() -> void:
	ice.set_shader_parameter("lake",LAKE)
	S.box(self,Vector3(3.78,.17,16),Vector3(0,-.085,-1.8),ice)
	S.box(self,Vector3(4.85,.28,16.5),Vector3(0,-.328,-1.8),shadow)
	var finish:=S.solid("9fd7ef")
	var mark:=S.solid("365284")
	for side in [-1,1]:
		S.box(self,Vector3(.377,.065,16),Vector3(2.082*side,-.183,-1.8),mark)
		S.box(self,Vector3(.144,.297,16),Vector3(2.32*side,-.102,-1.8),wood)
		S.box(self,Vector3(.149,.024,16),Vector3(2.32*side,.055,-1.8),gild)
		S.box(self,Vector3(.042,.018,16),Vector3(2.287*side,.069,-1.8),light)
		for i in range(24):
			var z:=4.5-i*.62
			S.sphere(self, Vector3(.092,.066,.162),Vector3(2.34*side,.084,z),frost,12)
			S.sphere(self, Vector3.ONE*.04,Vector3(2.311*side,.101,z+.273),[mint,light,plum][i%3],12)
	for index in range(-3,4):
		var x:=index*.398
		var z:=-1.144+absf(index)*.177
		for side in [-1,1]:
			var inlay:=S.box(self,Vector3(.033,.004,.151),Vector3(x+.033*side,.002,z),finish)
			inlay.rotation.y=side*.416
		S.cylinder(self,.022,.022,.004,Vector3(x,.003,1.173),finish,16)
	for n in range(8):
		var ray:=S.group(self,"Star",Vector3(0,.002,-3.28))
		ray.rotation.y=n*TAU/8.
		S.box(ray,Vector3(.021,.002,.649),Vector3(0,0,.324),mark)
		for side in [-1,1]:
			S.box(ray,Vector3(.018,.002,.233),Vector3(.078*side,0,.445),mark).rotation.y=-.76*side


func snowfield(side:float) -> void:
	var tool:=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Vary the crest, hollows and wind-scoured hollows along the outer boards.
	const ROWS=113
	const COLS=42
	for i in range(ROWS):
		var z:float=-10.8+i*.156
		for j in range(COLS):
			var u:float=float(j)/(COLS-1)
			var x:float=2.296+u*8.39
			var y:float=-.28+.06*cos(x*4.47-z*1.35)+.06*sin(x*1.4-z*1.795)
			y+=.397*exp(-pow((x-2.818+.089*sin(z*2.36))/.448,2.))
			y+=.153*sin(z*1.4+x*1.113)*cos(x*1.73+.56*z)
			y+=.557*smoothstep(4.91,7.98,x)+.21*cos(z*.8)*u
			y-=.14*smoothstep(7.84,8.91,x)
			y-=.288*(1.-smoothstep(-10.91,-7.11,z))
			if side<0.:
				y=lerpf(y,-.209,(1.-smoothstep(1.23,1.98,absf(z+3.83)))*smoothstep(2.83,3.4,x)*(1.-smoothstep(5.45,6.05,x)))
			tool.add_vertex(Vector3(x*side,y,z))
			if i<ROWS-1 and j<COLS-1:
				var k:=i*COLS+j
				var indices:=[k,k+1,k+COLS,k+1,k+COLS+1,k+COLS]
				if side<0.:
					indices.reverse()
				for slot in indices:
					tool.add_index(slot)
	tool.generate_normals()
	S.mesh(self,tool.commit(),bank,Vector3.ZERO)


func banks() -> void:
	for side in [-1,1]:
		snowfield(side)
		for j in range(4):
			var z:=2.12-j*4.06
			var x:float=side*2.66
			S.cylinder(self,.093,.084,.91,Vector3(x,.26,z),wood,16)
			S.cylinder(self,.122,.124,.056,Vector3(x,.682,z),copper)
			for ry in [.278,.315,.607]:
				S.ring(self,.093,.009,Vector3(x,ry,z),copper)
			S.cylinder(self,.084,.084,.23,Vector3(x,.82,z),light,10)
			S.cylinder(self,.159,.04,.127,Vector3(x,.978,z),shadow,8)
			S.cylinder(self,.154,.004,.142,Vector3(x,1.001,z),frost,8)
			for a in range(4):
				S.cylinder(self,.011,.011,.24,Vector3(x+cos(a*PI/2)*.084,.82,z+sin(a*PI/2)*.084),wire,8)
			glow_at(Vector3(x,.763,z),Color("ff963c"),2.3,3.2)
			if j<3:
				var prior:=Vector3(x,.589,z)
				for k in range(1,17):
					var point:=Vector3(x,.59-.253*sin(k*PI/16),z-4.06*k/16.)
					S.bar(self,prior,point,.012,wire,7)
					if k%2==1:
						S.sphere(self,Vector3(.041,.068,.042),point-Vector3.UP*.035,[plum,light,mint][k%3],12)
					prior=point
	for i in range(14):
		var x:=(i-6.5)*.41
		S.sphere(self,Vector3(.76,.138+.06*cos(i),.43),Vector3(x,-.124,-9.69),bank,19)
	glow_at(Vector3(.3,2.29,-5.43),Color("ffd29e"),1.13,4.34)
	glow_at(Vector3(-1.28,2.01,3.64),Color("ffb354"),1.16,3.4)


func sled() -> void:
	ride.build(self)
	glow_at(Vector3(-4.12,1.41,-2.221),Color("daeaff"),1.26,3.83)


func snow() -> void:
	dust=MultiMeshInstance3D.new()
	var swarm:=MultiMesh.new()
	swarm.transform_format=MultiMesh.TRANSFORM_3D
	var crystal:=SphereMesh.new()
	crystal.radius=.013
	crystal.height=.026
	crystal.radial_segments=5
	crystal.rings=2
	crystal.material=snow_shader
	swarm.use_custom_data=true
	swarm.mesh=crystal
	swarm.instance_count=280 if OS.has_feature("web") else 590
	for i in range(swarm.instance_count):
		var p:=Vector3(rng.randf_range(-9,9),rng.randf_range(-.1,6.4),rng.randf_range(-11.,4.3))
		var size:=.45+.15*(i%6)
		swarm.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*size),Vector3(p.x,0.,p.z)))
		swarm.set_instance_custom_data(i,Color(p.y,0.,0.,1./size))
	swarm.custom_aabb=AABB(Vector3(-10,-1,-12),Vector3(20,9,18))
	dust.multimesh=swarm
	dust.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dust)


func drift(t: float, horizon: float) -> void:
	sky.set_shader_parameter("horizon",horizon)
	snow_shader.set_shader_parameter("seconds",t)

func tablet_preset(fast:bool)->void:
	# The ice already has contact shadows under the ball and every snowman.
	# Retain those, the emission and the two main lights on low-power devices.
	sun.shadow_enabled=not fast
	dust.multimesh.visible_instance_count=92 if fast else -1
	for lamp in highlights:
		lamp.visible=not fast or absf(lamp.position.x)<1.5
	ride.beam.visible=not fast
