extends Node3D
## Original hard-surface model of the 146-inch crossover. Local -X points forward.
const S=preload("res://src/sculpt.gd")
const PARK=Vector3(-4.83,-.214,-3.84)
const YAW=-.287
var lime:=S.solid("83d32e",.221,.21)
var bright:=S.solid("b0f65b",.27,.11)
var black:=S.solid("1c202a",.37,.35)
var dark:=S.solid("353947",.32,.31)
var seat:=S.solid("1c1c26",.68)
var steel:=S.solid("85929a",.29,.47)
var rubber:=S.solid("232635",.57)
var white:=S.solid("d8eeef",.3,.31)
var headlamp:=S.lit("e2f8ff",2.1)
var amber:=S.lit("ff7c21",.83)
var alloy:=S.solid("c4d5e6",.32,.36)
var beam:=SpotLight3D.new()
var windshield:=S.solid("86ed33",.21,.14)
var wheels:Array[Node3D]=[]


func skin(patches:Array,surface:Material)->void:
	var tool:=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for face in patches:
		var n:Vector3=(face[2]-face[0]).cross(face[1]-face[0]).normalized()
		for k in range(1,face.size()-1):
			for index in [0,k,k+1]:
				tool.set_normal(n)
				tool.add_vertex(face[index])
	surface.cull_mode=BaseMaterial3D.CULL_DISABLED
	surface.emission_enabled=true
	surface.emission=surface.albedo_color
	surface.emission_energy_multiplier=.33
	S.mesh(self,tool.commit(),surface,Vector3.ZERO)


func hull(sections:Array,coat:Material)->void:
	# Each cross-section describes the centerline height, half-width and chine.
	var last:Array=[]
	var patches: Array=[]
	for s in sections:
		var x:float=s[0]
		var y:float=s[1]
		var h:float=s[2]
		var w:float=s[3]
		var next:Array=[]
		for p in [Vector2(-.54,0),Vector2(-1,.24),Vector2(-.98,.61),Vector2(-.7,.94),
				Vector2(0,1),Vector2(.7,.94),Vector2(.98,.61),Vector2(1,.24),Vector2(.54,0)]:
			next.append(Vector3(x,y+p.y*h,p.x*w))
		if last.is_empty():
			patches.append(next)
		else:
			for k in range(next.size()):
				var j: int=(k+1)%next.size()
				patches.append([last[k],next[k],next[j],last[j]])
		last=next
	last.reverse()
	patches.append(last)
	skin(patches,coat)


# Map the actual reference photograph across curved panels on the visible side.
# Each control point pairs a local 3D position with a pixel on the reference.
func livery(rows:Array) -> void:
	var surface:=S.solid("ffffff",.394,.136)
	surface.albedo_texture=preload("res://assets/riot.png")
	surface.emission_enabled=true
	surface.emission_texture=surface.albedo_texture
	surface.emission_operator=BaseMaterial3D.EMISSION_OP_MULTIPLY
	surface.emission=Color("ffffff")
	surface.emission_energy_multiplier=.57
	surface.cull_mode=BaseMaterial3D.CULL_DISABLED
	var tool:=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(rows.size()-1):
		for j in range(rows[i].size()-1):
			for cell in [Vector2i(i,j),Vector2i(i+1,j),Vector2i(i+1,j+1),
					Vector2i(i,j),Vector2i(i+1,j+1),Vector2i(i,j+1)]:
				var p:Array=rows[cell.x][cell.y]
				tool.set_uv(Vector2(p[3]/800.,p[4]/371.))
				tool.set_normal(Vector3(-.09,.35-cell.x*.14,1).normalized())
				tool.add_vertex(Vector3(p[0],p[1],p[2]))
	S.mesh(self,tool.commit(),surface,Vector3.ZERO)


func build(parent:Node3D)->void:
	parent.add_child(self)
	name="Riot9000"
	position=PARK
	rotation.y=YAW
	scale.x=-1.
	# Retracted nose, engine cradle, sculpted cowl and two-tone saddle.
	hull([[-1.209,.491,.061,.227],[-1.02,.311,.253,.352],[-.731,.136,.608,.405],
		[-.43,.125,.68,.419],[-.087,.16,.565,.333],[.116,.189,.445,.267]],black)
	hull([[-.99,.587,.033,.268],[-.946,.584,.106,.312],[-.855,.562,.272,.382],
		[-.552,.684,.254,.34],[-.282,.711,.21,.264],[-.102,.672,.042,.233]],lime)
	hull([[-1.225,.566,.032,.241],[-.839,.816,.053,.227],[-.613,.914,.059,.237],
		[-.343,.889,.055,.23],[-.156,.746,.061,.177]],dark)
	hull([[-.219,.58,.098,.219],[-.018,.549,.14,.271],[.401,.522,.221,.226],
		[.735,.544,.207,.19],[.787,.579,.118,.143]],seat)
	hull([[-.178,.641,.023,.22],[.097,.68,.076,.243],[.652,.702,.076,.194],
		[.76,.663,.063,.177]],black)
	hull([[-.123,.226,.269,.283],[.381,.403,.123,.247],[1.048,.493,.075,.225],
		[1.487,.555,.057,.222]],dark)
	S.box(self,Vector3(.107,.071,.241),Vector3(1.438,.621,0),black)
	S.box(self,Vector3(.032,.055,.203),Vector3(1.5,.628,0),S.lit("ff302e",1.7))
	S.box(self,Vector3(.035,.308,.433),Vector3(1.458,.426,0),rubber).rotation.z=.26
	track()
	livery([[[.024,.622,.325,409,162],[-.174,.83,.368,449,134],[-.606,.831,.389,529,139],[-.799,.73,.401,581,157]],
		[[.024,.454,.344,405,202],[-.184,.632,.441,445,167],[-.57,.61,.456,522,177],[-.806,.556,.427,564,188]],
		[[-.027,.275,.339,420,249],[-.217,.42,.459,454,204],[-.594,.348,.445,520,220],[-.716,.307,.429,551,229]],
		[[-.057,.202,.337,423,261],[-.255,.163,.44,455,271],[-.546,.175,.422,510,269],[-.68,.203,.406,541,267]]])
	livery([[[.741,.713,.195,245,163],[.662,.748,.22,260,147],[.286,.728,.252,328,146],[.005,.677,.279,399,161]],
		[[.725,.661,.223,252,174],[.58,.582,.236,283,188],[.224,.546,.276,351,207],[-.011,.602,.295,395,177]]])
	livery([[[1.407,.598,.234,82,188],[.897,.555,.267,198,202],[.572,.502,.269,260,216]],
		[[1.397,.569,.239,86,195],[.877,.478,.274,203,218],[.559,.418,.274,263,231]]])
	for sign_ in [-1.,1.]:
		trim(sign_)
		suspension(sign_)
	for i in range(8):
		var a:=float(i-4)/4.
		var b:=a+.25
		skin([[Vector3(-.891+.245*a*a,.868,.308*a),Vector3(-.891+.245*b*b,.868,.308*b),
			Vector3(-.652+.193*b*b,1.091-.116*b*b,.295*b),
			Vector3(-.652+.193*a*a,1.091-.116*a*a,.295*a)]],windshield)
		S.bar(self,Vector3(-.652+.193*a*a,1.091-.116*a*a,.295*a),
			Vector3(-.652+.193*b*b,1.091-.116*b*b,.295*b),.009,black)
	S.bar(self,Vector3(-.376,.859,0),Vector3(-.321,1.167,0),.04,black)
	S.bar(self,Vector3(-.321,1.167,-.332),Vector3(-.321,1.167,.332),.018,steel)
	S.bar(self,Vector3(-1.235,.559,-.264),Vector3(-1.235,.559,.264),.021,black)
	beam.position=Vector3(-1.052,.775,0)
	beam.rotation=Vector3(-.436,PI/2,0)
	beam.spot_range=4.41
	beam.spot_angle=19.
	beam.light_energy=4.4
	beam.light_color=Color("d8f2ff")
	add_child(beam)


func trim(z:float)->void:
	if z<0:
		S.bar(self,Vector3(-.828,.473,-.423),Vector3(-.301,.329,-.423),.011,lime)
	S.bar(self,Vector3(.005,.23,.338*z),Vector3(.839,.378,.32*z),.025,black)
	S.bar(self,Vector3(.839,.378,.32*z),Vector3(.917,.544,.24*z),.019,black)
	for i in range(12):
		S.bar(self,Vector3(.022+i*.067,.232+i*.012,.245*z),Vector3(.029+i*.067,.237+i*.012,.34*z),.012,black,6)
	S.bar(self,Vector3(-.321,1.167,.216*z),Vector3(-.341,1.181,.386*z),.026,rubber)
	# Dark lamp recesses, running lights and a screened grille below the cowl.
	S.bar(self,Vector3(-.958,.785,.013*z),Vector3(-.763,.839,.283*z),.054,black)
	S.bar(self,Vector3(-.975,.811,.056*z),Vector3(-.786,.858,.277*z),.019,headlamp)
	S.bar(self,Vector3(-.934,.798,.122*z),Vector3(-.86,.819,.201*z),.013,steel)
	S.bar(self,Vector3(-1.077,.58,.32*z),Vector3(-.969,.593,.36*z),.019,amber)
	S.bar(self,Vector3(-1.22,.567,.236*z),Vector3(-1.071,.381,.334*z),.018,dark)
	S.bar(self,Vector3(-1.059,.358,.323*z),Vector3(-.861,.319,.388*z),.011,steel)
	S.bar(self,Vector3(-1.23,.586,.244*z),Vector3(-.89,.754,.371*z),.014,dark)
	S.bar(self,Vector3(-.813,.559,.428*z),Vector3(-.746,.31,.433*z),.011,dark)
	for k in range(5):
		var x:float=-.806+k*.027
		S.bar(self,Vector3(x,.766+.28*(x+.803),.399*z),Vector3(x+.052,.779+.28*(x+.803),.406*z),.009,black,7)
	for k in range(3):
		var x:float=-1.172+k*.057
		S.bar(self,Vector3(x,.474+k*.023,.012*z),Vector3(x+.038,.488+k*.023,(.147+k*.033)*z),.012,steel)
	S.bar(self,Vector3(-1.233,.594,.0),Vector3(-1.229,.585,.234*z),.009,steel)
	S.bar(self,Vector3(-.638,1.083,.036*z),Vector3(-.802,.933,.17*z),.004,bright)
	S.bar(self,Vector3(-.621,1.069,.122*z),Vector3(-.727,.959,.205*z),.006,lime)
	S.bar(self,Vector3(.048,.189,.345*z),Vector3(.687,.384,.288*z),.027,dark)
	for i in range(5):
		S.sphere(self,Vector3.ONE*.01,Vector3(.117+i*.112,.25+i*.036,.334*z),steel,8)
	S.bar(self,Vector3(-.839,.848,.171*z),Vector3(-.713,.866,.293*z),.021,headlamp)
	for i in range(3):
		var x:float=-1.113+.06*i
		S.box(self,Vector3(.033,.019,.126),Vector3(x,.606+i*.041,z*.216),black).rotation.z=.607


func suspension(z:float)->void:
	var edge:=.551*z
	S.loft(self,[Vector4(-1.607,.219,edge,.004),Vector4(-1.558,.16,edge,.019),
		Vector4(-1.47,.094,edge,.022),Vector4(-1.307,.047,edge,.023),
		Vector4(-.962,.031,edge,.025),Vector4(-.68,.038,edge,.022),
		Vector4(-.556,.068,edge,.004)],rubber,3.41,.028,16)
	S.loft(self,[Vector4(-1.572,.171,edge,.014),Vector4(-1.569,.233,edge,.014),
		Vector4(-1.469,.258,edge,.015),Vector4(-1.407,.246,edge,.015),
		Vector4(-1.368,.202,edge,.014),Vector4(-1.267,.061,edge,.016)],lime,1.,0.,12)
	S.bar(self,Vector3(-1.308,.049,edge),Vector3(-.712,.034,edge),.015,dark)
	S.bar(self,Vector3(-.96,.06,edge),Vector3(-.813,.484,edge*.955),.052,dark)
	S.bar(self,Vector3(-1.015,.064,edge),Vector3(-.927,.207,edge),.032,black)
	S.bar(self,Vector3(-.923,.078,edge),Vector3(-.798,.458,edge*.964),.025,black)
	for pt in [Vector3(-.96,.066,edge),Vector3(-.906,.217,edge),Vector3(-.838,.409,edge*.96)]:
		S.cylinder(self,.018,.018,.117,pt,alloy,8).rotation.x=PI/2.
	for y in [.17,.297]:
		S.bar(self,Vector3(-.545,y,.191*z),Vector3(-.94,y-.038,edge),.022,black)
		S.bar(self,Vector3(-1.053,y+.095,.24*z),Vector3(-.94,y-.038,edge),.017,steel)
	var a:=Vector3(-.82,.599,.45*z)
	var b:=Vector3(-.96,.164,edge)
	S.bar(self,a,b,.028,steel)
	for i in range(8):
		var band:=S.ring(self,.046,.009,a.lerp(b,.167+i*.079),steel if i%2==0 else dark)
		band.rotation=Vector3(-z*.26,0,-.31)
	S.bar(self,Vector3(-.941,.301,edge),Vector3(-.858,.525,.425*z),.017,steel)


func track()->void:
	var path:=[Vector2(-.122,.078),Vector2(1.064,.078),Vector2(1.212,.13),
		Vector2(1.11,.247),Vector2(.816,.441),Vector2(.377,.318),
		Vector2(-.028,.208),Vector2(-.124,.137)]
	for j in range(path.size()):
		var start:Vector2=path[j]
		var end:Vector2=path[(j+1)%path.size()]
		var middle:=start.lerp(end,.5)
		var run:=start.distance_to(end)
		var belt:=S.box(self,Vector3(run+.022,.044,.396),Vector3(middle.x,middle.y,0),rubber)
		belt.rotation.z=(end-start).angle()
		var count:=maxi(1,roundi(run/.089))
		for i in range(count):
			var p:=start.lerp(end,float(i)/count)
			S.box(self,Vector3(.033,.108,.386),Vector3(p.x,p.y,0),rubber).rotation.z=belt.rotation.z
	for side in [-1.,1.]:
		var z:float=.218*side
		S.bar(self,Vector3(.104,.14,z),Vector3(1.073,.14,z),.034,steel)
		S.bar(self,Vector3(.252,.162,z),Vector3(.662,.438,z),.024,black)
		S.bar(self,Vector3(.842,.16,z),Vector3(.557,.399,z),.022,steel)
		for x in [.055,.31,.69,1.047]:
			var hub:=S.group(self,"Idler",Vector3(x,.148,z))
			wheels.append(hub)
			S.cylinder(hub,.108,.108,.036,Vector3.ZERO,rubber,20).rotation.x=PI/2.
			S.cylinder(hub,.036,.036,.062,Vector3.ZERO,alloy,10).rotation.x=PI/2.
			for i in range(5):
				var a:=i*TAU*.2
				S.bar(hub,Vector3(0,0,.022*side),Vector3(.081*cos(a),.081*sin(a),.022*side),.01,steel,6)


func arrive(distance:float)->void:
	position=PARK+Vector3(-cos(YAW),0,sin(YAW))*distance
	for hub in wheels:
		hub.rotation.z=-distance/.104

