extends Node3D
const S=preload("res://src/sculpt.gd")
const Rink=preload("res://src/rink.gd")
var shadows:Array[MeshInstance3D]=[]
var guide:Node3D
var beads:Array[Node3D]=[]
var target:Node3D
var puff:MultiMesh
var particles:Array[Dictionary]=[]
var colors:Array[Color]=[Color("fffefd"),Color("ffd169"),Color("62ffdf"),Color("ff4a61")]


func build(parent: Node3D) -> void:
	parent.add_child(self)
	var shade:=S.shader_surface(preload("res://assets/shaders/contact.gdshader"))
	var disk:=PlaneMesh.new()
	disk.size=Vector2(1.,1.)
	for i in range(11):
		var shadow:=S.mesh(self,disk,shade,Vector3.ZERO)
		shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shadows.append(shadow)
	var bead:=S.lit("ffec99",1.15)
	guide=S.group(self,"Guide")
	for i in range(21):
		var dot:=S.cylinder(guide,.029,.029,.007,Vector3.ZERO,bead,14)
		dot.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		beads.append(dot)
	target=S.group(guide,"Tip")
	for side in [-1,1]:
		var bar:=S.box(target,Vector3(.062,.012,.209),Vector3(.069*side,0,0),bead)
		bar.rotation.y=.748*side
		bar.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var particle_mesh:=MultiMeshInstance3D.new()
	puff=MultiMesh.new()
	puff.transform_format=MultiMesh.TRANSFORM_3D
	puff.use_colors=true
	var flake:=BoxMesh.new()
	flake.size=Vector3.ONE
	var dust:=S.solid("ffffff")
	dust.vertex_color_use_as_albedo=true
	dust.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	flake.material=dust
	puff.mesh=flake
	puff.instance_count=380
	puff.visible_instance_count=0
	particle_mesh.multimesh=puff
	particle_mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(particle_mesh)


func line(sim:RefCounted,aim:float,hook:int,t:float)->void:
	# Carry the dots to the nearest remaining row on spare attempts.
	var lead: int = sim.active.find(true)
	var tip_fraction := .923
	if lead > 0:
		tip_fraction += (Rink.HEAD - sim.spots[lead].y) / (Rink.START.y - Rink.HEAD)
	for i in range(beads.size()):
		var f:=.065+(tip_fraction-.073)*(i+fmod(t*2.8,1.))/beads.size()
		var point:Vector2=sim.path(aim,hook,f)
		beads[i].position=Vector3(point.x,.014,point.y)
		beads[i].visible=absf(point.x)<Rink.EDGE
		beads[i].scale=Vector3.ONE*(.74+.7*f)
	var tip:Vector2=sim.path(aim,hook,tip_fraction)
	var direction:Vector2=tip-sim.path(aim,hook,tip_fraction-.023)
	target.rotation.y=atan2(-direction.x,-direction.y)
	target.position=Vector3(tip.x,.024,tip.y)
	target.visible=absf(tip.x)<Rink.EDGE


func shadow_at(index:int, point:Vector3, radius:float=1.0)->void:
	shadows[index].visible=radius>.0 and absf(point.x)<2.2 and point.z> -9.91
	shadows[index].position=Vector3(point.x,.008,point.z)
	shadows[index].scale=Vector3(radius,1.,radius*.92)


func burst(at:Vector3,count:int,confetti:bool=false)->void:
	for i in range(count):
		if particles.size()>=puff.instance_count:
			return
		var speed:=Vector3(randf_range(-2.,2.),randf_range(.56,3.58),randf_range(-1.57,1.57))
		if confetti:
			speed.y+=2.19
		particles.append({"at":at,"velocity":speed,"age":0.,"spin":randf_range(1.,11.),
				"tint":colors.pick_random() if confetti else colors[0],"party":confetti})


func animate(delta:float)->void:
	var index:=0
	while index<particles.size():
		var p:=particles[index]
		p.age+=delta
		p.velocity.y-=delta*(7.4 if p.party else 9.8)
		p.at+=delta*p.velocity
		if p.at.y<.015 or p.age>1.71:
			particles[index]=particles.back()
			particles.pop_back()
			continue
		var spin:=Basis(Vector3(.4364,.8729,.2182).normalized(),p.age*p.spin)
		var scale_factor:Vector3=Vector3(.051,.01,.091) if p.party else Vector3.ONE*(.032-.02*p.age)
		puff.set_instance_transform(index,Transform3D(spin.scaled(scale_factor),p.at))
		puff.set_instance_color(index,p.tint)
		index+=1
	puff.visible_instance_count=particles.size()

