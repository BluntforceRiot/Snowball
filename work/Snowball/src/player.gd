extends Node3D
## Santa and his marbled bowling ball. Pivot groups form a simple articulated rig.
const S = preload("res://src/sculpt.gd")
const Rink = preload("res://src/rink.gd")

var red := S.fabric("971125",.002)
var scarlet := S.fabric("d71b2c",.004)
var boots := S.fabric("381e20",0.,false,12.,"d39449",.46)
var mitten := S.solid("144f45", 0.72)
var skin := S.solid("f6a07e")
var fur := S.fabric("fbe3b7",.021)
var beard := S.fabric("fff3db",.006)
var brass := S.solid("f2ad44",.263,.54)
var trim:=S.fabric("781126",.001,true,20.,"ffca58")
var fancy:=S.fabric("193f39",0.,true,12.,"ebbc63",.51)
var leather:=S.solid("522729",.47)
var thread:=S.solid("c17d39")
var torso: Node3D
var head: Node3D
var arm: Node3D
var balance: Node3D
var hat: Node3D
var legs:Array[Node3D]=[]
var toe: Node3D
var ball: Node3D
var hand: Node3D
var pom: Node3D
var handedness:=1.


func build(world: Node3D) -> void:
	world.add_child(self)
	name = "Santa"
	torso = S.group(self, "Coat", Vector3(0, 0.57, 0))
	S.loft(torso,[Vector4(0,-.241,.016,.01),Vector4(0,-.234,.014,.404),
		Vector4(0,-.203,.014,.424),Vector4(0,-.075,.013,.429),Vector4(0,.034,.0,.38),
		Vector4(0,.09,.0,.352),Vector4(0,.151,0,.364),Vector4(0,.226,-.012,.383),
		Vector4(0,.322,-.013,.388),Vector4(0,.445,0,.412),Vector4(0,.503,0,.378),
		Vector4(0,.551,0,.225),Vector4(0,.59,0,.021)],red,.889,.046,72)
	S.loft(torso,[Vector4(0,-.258,.01,.38),Vector4(0,-.249,.01,.491),
			Vector4(0,-.216,.013,.503),Vector4(0,-.154,.011,.477),Vector4(0,-.135,.011,.43)],fur,.891,.022,104,7)
	S.loft(torso,[Vector4(0,-.163,.012,.455),Vector4(0,-.125,.012,.459),
			Vector4(0,-.067,.012,.437)],trim,.89,.022,72)
	# Reinforced belt, double edging and individual brass rivets.
	S.loft(torso,[Vector4(0,.004,0,.38),Vector4(0,.017,0,.401),
			Vector4(0,.116,0,.387),Vector4(0,.135,0,.364)],boots,.9,0.,56)
	for i in range(2):
		var welt:=S.ring(torso,.397-i*.009,.006,Vector3(0,.021+i*.097,0),thread)
		welt.scale.z=.903
	for i in range(15):
		var angle:=i*TAU/15.
		var rivet:=S.sphere(torso,Vector3(.013,.013,.009),Vector3(sin(angle)*.395,.076,cos(angle)*.36),brass,10)
		rivet.rotation.y=angle
	for side in [-1,1]:
		var strap:=S.group(torso,"Belt loop",Vector3(.226*side,.076,.293))
		strap.rotation.y=.62*side
		S.box(strap,Vector3(.053,.163,.022),Vector3.ZERO,leather)
		S.box(strap,Vector3(.061,.026,.03),Vector3(0,.043,0),brass)
	S.box(torso,Vector3(.186,.152,.04), Vector3(0,.073,-.355),brass)
	S.box(torso,Vector3(.116,.085,.046), Vector3(0,.073,-.356),boots)
	for i in range(3):
		S.sphere(torso,Vector3(.035,.034,.021),Vector3(0,.191+i*.112,-.357),brass)
	# A broad, pointed, layered mantle and turned-up collar.
	S.loft(torso,[Vector4(0,.331,0,.391),Vector4(0,.347,0,.419),Vector4(0,.448,0,.437),
		Vector4(0,.521,0,.381),Vector4(0,.575,0,.253)],scarlet,.889,.025,64)
	S.loft(torso,[Vector4(0,.452,0,.395),Vector4(0,.475,0,.461),Vector4(0,.561,0,.383),
		Vector4(0,.631,0,.279),Vector4(0,.619,0,.192)],fur,.86,.051,78,6)
	for side in [-1,1]:
		S.loft(torso,[Vector4(0,.273,.374,.013),Vector4(side*.144,.307,.35,.012),
				Vector4(side*.288,.348,.279,.012),Vector4(side*.406,.386,.128,.008)],brass,1.,0.,12)
	for side in [-1,1]:
		var leg := S.group(self,"Boot",Vector3(side*.181,.405,.085*side))
		legs.append(leg)
		if side == 1:
			toe = leg
		S.loft(leg,[Vector4(0,-.24,0,.127),Vector4(0,-.128,0,.134),
			Vector4(0,.01,0,.146),Vector4(0,.143,0,.119)],red,1.,.067)
		S.loft(leg,[Vector4(0,-.396,-.058,.148),Vector4(0,-.326,-.054,.148),
			Vector4(0,-.27,-.03,.121),Vector4(0,-.2,0,.114),
			Vector4(0,-.119,0,.137),Vector4(0,-.095,0,.131)],boots,1.26,.026)
		S.loft(leg,[Vector4(0,-.163,0,.132),Vector4(0,-.138,0,.151),
			Vector4(0,-.061,0,.154),Vector4(0,-.053,0,.117)],leather,1.16,.017)
		S.ring(leg,.144,.007,Vector3(0,-.154,0),brass).scale.z=1.15
		S.sphere(leg,Vector3(.146,.095,.216),Vector3(0,-.328,-.082),boots)
		S.loft(leg,[Vector4(0,-.407,-.066,.115),Vector4(0,-.402,-.066,.148),
			Vector4(0,-.361,-.066,.149),Vector4(0,-.352,-.066,.127)],S.solid("150f19"),1.62)
		var shoulder := S.group(torso,"Shoulder",Vector3(.394*side,.41,0))
		S.loft(shoulder,[Vector4(side*.049,-.424,0,.121),Vector4(side*.045,-.337,0,.125),
			Vector4(side*.041,-.267,.01,.135),Vector4(side*.045,-.219,.016,.118),
			Vector4(side*.041,-.186,.022,.145),Vector4(side*.034,-.105,.019,.146),
			Vector4(.012*side,-.034,.0,.161),Vector4(.0,.078,.0,.132),Vector4(.0,.13,.0,.029)],
			red,1.11,.072,48)
		S.loft(shoulder,[Vector4(side*.031,-.12,0,.161),Vector4(side*.03,-.089,0,.18),
			Vector4(.011*side,.004,0,.167),Vector4(-.036*side,.097,0,.14),
			Vector4(-.082*side,.134,0,.018)],scarlet,1.12,.054,42)
		S.ring(shoulder,.17,.011,Vector3(.032*side,-.096,0),brass).scale.z=1.1
		S.loft(shoulder,[Vector4(.047*side,-.388,0,.135),Vector4(.047*side,-.345,0,.143),
			Vector4(.046*side,-.267,0,.144)],fancy,1.01,.011,48)
		S.loft(shoulder,[Vector4(.051*side,-.457,0,.084),Vector4(.051*side,-.447,0,.149),
			Vector4(.051*side,-.361,0,.153),Vector4(.051*side,-.354,0,.123)],fur,1.,.059,60,6)
		S.loft(shoulder,[Vector4(.066*side,-.672,-.034,.004),Vector4(.065*side,-.648,-.022,.074),
			Vector4(.066*side,-.559,0,.105),Vector4(.065*side,-.462,0,.089),
			Vector4(.065*side,-.418,0,.067)],mitten,.94,.02)
		S.sphere(shoulder,Vector3(.052,.081,.052),Vector3(-.016*side,-.529,-.056),mitten)
		if side == 1:
			arm = shoulder
			hand = S.group(arm,"Grip",Vector3(.308,-.53,-.268))
		else:
			balance = shoulder
	head = S.group(torso,"Head",Vector3(0,.819,-.021))
	S.sphere(head,Vector3(.271,.29,.26),Vector3.ZERO,skin,32)
	S.sphere(head,Vector3(.294,.225,.248),Vector3(0,-.037,.058),fur)
	for i in range(23):
		var a:float=-1.87+i*3.74/22.
		var lock:=S.group(head,"Silver",Vector3.ZERO)
		lock.rotation.y=a
		var tip:float=.178+.032*sin(i*4.3)+.039*cos(a)
		S.loft(lock,[Vector4(-.032,.09,.216,.027),Vector4(.012,.007,.253,.057),
			Vector4(.012*sin(i),-.061,.272,.058),Vector4(-.039,-.126,.263,.048),
			Vector4(-.033,-tip,.267,.03),Vector4(.013,-tip-.016,.284,.001)],
			beard,.78,.144,16,3,.81)
	for side in [-1,1]:
		S.sphere(head,Vector3(.053,.066,.052),Vector3(side*.255,.003,-.031),skin)
		S.sphere(head,Vector3(.022,.028,.017),Vector3(side*.108,.039,-.233),boots)
		var specs := S.ring(head,.066,.008,Vector3(side*.102,.018,-.264),brass)
		specs.rotation.x = PI/2
		S.bar(head,Vector3(side*.167,.034,-.26),Vector3(side*.263,.041,-.04),.007,brass)
		S.sphere(head,Vector3(.115,.061,.068),Vector3(side*.085,-.096,-.25),beard).rotation.z = -.27*side
	for i in range(-5,6):
		var section:=S.group(head,"Whiskers")
		section.rotation.y=i*.23
		var tip:=.445-.061*absf(i)
		S.loft(section,[Vector4(-.012,-.052,-.172,.061),Vector4(0,-.103,-.203,.087),
			Vector4(.005,-.176,-.207,.082),Vector4(.024,-tip,-.214,.044),
			Vector4(-.015,-tip-.036,-.201,.002)],beard,1.,.133,16,3,.83)
	S.sphere(head,Vector3(.074,.065,.067),Vector3(0,-.028,-.264),S.solid("f98269"))
	hat = S.group(head,"Cap",Vector3(0,.144,0))
	S.loft(hat,[Vector4(0,.012,0,.289),Vector4(.009,.106,0,.303),
		Vector4(-.006,.227,.018,.212),Vector4(-.057,.331,.039,.15),
		Vector4(-.187,.356,.078,.109),Vector4(-.308,.302,.138,.082),
		Vector4(-.376,.136,.161,.057),Vector4(-.386,-.024,.186,.022)],
		scarlet,.99,.099,72,6,.12)
	S.loft(hat,[Vector4(0,-.051,0,.246),Vector4(0,-.045,0,.311),
		Vector4(0,.026,0,.343),Vector4(0,.094,0,.309),Vector4(0,.107,0,.271)],
		fur,1.,.036,120,8)
	S.loft(hat,[Vector4(0,.088,0,.322),Vector4(.004,.115,0,.327),
			Vector4(.002,.15,0,.3)],trim,1.,.033,72)
	pom=S.group(hat,"Pom",Vector3(-.391,-.044,.189))
	S.sphere(pom,Vector3.ONE*.094,Vector3.ZERO,fur,36)
	for i in range(28):
		var a:=i*2.39996
		var v:float=i/14.-1.
		var radius:=sqrt(1.-v*v)
		S.sphere(pom,Vector3.ONE*.033,Vector3(cos(a)*radius,v,sin(a)*radius)*.081,fur,10)
	armour()
	ball=S.group(world,"Evergreen marble")
	var resin:=S.shader_surface(preload("res://assets/shaders/resin.gdshader"))
	resin.set_shader_parameter("lake",preload("res://assets/superior.png"))
	S.sphere(ball,Vector3.ONE*Rink.BALL_RADIUS,Vector3.ZERO,resin,64)
	for angle in [Vector2(-.29,.42),Vector2(.18,.36),Vector2(.042,-.04)]:
		var well:=S.group(ball,"Drill")
		well.rotation=Vector3(-angle.y,angle.x,0)
		S.sphere(well,Vector3(.047,.047,.011),Vector3(0,0,.356),boots)
		S.ring(well,.044,.004,Vector3(0,0,.359),brass).rotation.x=PI/2


func set_hand(left: bool) -> void:
	handedness=-1. if left else 1.
	scale=Vector3(handedness,1.,1.)


func pose(clock: float, pitch: float, follow: float, aim: float, look_back: float) -> void:
	# The hand moves back, swings through, and rises along the shot direction.
	var reaching := smoothstep(.35,1.0,pitch)
	var wind := sin(pitch*PI)
	position = Vector3(-1.028*handedness,0,2.661-.52*reaching)
	var sway := sin(clock*2.8)
	var greet := look_back
	aim*=handedness
	torso.rotation=Vector3(-.052-.23*reaching+.014*sway,
			-.20+aim*.067-.31*wind-.3*greet,-.08-.13*reaching)
	torso.position.y=.59+.008*sway-.118*reaching
	head.rotation.x=-.03-.039*greet
	head.rotation.y=-.23+.11*sin(clock*1.7)-1.43*greet+.054*aim
	head.rotation.z=.085*sin(clock*1.28)+.1*wind
	hat.rotation.z=.116+.04*sway-.19*wind
	pom.position.y=-.045+.015*sin(clock*3.4)+.065*wind
	arm.rotation=Vector3(.24+.034*sway-1.18*wind+.196*reaching+1.74*follow,0,.153+.235*wind)
	toe.rotation.x=-.64*reaching
	balance.rotation=Vector3(.12+.22*wind,0,-.18-.94*reaching-.24*wind)
	if pitch<1.0:
		ball.global_position=hand.global_position
		ball.rotation=Vector3(-.3-.41*wind,.43*wind-.104,-.35)



func arrive(ride:Node3D,time:float) ->void:
	var off:=smoothstep(1.77,2.39,time)
	var walk:=smoothstep(2.35,4.71,time)
	var swing:=sin(walk*PI*10.)*sin(walk*PI)
	var vault:=sin(PI*smoothstep(.285,.607,walk))
	var base:=ride.position+Vector3(-.142,.398,.011)
	var start:=ride.position+Vector3(.101,.23,.681)
	var finish:=Vector3(-1.028*handedness,0,2.661)
	var step:=start.lerp(finish,walk)
	step.y+=absf(swing)*.082+vault*.84
	position=base.lerp(step,off)
	position.y+=sin(off*PI)*.205
	rotation.y=lerpf(-1.84,-3.58,off)-TAU*.5*smoothstep(.76,1.,walk)
	if left_handed():
		rotation.y=lerpf(-1.84,-4.018,off)-TAU*.5*smoothstep(.76,1.,walk)
	rotation.y=lerp_angle(rotation.y,0.,smoothstep(4.41,4.87,time))
	torso.rotation=Vector3(-.194*(1.-off)-.038,.066*swing,swing*.046)
	torso.position.y=.586
	head.rotation=Vector3(-.096*off,.167*sin(time*3.),.039*cos(time*6.))
	hat.rotation.z=.131+.071*sin(time*6.9)
	pom.position.y=-.033+.035*sin(time*9.)
	balance.rotation=Vector3(1.19*(1.-off)+.518*swing,0,-.11-.46*vault)
	arm.rotation=Vector3(1.19*(1.-off)-.518*swing,0,.11+.46*vault)
	for i in range(2):
		var side:float=i*2-1
		legs[i].rotation=Vector3(.417*(1.-off)+swing*side*.692,0,side*(.25*(1.-off)+.09*vault))
		legs[i].position.x=side*lerpf(.302,.181,off)
	ball.visible=false


func left_handed()->bool:
	return handedness<0.


func reset_pose()->void:
	rotation.y=0.
	for i in range(2):
		legs[i].rotation=Vector3.ZERO
		legs[i].position.x=(i*2-1)*.181



func armour() -> void:
	var enamel:=S.shader_surface(preload("res://assets/shaders/lacquer.gdshader"))
	var red_edge:=S.solid("ad1e25",.283,.233)
	var antique:=S.solid("aa5626",.237,.53)
	var forest:=S.solid("0e4440",.26,.38)
	var gem:=S.lit("47e6c6",.83)
	var trim_dark:=S.solid("481222",.42,.184)
	for side in [-1.,1.]:
		var shoulder:=balance if side<0 else arm
		var plate:=S.group(shoulder,"Pauldron",Vector3(.028*side,-.051,0))
		plate.rotation.z=-side*.24
		# Overlapping shoulder plates, bevels, bronze binding and enamel inlays.
		S.loft(plate,[Vector4(0,-.115,0,.166),Vector4(0,-.096,0,.205),
				Vector4(.0,-.037,0,.207),Vector4(-.019*side,.048,0,.187),
				Vector4(-.039*side,.109,0,.101)],antique,1.17,.0,14,2)
		S.loft(plate,[Vector4(0,-.093,0,.207),Vector4(0,-.076,0,.216),
				Vector4(0,-.041,0,.214),Vector4(-.009*side,.027,0,.199),
				Vector4(-.019*side,.093,0,.181)],trim_dark,1.17,0.,14,2)
		S.loft(plate,[Vector4(0,-.051,0,.195),Vector4(0,-.044,0,.229),
				Vector4(0,-.018,0,.228),Vector4(-.022*side,.045,0,.216),
				Vector4(-.053*side,.136,0,.161),Vector4(-.07*side,.177,0,.084)],brass,1.17,0.,14,2)
		S.loft(plate,[Vector4(.0,-.024,0,.228),Vector4(-.002*side,.009,0,.231),
				Vector4(-.036*side,.099,0,.204),Vector4(-.078*side,.176,0,.142),
				Vector4(-.103*side,.193,0,.074),Vector4(-.121*side,.196,0,.024)],enamel,1.18,.015,14,3)
		S.loft(plate,[Vector4(.016*side,.019,0,.216),Vector4(-.019*side,.083,0,.208),
				Vector4(-.044*side,.109,0,.208),Vector4(-.061*side,.113,0,.188)],red_edge,1.197,0.,14,2)
		# Gilt piping follows the curved outer edge of each plate.
		for k in range(12):
			var a:=k*PI/12.
			var b:=(k+1)*PI/12.
			S.bar(plate,Vector3(-.041*side+.208*side*sin(a),.109,.249*cos(a)),
				Vector3(-.041*side+.208*side*sin(b),.109,.249*cos(b)),.006,brass,6)
		var crest:=S.group(plate,"Crest",Vector3(.067*side,.065,.241))
		crest.rotation=Vector3(-.35,.26*side,.1*side)
		S.cylinder(crest,.077,.073,.022,Vector3.ZERO,antique,6).rotation.x=PI/2.
		S.cylinder(crest,.065,.056,.023,Vector3(0,0,.012),brass,6).rotation.x=PI/2.
		S.cylinder(crest,.048,.048,.021,Vector3(0,0,.024),forest,6).rotation.x=PI/2.
		S.cylinder(crest,.029,.009,.021,Vector3(0,0,.038),gem,6).rotation.x=PI/2.
		for j in range(3):
			var a:=.29+j*.49
			S.sphere(plate,Vector3.ONE*.013,Vector3(.209*side*cos(a),-.073,.246*sin(a)),brass,10)
		var bracer:=S.group(shoulder,"Vambrace",Vector3(.048*side,-.297,0))
		S.loft(bracer,[Vector4(0,-.087,0,.14),Vector4(0,-.058,0,.16),
			Vector4(.0,.021,0,.159),Vector4(0,.088,0,.156),Vector4(0,.091,0,.118)],forest,1.,0.,12)
		for j in [-1,1]:
			S.cylinder(bracer,.16,.16,.018,Vector3(0,j*.057,0),brass,12)
		for j in range(3):
			var v:=Vector3(sin(.46*j)*.152*side,.0,cos(.46*j)*.152)
			S.sphere(bracer,Vector3.ONE*.017,v,gem,10)
		# Layered straps and a star-shaped clasp with a polished stone.
		S.loft(torso,[Vector4(.324*side,.489,.248,.056),Vector4(.235*side,.397,.337,.054),
			Vector4(.125*side,.318,.397,.048),Vector4(.002*side,.259,.392,.042)],
			boots,.32,.0,16,4)
		S.loft(torso,[Vector4(.314*side,.482,.259,.007),Vector4(.235*side,.393,.358,.007),
			Vector4(.125*side,.318,.415,.007),Vector4(.002*side,.259,.409,.007)],
			thread,1.,.0,10,4)
	var clasp:=S.group(torso,"Winter compass",Vector3(0,.248,.407))
	S.cylinder(clasp,.103,.091,.033,Vector3.ZERO,antique,8).rotation.x=PI/2.
	S.cylinder(clasp,.079,.078,.015,Vector3(0,0,.016),forest,8).rotation.x=PI/2.
	for i in range(8):
		var point:=S.group(clasp,"Spike")
		point.rotation.z=i*TAU/8.
		S.cylinder(point,.021,.001,.079 if i%2==0 else .046,Vector3(0,.073,.03),brass,4)
	S.cylinder(clasp,.044,.018,.037,Vector3(0,0,.044),gem,8).rotation.x=PI/2.
	# Each swept lock has a tapered tip. Staggered curves break up the silhouette.
	for i in range(-5,6):
		var lock:=S.group(head,"Curl")
		lock.rotation.y=.309*i+.031*sin(29.*i)
		lock.scale.y=.91+.15*sin(5.6*i)+.04*cos(19.2*i)
		lock.rotation.z=.21*sin(i*.91)
		S.loft(lock,[Vector4(-.044,.067,.244,.032),Vector4(.004,.024,.278,.056),
				Vector4(.053,-.067,.3,.05),Vector4(.013,-.155,.315,.04),
				Vector4(-.038,-.193,.324,.026),Vector4(-.072,-.174,.354,.002)],beard,.64,.061,18,3,-.31)
	for side in [-1.,1.]:
		var brow:=S.group(head,"Expression")
		brow.scale.x=side
		S.loft(brow,[Vector4(.024,.077,-.252,.017),Vector4(.072,.099,-.229,.029),
				Vector4(.144,.115,-.198,.025),Vector4(.218,.107,-.145,.003)],beard,1.12,.11,14)
		S.loft(brow,[Vector4(.002,-.084,-.272,.014),Vector4(.075,-.087,-.295,.052),
				Vector4(.125,-.124,-.299,.051),Vector4(.205,-.131,-.27,.032),
				Vector4(.251,-.088,-.244,.009),Vector4(.243,-.069,-.239,.002)],beard,1.12,.13,17)
		S.sphere(brow,Vector3(.052,.046,.021),Vector3(.109,.038,-.235),fur)
		S.sphere(brow,Vector3(.028,.032,.018),Vector3(.108,.035,-.255),forest)
		S.sphere(brow,Vector3(.015,.021,.012),Vector3(.106,.033,-.268),boots)
		S.sphere(brow,Vector3.ONE*.006,Vector3(.099,.043,-.279),beard)
		S.sphere(brow,Vector3(.069,.038,.028),Vector3(.17,-.017,-.185),S.solid("e57359"))
		S.loft(brow,[Vector4(.041,-.128,-.281,.027),Vector4(.097,-.212,-.311,.071),
			Vector4(.106,-.266,-.317,.057),Vector4(.064,-.343,-.303,.046),
			Vector4(.091,-.413,-.31,.008)],beard,.68,.135,16,4)

