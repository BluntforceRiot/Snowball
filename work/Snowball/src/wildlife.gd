extends Node3D
## A hare and a pine marten race for a carrot. A jay gets the last word.
const S=preload("res://src/sculpt.gd")
var cream:=S.fabric("fff1d9",.004)
var black:=S.solid("181429",.29)
var rust:=S.fabric("69352d",.005)
var orange:=S.solid("fc7b20")
var blue:=S.solid("2887ca")
var iris:=S.solid("203a86")
var pink:=S.solid("f8a5a7")
var hare:Node3D
var marten:Node3D
var jay:Node3D
var snack:Node3D
var wings:Array[Node3D]=[]
var animal:Node3D
var event:=0
var squish:=-1.
var grabbed:=false
var paws:Array[Node3D]=[]
var ears:Array[Node3D]=[]
var hit_x:=0.


func build(parent: Node3D) -> void:
	name="Crossing"
	parent.add_child(self)
	hare=S.group(self,"Snowshoe hare")
	marten=S.group(self,"Pine marten")
	jay=S.group(self,"Blue jay")
	snack=S.group(self,"The loot")
	var carrot:=S.cylinder(snack,.01,.066,.289,Vector3.ZERO,orange)
	carrot.rotation.z=-1.2
	var leaf:=S.solid("55c54b")
	for i in range(-1,2):
		S.bar(snack,Vector3(.14,.06,0),Vector3(.22,.13+i*.059,0),.019,leaf)
	for runner in [hare,marten]:
		var rabbit:bool=runner==hare
		var coat:Material=cream if rabbit else rust
		S.loft(runner,[Vector4(-.323,.193,0,.021),Vector4(-.259,.209,0,.126),
			Vector4(-.126,.211,0,.165),Vector4(.019,.21,0,.129),
			Vector4(.121,.266,0,.107),Vector4(.17,.321,0,.047)],coat,.93,.035,28,4)
		var scarf:=S.fabric("df2544" if rabbit else "327fd0",.003,true,12.)
		S.loft(runner,[Vector4(.038,.201,0,.129),Vector4(.064,.219,0,.142),
			Vector4(.091,.247,0,.142),Vector4(.099,.259,0,.125)],scarf,.96,0.,24)
		S.loft(runner,[Vector4(.008,.289,.056,.037),Vector4(-.091,.373,.06,.045),
			Vector4(-.184,.381,.064,.053),Vector4(-.246,.423,.061,.04)],scarf,.49,.019,14)
		S.sphere(runner,Vector3(.13,.117,.121),Vector3(-.192,.163,0),coat)
		S.sphere(runner,Vector3(.162,.166,.155),Vector3(.151,.311,0),coat)
		S.sphere(runner,Vector3(.091,.062,.092),Vector3(.253,.293,0),cream)
		S.sphere(runner,Vector3(.037,.025,.037),Vector3(.326,.314,0),pink if rabbit else black)
		for side in [-1,1]:
			S.sphere(runner,Vector3(.024,.036,.022),Vector3(.231,.353,.119*side),black,16)
			S.sphere(runner,Vector3.ONE*.008,Vector3(.243,.366,.135*side),cream,10)
			for k in range(3):
				S.bar(runner,Vector3(.293,.281,.058*side),Vector3(.309-k*.028,.26+.019*k,.182*side),.002,cream,5)
			var paw:=S.group(runner,"Hind paw",Vector3(-.171,.179,.085*side))
			paws.append(paw)
			S.sphere(paw,Vector3(.086,.114,.079),Vector3(0,-.026,0),coat)
			S.sphere(paw,Vector3(.128,.051,.059),Vector3(.048,-.121,0),coat)
			var fore:=S.group(runner,"Paw",Vector3(.095,.181,.071*side))
			paws.append(fore)
			S.sphere(fore,Vector3(.053,.068,.044),Vector3(0,-.041,0),coat)
			S.sphere(fore,Vector3(.088,.049,.05),Vector3(.046,-.111,0),cream)
			var ear:=S.group(runner,"Ear",Vector3(.134,.429,.082*side))
			ears.append(ear)
			ear.rotation.z=.393-.25*side
			if rabbit:
				S.sphere(ear,Vector3(.062,.18,.041),Vector3(0,.12,0),cream)
				S.sphere(ear,Vector3(.033,.148,.013),Vector3(.012,.137,.032*side),pink)
			else:
				S.sphere(ear,Vector3(.064,.078,.043),Vector3.ZERO,rust)
		if rabbit:
			S.sphere(runner,Vector3.ONE*.097,Vector3(-.317,.237,0),cream)
		else:
			S.sphere(runner,Vector3(.224,.083,.077),Vector3(-.415,.217,0),rust).rotation.z=-.52
			S.sphere(runner,Vector3(.134,.08,.078),Vector3(-.558,.297,0),black).rotation.z=-.52
	S.sphere(jay,Vector3(.246,.142,.124),Vector3(0,0,0),blue)
	S.sphere(jay,Vector3(.193,.106,.126),Vector3(0,-.039,0),cream)
	S.sphere(jay,Vector3.ONE*.127,Vector3(-.158,.124,0),blue)
	S.cylinder(jay,.071,0.,.153,Vector3(-.094,.243,0),iris).rotation.z=-.51
	S.cylinder(jay,.048,0.,.167,Vector3(-.322,.106,0),black).rotation.z=PI*.5
	S.sphere(jay,Vector3(.222,.042,.071),Vector3(.266,.038,0),iris).rotation.z=.32
	for side in [-1,1]:
		S.sphere(jay,Vector3(.079,.055,.031),Vector3(-.187,.114,.096*side),cream,16)
		S.sphere(jay,Vector3(.089,.018,.019),Vector3(-.185,.149,.114*side),iris,16).rotation.z=.11
		S.sphere(jay,Vector3.ONE*.028,Vector3(-.215,.147,.127*side),black,16)
		S.sphere(jay,Vector3.ONE*.007,Vector3(-.22,.151,.151*side),cream,10)
		S.loft(jay,[Vector4(-.099,.169,.041*side,.04),Vector4(-.061,.228,.038*side,.034),
			Vector4(.056,.27,.03*side,.001)],blue,1.,.022,10)
		var wing:=S.group(jay,"Wing",Vector3(0,.041,0))
		for i in range(5):
			var feather:=S.group(wing,"Feather",Vector3(i*.061-.063,.0,.098*side))
			feather.rotation.y=side*(i*.145+.095)
			S.loft(feather,[Vector4(0.,0.,0.,.02),Vector4(.014,.013,.124*side,.054),
				Vector4(.014,.004,(.294-i*.016)*side,.038),
				Vector4(.035,-.008,(.361-i*.022)*side,.006)],iris if i%2==0 else blue,.52,.018,12)
			S.sphere(feather,Vector3(.045,.026,.014),Vector3(.017,.005,(.254-i*.018)*side),cream,10)
		wings.append(wing)
	reset(0)


func reset(kind:int)->void:
	event=kind
	visible=false
	squish=-1.
	hit_x=0.
	grabbed=false
	hare.visible=kind==1
	marten.visible=kind==2
	animal=hare if kind==1 else marten
	animal.scale=Vector3.ONE


func race(t:float,ball:Vector3,fx:Node) -> void:
	if event==0 or t>2.28:
		visible=false
		return
	visible=true
	var z:=-2.46
	var run:=t-.505
	var x:=run*6.74
	for i in range(paws.size()):
		paws[i].rotation.z=sin(t*21.+i*.69)*(.56 if i%2==0 else -.78)
	for i in range(ears.size()):
		ears[i].rotation.z=.42+.135*sin(t*22.)+.183*(1-i%2*2)
	animal.position=Vector3(x,.15*absf(sin(t*18.)),z)
	animal.rotation.z=.19*sin(t*18.)
	if squish<0 and absf(ball.z-z)<.35 and absf(ball.x-x)<.564:
		squish=t
		hit_x=x
		fx.play("boing",-5.,1.27)
	if squish>=0:
		var elapsed:=t-squish
		var squash:=smoothstep(.21,.064,absf(elapsed-.165))
		animal.scale=Vector3(1.+.54*squash,1.-.85*squash,1.+.27*squash)
		animal.position.x=hit_x+maxf(0,elapsed-.39)*3.96
		animal.position.y=maxf(0.,sin((elapsed-.282)*6.6)*.632)
		animal.rotation.z=TAU*smoothstep(.289,.771,elapsed)
	# The jay dives for a carrot. On a direct hit the springing hare comes
	# along too. Keep the ear attached to the beak as the bird banks away.
	var carry:=event==1 and squish>=0.
	var flight:=t-.674
	var lift:=smoothstep(.0,.246,flight)
	var swoop:=minf(1.8,flight*flight*13.)
	if carry:
		var px:=.47+hit_x-6.19*flight
		var py:=.154+.871*lift+swoop*.49+.05*sin(lift*PI)
		jay.position=Vector3(px,py,z+.029)
	else:
		jay.position=Vector3(.36-flight*7.99,.517+swoop,z+.493)
	jay.rotation.z=-.41*clampf(flight*4.,-1.,1.)
	wings[0].rotation.x=1.1*sin(t*31.)
	wings[1].rotation.x=-wings[0].rotation.x
	if flight>=0 and not grabbed:
		fx.play("chirp",-7.)
		grabbed=true
	var beak:Vector3=jay.position+jay.basis*Vector3(-.378,.102,0.)
	if carry and grabbed:
		animal.scale=Vector3(1.54-.54*lift,.15+.85*lift+.104*sin(PI*lift),1.24-.24*lift)
		animal.rotation.z=.107+.253*lift*sin(17.*t)
		var ear_tip:=Vector3(.043,.714,.042)
		animal.position=beak-animal.basis*ear_tip
		snack.position=animal.position+animal.basis*Vector3(.331,.299,.019)
		snack.rotation.z=animal.rotation.z+.69
	elif grabbed:
		snack.position=beak
		snack.rotation.z=t*2.71
	else:
		snack.position=Vector3(0,.09+(.08 if carry else .502)*smoothstep(.482,.674,t),z+(.0 if carry else .493))
		snack.rotation.z=-.41+t*3.281
