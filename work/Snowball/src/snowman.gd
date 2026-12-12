extends Node3D
const S = preload("res://src/sculpt.gd")
const COLORS = ["d63347","189068","f1a22b","443a98","27a3b0","cc3553","3266b5","e15624","378451","a73263"]
static var powder := S.shader_surface(preload("res://assets/shaders/snow.gdshader"))
static var coal := S.solid("15192d",.29)
static var twig := S.solid("693923")
static var grooves:=S.solid("d25021")
static var nose := S.solid("ff721c")
static var fleece := S.fabric("fff1d9",.012)
static var bronze := S.solid("e89e44",.3,.47)
static var felt := S.fabric("16213a",.002)
static var velvet := S.fabric("69352d",.005)
static var lining := S.fabric("efc892",.01)
static var tongue := S.solid("f46a6b")
static var blush := S.solid("fa9d87")
static var gleam := S.lit("fff9e3",.45)
var number: int
var figure: Node3D
var head: Node3D
var lips: Node3D
var voice_mouth: Node3D
var grin: Node3D
var cap: Node3D
var carrot: Node3D
var arms: Array[Node3D]=[]
var eyes: Array[Node3D]=[]
var brows: Array[Node3D]=[]
var phase: float
var tone: Color


func build(parent: Node3D, id: int) -> void:
	name="Snowman%d" % id
	number=id
	phase=id*2.39996
	parent.add_child(self)
	figure=S.group(self,"Snow")
	tone=Color(COLORS[id])
	var knit:=S.fabric(COLORS[id],.0035)
	var jacquard:=S.fabric(COLORS[id],.002,true,12.,"fff4cb")
	var knitted_hem:=S.fabric(COLORS[id],.002,true,6.,"ffedb1")
	var stocky:=1.0+.065*cos(phase)
	# Packed snow is scuffed and slightly irregular, with a flared, flat base.
	S.loft(figure,[Vector4(0,-.477,0,.015),Vector4(0,-.475,0,.221),
		Vector4(0,-.449,0,.273),Vector4(.008,-.361,.007,.305*stocky),
		Vector4(.013,-.268,.012,.298*stocky),Vector4(.007,-.158,.014,.266),
		Vector4(-.009,-.082,.012,.253),Vector4(0,.021,0,.194),
		Vector4(0,.116,0,.151),Vector4(0,.123,0,.007)],powder,1.,.048,44)
	for i in range(3):
		var pos:=Vector3(-.032+.016*sin(i+phase),-.137-i*.119,[.28,.312*stocky+.014,.302*stocky+.017][i])
		var button:=S.group(figure,"Button",pos)
		button.rotation.x=-.23+i*.19
		S.cylinder(button,.031,.033,.027,Vector3.ZERO,coal,9).rotation.x=PI/2
		S.ring(button,.031,.004,Vector3(0,0,.014),bronze).rotation.x=PI/2
		for side in [-1,1]:
			S.sphere(button,Vector3(.005,.005,.004),Vector3(side*.009,0,.014),bronze,8)
	var scarf := S.group(figure,"Scarf",Vector3(0,.055,.002))
	scarf.rotation.z=.075*cos(phase)
	S.loft(scarf,[Vector4(0,-.104,.009,.201),Vector4(0,-.093,.009,.248),
		Vector4(0,-.051,.015,.265),Vector4(0,.003,.007,.242),Vector4(0,.027,.0,.207)],jacquard,.986,.053,48)
	var fold:=S.loft(scarf,[Vector4(0,-.059,0,.214),Vector4(0,-.03,0,.263),
		Vector4(0,.051,0,.241),Vector4(0,.058,0,.212)],knit,1.,.054,44)
	fold.rotation.z=-.161
	var flap:=S.group(scarf,"Fringe",Vector3(.094,-.019,.214))
	flap.rotation.z=.33
	S.loft(flap,[Vector4(.038,-.369,.07,.076),Vector4(.014,-.319,.066,.081),
		Vector4(.0,-.226,.026,.071),Vector4(.002,-.16,.032,.076),
		Vector4(0,-.058,.024,.072),Vector4(0,.038,.019,.062)],knitted_hem,.366,.089,24,4)
	for strand in range(-3,4):
		S.loft(flap,[Vector4(.034+strand*.021,-.347,.07,.011),Vector4(.042+strand*.022,-.387,.071,.011),
			Vector4(.047+strand*.024,-.428+cos(strand*3.19)*.008,.079,.005)],knit,1.,.015,7,2)
	head=S.group(figure,"Face",Vector3(0,.247,.0))
	S.loft(head,[Vector4(0,-.208,0,.016),Vector4(.002,-.183,-.002,.146),
		Vector4(-.004,-.132,0,.213),Vector4(.002,-.059,0,.253),Vector4(0,.021,.001,.249),
		Vector4(0,.127,0,.225),Vector4(0,.199,.002,.167),Vector4(0,.226,0,.013)],
		powder,.977,.028,48,5)
	var branch:=S.solid("764231")
	for side in [-1,1]:
		var dot:=S.group(head,"Eye",Vector3(.103*side,.021,.222))
		eyes.append(dot)
		S.sphere(dot,Vector3(.034,.044,.025),Vector3.ZERO,coal,20)
		S.sphere(dot,Vector3.ONE*.009,Vector3(-.008,.015,.023),gleam,10)
		var brow:=S.group(head,"Brow",Vector3(.115*side,.087,.208))
		brows.append(brow)
		S.loft(brow,[Vector4(-.057,0,0,.003),Vector4(-.029,.006,.001,.013),
			Vector4(.017,.006,0,.014),Vector4(.056,-.013,-.001,.002)],twig,1.,.028,8,3)
		brow.rotation.y=side*.429
		S.sphere(head,Vector3(.043,.026,.012),Vector3(.162*side,-.045,.185),blush,16).rotation.y=.65*side
		var elbow:=S.group(figure,"Branch",Vector3(side*.216,-.073,0))
		arms.append(elbow)
		S.loft(elbow,[Vector4(0,0,0,.026),Vector4(.089*side,.021,.0,.022),
			Vector4(.134*side,.058,.01,.016),Vector4(.206*side,.133,.05,.013)],branch,1.,.23,9,3)
		for digit in range(3):
			var dx:=float(digit-1)*.045
			S.loft(elbow,[Vector4(.173*side,.103,.026,.013),
				Vector4((.213+dx)*side,.141,.052,.013),
				Vector4((.232+dx*1.4)*side,.207-absf(dx)*.84,.049,.006)],twig,1.,.117,7,2)
		if id%3!=0:
			S.loft(elbow,[Vector4(.146*side,.081,.026,.034),Vector4(.193*side,.142,.049,.064),
				Vector4(.228*side,.196,.048,.044),Vector4(.241*side,.226,.052,.011)],knit,.87,.055,14)
			S.sphere(elbow,Vector3(.028,.041,.037),Vector3(.153*side,.172,.054),knit,12)
			S.cylinder(elbow,.051,.048,.029,Vector3(.155*side,.092,.029),fleece,14).rotation.z=-.76*side
	carrot=S.group(head,"Carrot",Vector3(0,-.018,.232))
	carrot.rotation=Vector3(1.454,.17*sin(phase)+.147,0)
	S.loft(carrot,[Vector4(0,-.02,0,.057),Vector4(0,.032,0,.049),
		Vector4(.004,.078,0,.036),Vector4(.011,.114,0,.028),Vector4(.025,.194,0,.003)],
		nose,1.,.083,20)
	for i in range(3):
		S.ring(carrot,.044-.007*i,.0025,Vector3(.005*i,.042+i*.03,0),grooves)
	lips=S.group(head,"Mouth",Vector3(0,-.093,.221))
	lips.rotation.x=.345
	voice_mouth=S.group(lips,"Shout")
	S.sphere(voice_mouth,Vector3(.075,.065,.019),Vector3(0,0,.007),coal,22)
	S.sphere(voice_mouth,Vector3(.048,.021,.012),Vector3(0,-.032,.016),tongue,16)
	grin=S.group(lips,"Grin")
	S.loft(grin,[Vector4(-.084,.017,-.003,.003),Vector4(-.039,-.005,.009,.009),
		Vector4(.009,-.011,.011,.011),Vector4(.061,.001,.006,.011),
		Vector4(.092,.033,-.004,.002)],coal,1.,.015,10,4)
	hat(phase,id,knit,jacquard)


func hat(angle:float,id:int,knit:Material,jacquard:Material) -> void:
	cap=S.group(head,"Headwear",Vector3(0,.143,-.009))
	cap.rotation.z=cos(angle)*.112
	if id in [2,6]:
		S.loft(cap,[Vector4(0,-.012,0,.223),Vector4(0,.016,0,.207),
			Vector4(0,.162,0,.192),Vector4(.014,.292,0,.236),Vector4(.015,.308,0,.221),
			Vector4(.015,.343,0,.002)],felt,.98,.012,40)
		S.loft(cap,[Vector4(0,-.022,0,.22),Vector4(0,-.016,0,.322),
			Vector4(0,.016,0,.326),Vector4(0,.026,0,.21)],felt,1.,.024,44)
		S.loft(cap,[Vector4(0,.017,0,.212),Vector4(0,.056,0,.21),Vector4(0,.106,0,.204)],jacquard,.99,.0,36)
		S.ring(cap,.208,.009,Vector3(0,.095,0),bronze)
		S.box(cap,Vector3(.097,.086,.036),Vector3(.093,.062,.189),bronze).rotation.y=.46
		S.box(cap,Vector3(.058,.054,.038),Vector3(.097,.062,.191),felt).rotation.y=.46
	elif id in [1,7,9]:
		S.loft(cap,[Vector4(0,-.026,0,.249),Vector4(0,.117,0,.241),
			Vector4(0,.183,0,.197),Vector4(0,.23,0,.003)],velvet,1.,.041,36)
		for side in [-1,1]:
			var flap:=S.group(cap,"Ear flap",Vector3(.23*side,-.05,0))
			flap.rotation.z=side*.207
			S.loft(flap,[Vector4(0,-.172,0,.008),Vector4(0,-.139,0,.051),
				Vector4(0,-.032,0,.058),Vector4(0,.07,0,.043)],lining,2.18,.057,20)
			S.sphere(flap,Vector3(.039,.132,.11),Vector3(side*.034,-.046,0),knit)
		S.loft(cap,[Vector4(-.225,.014,.114,.051),Vector4(-.14,.036,.186,.079),
			Vector4(.015,.04,.219,.086),Vector4(.146,.036,.184,.079),
			Vector4(.23,.024,.093,.04)],lining,.65,.079,28)
		S.sphere(cap,Vector3(.044,.044,.019),Vector3(0,.036,.281),bronze)
	else:
		S.loft(cap,[Vector4(0,-.022,0,.239),Vector4(0,.061,0,.25),Vector4(-.01,.128,0,.212),
			Vector4(-.043,.197,0,.154),Vector4(-.118,.243,0,.081),Vector4(-.19,.194,0,.016)],
			knit,1.,.071,44)
		S.loft(cap,[Vector4(0,-.047,0,.231),Vector4(0,-.041,0,.254),
			Vector4(0,.016,0,.267),Vector4(0,.075,0,.256),Vector4(0,.086,0,.223)],jacquard,1.,.016,50)
		for y in [-.036,.072]:
			S.ring(cap,.256,.009,Vector3(0,y,0),knit)
		S.sphere(cap,Vector3.ONE*.082,Vector3(-.203,.182,0),fleece)
		for i in range(11):
			var a:=i*TAU/11.
			S.sphere(cap,Vector3.ONE*.029,Vector3(-.203+.067*cos(a),.183+.067*sin(a),.018),fleece,10)


func act(t: float, talking: bool, alarm: float, fallen: bool, cheer: bool) -> void:
	var idle:=t*2.85+phase
	var speak:=1.0 if talking else 0.0
	var yell:=maxf(alarm,1. if fallen else 0.)
	var jump := 0.0
	if cheer:
		jump = maxf(0, sin(t*8.+phase)) * .19
	figure.position.y=.008*sin(idle)+jump+.012*absf(sin(t*18.0))*speak
	figure.rotation.z=sin(idle)*(.031+speak*.07)+sin(31*t+phase)*alarm*.046
	head.rotation.y=.19*sin(idle*.71)+.058*number-.23
	head.rotation.z=.136*cos(idle*.78)+.058*speak*sin(t*19.)
	head.rotation.x=-.075-.19*yell-.111*jump
	grin.visible=not talking and yell<.18
	voice_mouth.visible=not grin.visible
	voice_mouth.scale=Vector3(.91+.16*yell,.16+.78*yell+.63*speak*absf(sin(t*26.)),1.)
	grin.rotation.z=.083*sin(phase+idle)
	grin.scale.x=1.+.17*sin(phase)
	var blink := .09 if fmod(t+number*.39,3.55)<.115 else 1.0
	for k in range(2):
		var side := -1. if k==0 else 1.
		brows[k].rotation.z=side*(.29-.68*yell+.16*sin(phase+idle))
		brows[k].position.y=.083+.018*yell+.009*speak*cos(t*16.)
		eyes[k].scale.y=blink*(1.0+yell*.32)
		arms[k].rotation.z=side*(-.91+.163*sin(idle+k)+1.9*yell+.65*speak+.52*jump*8.)
		arms[k].rotation.x=.36*sin(idle*1.3+k)+speak*.33

