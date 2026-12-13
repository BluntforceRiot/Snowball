extends RefCounted
## Alternate characters share the landing step, swing and costume materials.
## Build each one on first use, then keep the finished meshes for fast changes.
const S=preload("res://src/sculpt.gd")
var face:Node3D
var outfit:Node3D
var tiara:Node3D
var ears:Array[Node3D]=[]
var beacon:StandardMaterial3D
var dark:=S.solid("291728",.35)
var gleam:=S.lit("fffbe4",.74)
var snow:=S.solid("fff3df",.4)


func build(p,id:int)->void:
	face=S.group(p.torso,"Mrs Claus" if id==1 else "Rudolph",p.head.position)
	outfit=S.group(p.torso,"Overcoat")
	tiara=p.crown.duplicate()
	face.add_child(tiara)
	var pivots:Array=[tiara]
	if id==1:
		face.position.y+=.045
		mrs(p)
		tiara.position=Vector3(0,.217,.029)
		tiara.rotation.x=-.2
		tiara.scale=Vector3.ONE*.924
	else:
		face.position.y+=.013
		rudolph(p)
		tiara.position=Vector3(0,.189,0)
		tiara.scale=Vector3.ONE*.829
		pivots.append_array(ears)
	for ear in ears:
		S.bake(ear,[])
	S.bake(face,pivots)
	S.bake(outfit,[])


func show_character(on:bool)->void:
	face.visible=on
	outfit.visible=on


func animate(p,t:float)->void:
	face.rotation=p.head.rotation
	face.rotation.x+=.068
	if beacon:
		beacon.emission_energy_multiplier=.54+.19*sin(t*3.8)
	for i in range(ears.size()):
		var flick:=pow(maxf(0.,sin(t*2.24+i*.7)),12.)
		ears[i].rotation.z=(-1. if i==0 else 1.)*(.192+.05*sin(t*3.)+.21*flick)


func eye(at:Vector3,radius:float,side:float,iris:Material)->void:
	var e:=S.group(face,"Eye",at)
	e.scale=Vector3.ONE*radius
	e.rotation.y=-side*.29
	S.sphere(e,Vector3(.94,1.,.54),Vector3.ZERO,snow,24)
	S.sphere(e,Vector3(.7,.85,.42),Vector3(0,.009,-.245),iris,24)
	S.sphere(e,Vector3(.473,.61,.34),Vector3(0,.017,-.43),dark,24)
	S.sphere(e,Vector3.ONE*.179,Vector3(-.16,.285,-.727),gleam,12)
	S.sphere(e,Vector3.ONE*.076,Vector3(.226,-.17,-.742),gleam,10)
	S.loft(e,[Vector4(-.83*side,.17,-.13,.035),Vector4(-.44*side,.79,-.27,.095),
		Vector4(.27*side,.98,-.26,.145),Vector4(.82*side,.58,-.139,.162),
		Vector4(1.25*side,.73,-.09,.017)],dark,.8,0.,12)


func mrs(p)->void:
	var silk:=S.fabric("f2e3cd",.008)
	var silver:=S.fabric("bcaeb1",.005)
	var white:=S.fabric("fff5e4",.006)
	var cheeks:=S.solid("f48569")
	var berry:=S.solid("a2183a",.28)
	var iris:=S.solid("267075",.23)
	# Soft jawline, upturned smile, half-moon readers and small pearl drops.
	S.loft(face,[Vector4(0,-.238,-.077,.025),Vector4(0,-.208,-.075,.126),
		Vector4(0,-.139,-.05,.201),Vector4(0,-.051,-.04,.253),
		Vector4(0,.109,-.026,.247),Vector4(0,.216,0,.178),Vector4(0,.251,0,.008)],p.skin,.921,0.,64)
	S.loft(face,[Vector4(-.09,-.088,-.25,.003),Vector4(-.054,-.116,-.25,.015),
		Vector4(0,-.13,-.249,.02),Vector4(.055,-.115,-.249,.013),Vector4(.093,-.082,-.248,.002)],berry,.88,0.,16)
	S.loft(face,[Vector4(-.061,-.102,-.256,.002),Vector4(0,-.117,-.264,.01),
		Vector4(.06,-.099,-.255,.001)],snow,.8,0.,10)
	S.sphere(face,Vector3(.052,.042,.048),Vector3(0,-.043,-.269),cheeks,24)
	S.bar(face,Vector3(-.04,-.002,-.309),Vector3(.04,-.002,-.309),.007,p.brass)
	for side in [-1.,1.]:
		S.sphere(face,Vector3(.045,.058,.037),Vector3(.239*side,-.022,-.082),p.skin)
		S.sphere(face,Vector3.ONE*.023,Vector3(.254*side,-.059,-.115),p.brass)
		S.sphere(face,Vector3(.023,.034,.024),Vector3(.254*side,-.101,-.116),white)
		S.sphere(face,Vector3(.059,.032,.021),Vector3(side*.156,-.054,-.224),cheeks).rotation.y=-.59*side
		eye(Vector3(.103*side,.022,-.244),.043,side,iris)
		S.loft(face,[Vector4(.044*side,.077,-.252,.008),Vector4(.086*side,.095,-.241,.017),
			Vector4(.143*side,.095,-.211,.012),Vector4(.182*side,.077,-.177,.002)],silver,.9,0.,15)
		var rim:=S.ring(face,.079,.007,Vector3(side*.107,-.01,-.296),p.brass)
		rim.rotation=Vector3(PI/2,-.193*side,.0)
		rim.scale=Vector3(1.12,1.,.84)
		S.bar(face,Vector3(.189*side,.015,-.285),Vector3(.248*side,.04,-.079),.007,p.brass)
		S.sphere(face,Vector3(.012,.012,.011),Vector3(.189*side,.015,-.286),p.brass)
	# A swept silver updo with a coiled bun and braided edges.
	S.sphere(face,Vector3(.298,.275,.293),Vector3(0,.081,.082),silver,36)
	for i in range(17):
		var a:float=-2.07+i*.259
		var wave:=S.group(face,"Wave")
		wave.rotation.y=a
		S.loft(wave,[Vector4(.0,-.158,.171,.012),Vector4(-.029,-.077,.243,.057),
			Vector4(-.026,.066,.3,.065),Vector4(.012,.195,.27,.059),
			Vector4(.021,.311,.154,.027)],silk if i%3 else white,.84,.085,21,3)
	for side in [-1.,1.]:
		for i in range(4):
			var d:=.038*i
			S.loft(face,[Vector4(-.048*side,.189+d,-.163,.041),Vector4(.063*side,.175+d,-.211+d*.78,.068),
				Vector4(.197*side,.124+d,-.154+d*.96,.062),Vector4(.25*side,.07+d,-.092+d*1.15,.041),
				Vector4(.25*side,-.012+d,-.105+d*1.3,.004)],white if i==1 else silk,.82,.102,24,4)
	var bun:=S.group(face,"Chignon",Vector3(0,.333,.14))
	bun.rotation.x=.37
	S.sphere(bun,Vector3(.23,.189,.211),Vector3.ZERO,silver,32)
	for i in range(15):
		var twist:=S.group(bun,"Twist")
		twist.rotation.y=i*TAU/15.
		S.loft(twist,[Vector4(-.07,-.136,.091,.028),Vector4(-.036,-.047,.187,.061),
			Vector4(.012,.072,.187,.054),Vector4(.059,.144,.071,.052),
			Vector4(.098,.136,0,.019)],white if i%3==1 else silk,.87,.13,18)
	S.ring(bun,.215,.042,Vector3(0,-.078,0),p.scarlet)
	S.ring(bun,.248,.007,Vector3(0,-.067,0),p.brass)
	# A wired velvet bow, pearl pin, holly leaves and three berries.
	for side in [-1.,1.]:
		S.loft(bun,[Vector4(.008*side,-.08,.224,.027),Vector4(.117*side,-.067,.266,.069),
			Vector4(.179*side,-.046,.25,.074),Vector4(.184*side,-.024,.198,.044),
			Vector4(.031*side,-.079,.193,.018)],p.scarlet,.51,.11,23)
		S.loft(bun,[Vector4(0,-.087,.234,.033),Vector4(.093*side,-.158,.266,.05),
			Vector4(.159*side,-.238,.303,.068),Vector4(.175*side,-.286,.309,.029)],p.trim,.23,.04,17)
	S.sphere(bun,Vector3.ONE*.056,Vector3(0,-.081,.274),p.brass)
	S.sphere(bun,Vector3.ONE*.033,Vector3(0,-.086,.32),p.gem)
	for i in range(3):
		var leaf:=S.group(face,"Holly",Vector3(-.216,.207,-.157))
		leaf.rotation.z=-.58+i*.94
		S.loft(leaf,[Vector4(0,0,0,.012),Vector4(.014,.072,.0,.048),
			Vector4(.032,.142,.019,.001)],p.forest,.27,.22,14)
		S.sphere(face,Vector3.ONE*.034,Vector3(-.225+.034*cos(i*2.),.211+.029*sin(i*2.),-.18),berry)
	# A longer, flared skirt with a patterned band and scalloped hem.
	S.loft(outfit,[Vector4(0,-.29,0,.481),Vector4(0,-.237,0,.518),
		Vector4(0,-.154,0,.5),Vector4(0,-.059,0,.442),Vector4(0,.018,0,.372)],p.red,.907,.034,84,5)
	S.loft(outfit,[Vector4(0,-.361,0,.526),Vector4(0,-.301,0,.558),
		Vector4(0,-.223,0,.548),Vector4(0,-.201,0,.468)],p.trim,.908,.018,84)
	S.loft(outfit,[Vector4(0,-.372,0,.474),Vector4(0,-.359,0,.561),
		Vector4(0,-.315,0,.578),Vector4(0,-.291,0,.502)],p.fur,.912,.027,84)
	S.sphere(outfit,Vector3(.057,.073,.038),Vector3(0,.415,-.423),p.brass)
	S.sphere(outfit,Vector3(.041,.055,.034),Vector3(0,.415,-.439),p.gem)


func rudolph(p)->void:
	var sable:=S.fabric("81401f",.006)
	var russet:=S.fabric("bd612e",.004)
	var honey:=S.fabric("ea9e56",.003)
	var cream:=S.fabric("ffe5bd",.005)
	var blush:=S.solid("de8070")
	var velvet:=S.solid("681d19",.33)
	beacon=S.lit("ff0d16",.62)
	beacon.roughness=.19
	var frost:=S.lit("80ffd9",.86)
	var cobalt:=S.solid("10577a",.3,.26)
	var aqua:=S.lit("1bb5c9",.27)
	# A tapered cheek line, soft muzzle and broad ink-blue nose.
	S.loft(face,[Vector4(0,-.229,-.049,.055),Vector4(0,-.167,-.049,.192),
		Vector4(0,-.047,-.008,.284),Vector4(0,.143,0,.246),
		Vector4(0,.241,.018,.142),Vector4(0,.273,.019,.035)],russet,1.,.019,55)
	S.sphere(face,Vector3(.169,.112,.178),Vector3(0,-.131,-.238),cream,36)
	S.sphere(face,Vector3(.088,.085,.082),Vector3(0,-.072,-.402),beacon,36)
	S.sphere(face,Vector3(.023,.016,.011),Vector3(.023,-.039,-.474),gleam,12)
	S.sphere(face,Vector3.ONE*.009,Vector3(.051,-.06,-.471),gleam,10)
	S.loft(face,[Vector4(-.063,-.175,-.388,.004),Vector4(0,-.19,-.391,.011),
		Vector4(.062,-.178,-.387,.009),Vector4(.117,-.134,-.366,.002)],dark,1.,0.,14)
	for side in [-1.,1.]:
		eye(Vector3(side*.129,.028,-.216),.083,side,dark)
		S.loft(face,[Vector4(.072*side,.123,-.214,.007),Vector4(.12*side,.159,-.184,.021),
			Vector4(.162*side,.16,-.151,.02),Vector4(.209*side,.111,-.138,.001)],sable,1.,.05,14)
		for j in range(3):
			S.sphere(face,Vector3.ONE*(.015-j*.003),Vector3((.202+j*.021)*side,-.039+j*.022,-.211+j*.021),cream,12)
		var ear:=S.group(face,"Velvet ear",Vector3(.191*side,.132,.046))
		ears.append(ear)
		S.loft(ear,[Vector4(0,0,0,.041),Vector4(.127*side,.05,0,.103),
			Vector4(.24*side,.108,.022,.074),Vector4(.327*side,.166,.026,.002)],russet,.48,.058,26)
		S.loft(ear,[Vector4(.041*side,.01,-.039,.005),Vector4(.154*side,.067,-.034,.069),
			Vector4(.279*side,.143,-.011,.002)],blush,.29,.04,22)
		for j in range(2):
			S.loft(face,[Vector4(.157*side,-.117-j*.039,.142,.018),Vector4(.224*side,-.069-j*.041,.083,.061),
				Vector4((.313-j*.029)*side,-.067-j*.071,.064,.002)],honey,.89,.161,16)
		# Branching polished antlers fade from midnight blue to aurora tips.
		S.loft(face,[Vector4(.124*side,.144,.023,.067),Vector4(.168*side,.26,.041,.048),
			Vector4(.284*side,.333,.071,.044),Vector4(.381*side,.371,.105,.036),
			Vector4(.455*side,.427,.114,.028)],cobalt,.93,.02,21)
		S.ring(face,.059,.014,Vector3(.16*side,.236,.034),p.brass).rotation.z=-.48*side
		for j in range(3):
			var tip:=Vector3((.18+.137*j)*side,.503+.049*j,.069+.025*j)
			var base:=Vector3((.213+.119*j)*side,.293+.056*j,.058+.027*j)
			var mid:=base.lerp(tip,.57)+Vector3(.043*side,0,.013)
			S.loft(face,[Vector4(base.x,base.y,base.z,.037),Vector4(mid.x,mid.y,mid.z,.03),
				Vector4(tip.x,tip.y-.031,tip.z,.016)],aqua,.95,0.,18)
			S.loft(face,[Vector4(mid.x,mid.y-.009,mid.z,.031),Vector4(tip.x,tip.y-.033,tip.z,.017),
				Vector4(tip.x-.027*side,tip.y+.036,tip.z-.031,.001)],frost,.98,0.,16)
		S.ring(face,.037,.009,Vector3(side*.391,.336,.106),p.brass).rotation.x=PI/2.
		S.sphere(face,Vector3(.034,.047,.034),Vector3(side*.394,.28,.105),p.brass)
		S.sphere(face,Vector3.ONE*.016,Vector3(side*.394,.237,.105),velvet,12)
	# Swept forelock, painted nape and a striped racing scarf.
	for j in range(5):
		var x:float=(j-2)*.048
		S.loft(face,[Vector4(x,.182,.042,.048),Vector4(x,.245,-.053,.062),
			Vector4(x+.029,.237,-.138,.051),Vector4(x+.081,.143+.024*sin(j),-.187,.001)],
			honey if j%2 else sable,.97,.08,17)
		S.loft(face,[Vector4(x,.186,.121,.037),Vector4(x,.056,.238,.067),
			Vector4(x-.038,-.117,.244,.042),Vector4(x-.074,-.191,.219,.003)],sable,.91,.062,18)
	for j in range(7):
		var d:float=(j-3.)*.05
		var tip:float=.22+.75*absf(d)
		S.loft(outfit,[Vector4(d,.542,-.332,.036),Vector4(d,.459,-.376,.062),
			Vector4(d*.78,.366,-.377,.054),Vector4(d*.58,tip,-.368,.005)],cream,.75,.132,18,3)
	S.loft(outfit,[Vector4(0,.467,0,.331),Vector4(0,.512,0,.436),Vector4(0,.583,0,.402),
		Vector4(0,.674,0,.319),Vector4(0,.68,0,.205)],p.trim,.97,.056,64,4)
	for i in range(2):
		S.ring(outfit,.432-.023*i,.012,Vector3(0,.532+i*.044,0),p.brass).scale.z=.955
	S.sphere(outfit,Vector3(.091,.099,.083),Vector3(0,.482,-.424),p.brass)
	S.ring(outfit,.092,.009,Vector3(0,.476,-.424),p.antique)
	S.sphere(outfit,Vector3(.015,.019,.011),Vector3(0,.446,-.5),velvet)
	S.bar(outfit,Vector3(0,.441,-.502),Vector3(0,.472,-.512),.006,velvet)
	S.loft(outfit,[Vector4(0,-.139,.389,.073),Vector4(.054,-.189,.492,.086),
		Vector4(.107,-.113,.531,.059),Vector4(.119,-.062,.519,.003)],cream,1.,.133,21)
