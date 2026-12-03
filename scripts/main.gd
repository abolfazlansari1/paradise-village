extends Node2D
const SAVE_PATH := "user://eldoria_save.json"
var player := Vector2(430, 360)
var move_axis := Vector2.ZERO
var joystick_vector := Vector2.ZERO
var day := 1
var season := 0
var minutes := 480
var coins := 45
var energy := 100
var selected_tool := "hoe"
var inventory := {"turnip_seed": 8, "turnip": 0, "wood": 0, "stone": 0}
var plots: Dictionary = {}
var npc_friendship := 0
var quest_stage := 0
var message := "به الدوریا خوش آمدی؛ زمینت منتظر توست."
var message_timer := 5.0
var clock_accumulator := 0.0
var hud_label: Label
var info_label: Label
const SEASONS := ["بهار", "تابستان", "پاییز", "زمستان"]

func _ready() -> void:
	_build_ui()
	_load_game()

func _process(delta: float) -> void:
	var direction := move_axis + joystick_vector
	if direction.length() > 1.0: direction = direction.normalized()
	player += direction * 235.0 * delta
	player.x = clampf(player.x, 120.0, 1120.0)
	player.y = clampf(player.y, 145.0, 650.0)
	clock_accumulator += delta
	if clock_accumulator >= 1.0:
		clock_accumulator = 0.0
		minutes += 2
		if minutes >= 1440:
			minutes = 360
			day += 1
			if day > 28:
				day = 1
				season = (season + 1) % 4
			_grow_crops()
			_save_game()
	if message_timer > 0.0: message_timer -= delta
	_update_hud()
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("#344f3b"))
	for y in range(0,720,48):
		for x in range(0,1280,48):
			draw_rect(Rect2(x,y,47,47),Color("#3b5b42") if ((x/48+y/48)%3==0) else Color("#38553e"))
	draw_rect(Rect2(0,90,1280,95),Color("#927b58"))
	for x in range(0,1280,32): draw_rect(Rect2(x,130+sin(float(x)*0.03)*8,18,3),Color("#b39a70"))
	# Home, roof, windows and door
	draw_rect(Rect2(160,220,230,180),Color("#b58b61"))
	draw_rect(Rect2(145,205,260,50),Color("#634b43"))
	draw_rect(Rect2(250,305,52,95),Color("#594337"))
	draw_rect(Rect2(185,275,42,38),Color("#b8d5c0"))
	draw_rect(Rect2(325,275,42,38),Color("#b8d5c0"))
	# Farm beds
	for gy in range(4):
		for gx in range(6):
			var r := Rect2(495+gx*56,280+gy*56,52,52)
			draw_rect(r,Color("#76583e"))
			draw_rect(Rect2(r.position+Vector2(3,3),r.size-Vector2(6,6)),Color("#8a6848"))
	# Crystal lake
	draw_rect(Rect2(930,245,250,210),Color("#4d91a0"))
	for i in range(7): draw_line(Vector2(950,270+i*25),Vector2(1150,270+i*25),Color("#83c0bc"),2)
	for p in [Vector2(80,300),Vector2(90,470),Vector2(430,560),Vector2(900,560),Vector2(1160,150),Vector2(760,210)]:
		draw_rect(Rect2(p.x-7,p.y+22,14,35),Color("#684a35"))
		draw_circle(p,34,Color("#254a36"))
		draw_circle(p+Vector2(-12,-9),20,Color("#396b45"))
	draw_rect(Rect2(440,108,9,55),Color("#67462f"))
	draw_rect(Rect2(410,108,70,28),Color("#d5bc83"))
	draw_string(ThemeDB.fallback_font,Vector2(417,127),"ELDORIA",HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#493b2b"))
	_draw_crops()
	_draw_character(player,Color("#594b75"),Color("#e5bd91"))
	_draw_character(Vector2(720,230),Color("#71865d"),Color("#d9aa83"))
	draw_string(ThemeDB.fallback_font,Vector2(696,198),"Mira",HORIZONTAL_ALIGNMENT_LEFT,60,14,Color("#fff0c9"))

func _draw_character(p: Vector2, clothes: Color, skin: Color) -> void:
	draw_rect(Rect2(p.x-10,p.y-4,20,24),Color("#d7b47d"))
	draw_rect(Rect2(p.x-12,p.y-17,24,17),clothes)
	draw_rect(Rect2(p.x-9,p.y-26,18,13),skin)
	draw_rect(Rect2(p.x-12,p.y-30,24,7),Color("#b58b55"))
	draw_rect(Rect2(p.x-7,p.y+19,6,9),Color("#443a36"))
	draw_rect(Rect2(p.x+2,p.y+19,6,9),Color("#443a36"))

func _draw_crops() -> void:
	for key in plots:
		var xy := str(key).split(",")
		var gx := int(xy[0]); var gy := int(xy[1])
		var p := Vector2(521+gx*56,306+gy*56)
		var crop: Dictionary = plots[key]
		draw_rect(Rect2(p-Vector2(20,20),Vector2(40,40)),Color("#63472f"))
		if crop.get("watered",false): draw_rect(Rect2(p-Vector2(18,18),Vector2(36,36)),Color("#526d62"))
		if crop.get("planted",false):
			var stage := int(crop.get("stage",0))
			if stage < 3:
				draw_rect(Rect2(p.x-4,p.y-3-stage*3,8,13+stage*5),Color("#6f9c50"))
				draw_circle(p+Vector2(-7,-5-stage*3),7+stage*2,Color("#84b95c"))
				draw_circle(p+Vector2(7,-5-stage*3),7+stage*2,Color("#a4c66b"))
			else:
				draw_circle(p,15,Color("#d8b84e"))
				draw_circle(p+Vector2(-7,-5),7,Color("#e6d17a"))

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position=Vector2(14,12); panel.size=Vector2(360,76)
	panel.add_theme_stylebox_override("panel",_panel_style()); layer.add_child(panel)
	hud_label=Label.new(); hud_label.add_theme_color_override("font_color",Color("#fff0cf")); hud_label.add_theme_font_size_override("font_size",18); panel.add_child(hud_label)
	var notice:=PanelContainer.new()
	notice.position=Vector2(390,12); notice.size=Vector2(490,48); notice.add_theme_stylebox_override("panel",_panel_style()); layer.add_child(notice)
	info_label=Label.new(); info_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; info_label.add_theme_color_override("font_color",Color("#f5e5bd")); notice.add_child(info_label)
	_add_button(layer,"▲",Vector2(92,520),Vector2(58,58),func(): joystick_vector=Vector2(0,-1),func(): joystick_vector=Vector2.ZERO)
	_add_button(layer,"▼",Vector2(92,640),Vector2(58,58),func(): joystick_vector=Vector2(0,1),func(): joystick_vector=Vector2.ZERO)
	_add_button(layer,"◀",Vector2(28,580),Vector2(58,58),func(): joystick_vector=Vector2(-1,0),func(): joystick_vector=Vector2.ZERO)
	_add_button(layer,"▶",Vector2(156,580),Vector2(58,58),func(): joystick_vector=Vector2(1,0),func(): joystick_vector=Vector2.ZERO)
	_add_button(layer,"تعامل",Vector2(1090,600),Vector2(150,68),_interact,func(): pass)
	_add_button(layer,"کیف / فروش",Vector2(1090,520),Vector2(150,58),_show_inventory,func(): pass)
	_add_button(layer,"ذخیره",Vector2(1090,450),Vector2(150,52),_save_game,func(): pass)
	var row:=HBoxContainer.new(); row.position=Vector2(420,635); row.add_theme_constant_override("separation",8); layer.add_child(row)
	for tool in ["hoe","seed","water","harvest"]:
		var b:=Button.new(); b.text={"hoe":"بیل","seed":"بذر","water":"آب","harvest":"برداشت"}[tool]; b.custom_minimum_size=Vector2(92,48); b.pressed.connect(_select_tool.bind(tool)); row.add_child(b)
	_select_tool("hoe")

func _panel_style() -> StyleBoxFlat:
	var s:=StyleBoxFlat.new(); s.bg_color=Color(0.12,0.18,0.14,0.94); s.border_color=Color("#b99a5b"); s.set_border_width_all(2); s.set_corner_radius_all(9); s.content_margin_left=12; s.content_margin_right=12; s.content_margin_top=8; s.content_margin_bottom=8; return s

func _add_button(layer: CanvasLayer, caption: String, pos: Vector2, size: Vector2, down: Callable, up: Callable) -> void:
	var b:=Button.new(); b.text=caption; b.position=pos; b.size=size; b.add_theme_font_size_override("font_size",18); b.button_down.connect(down); b.button_up.connect(up); layer.add_child(b)

func _select_tool(tool: String) -> void:
	selected_tool=tool; message="ابزار انتخاب شد: "+{"hoe":"بیل","seed":"بذر","water":"آب","harvest":"برداشت"}[tool]; message_timer=2.5

func _interact() -> void:
	if player.distance_to(Vector2(720,230))<110:
		npc_friendship+=1; message="میرا: جنگل هر شب زمزمه می‌کند. دوستی: %d"%npc_friendship
		if quest_stage==0: quest_stage=1; message+=" | مأموریت: ۳ شلغم برداشت کن."
		message_timer=5; return
	var gx:=int(round((player.x-521)/56.0)); var gy:=int(round((player.y-306)/56.0))
	if gx<0 or gx>=6 or gy<0 or gy>=4: message="به مزرعه نزدیک شو یا با میرا صحبت کن."; message_timer=3; return
	var key="%d,%d"%[gx,gy]
	var crop:Dictionary=plots.get(key,{"tilled":false,"planted":false,"watered":false,"stage":0,"days":0})
	match selected_tool:
		"hoe": crop.tilled=true; message="خاک آماده کاشت شد."
		"seed":
			if not crop.get("tilled",false): message="اول خاک را با بیل آماده کن."
			elif int(inventory.get("turnip_seed",0))<=0: message="بذر نداری."
			else: inventory.turnip_seed-=1; crop.planted=true; crop.stage=0; crop.days=0; message="بذر شلغم کاشته شد."
		"water":
			if crop.get("planted",false): crop.watered=true; message="محصول آبیاری شد."
			else: message="چیزی برای آبیاری نیست."
		"harvest":
			if crop.get("planted",false) and int(crop.get("stage",0))>=3:
				inventory.turnip=int(inventory.get("turnip",0))+1; crop.planted=false; crop.stage=0; message="شلغم برداشت شد!"
				if quest_stage==1 and int(inventory.turnip)>=3: quest_stage=2; coins+=60; message+=" مأموریت انجام شد؛ ۶۰ سکه جایزه گرفتی."
			else: message="محصول هنوز آماده نیست."
	plots[key]=crop; message_timer=4

func _grow_crops() -> void:
	for key in plots:
		var crop:Dictionary=plots[key]
		if crop.get("planted",false) and crop.get("watered",false):
			crop.days=int(crop.get("days",0))+1; crop.stage=mini(3,int(crop.days)/2); crop.watered=false
		plots[key]=crop
	message="روز تازه‌ای در الدوریا آغاز شد."; message_timer=3

func _show_inventory() -> void:
	var count:=int(inventory.get("turnip",0))
	if count>0: inventory.turnip=count-1; coins+=18; message="یک شلغم فروختی؛ ۱۸ سکه گرفتی."
	else: message="کیف: بذر %d | شلغم %d | چوب %d | سنگ %d"%[int(inventory.get("turnip_seed",0)),count,int(inventory.get("wood",0)),int(inventory.get("stone",0))]
	message_timer=4

func _update_hud() -> void:
	if hud_label: hud_label.text="روز %d | %s | %02d:%02d\nسکه: %d   انرژی: %d"%[day,SEASONS[season],int(minutes/60),minutes%60,coins,energy]
	if info_label: info_label.text=message if message_timer>0 else "نزدیک مزرعه شو؛ ابزار را انتخاب کن و تعامل بزن."

func _save_game() -> void:
	var data={"version":1,"player":[player.x,player.y],"day":day,"season":season,"minutes":minutes,"coins":coins,"energy":energy,"inventory":inventory,"plots":plots,"friendship":npc_friendship,"quest":quest_stage}
	var f:=FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(data)); f.close(); message="بازی ذخیره شد."; message_timer=2.5

func _load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH): return
	var f:=FileAccess.open(SAVE_PATH,FileAccess.READ)
	if not f: return
	var data:Variant=JSON.parse_string(f.get_as_text()); f.close()
	if typeof(data)!=TYPE_DICTIONARY or int(data.get("version",0))!=1: message="ذخیره نامعتبر است؛ بازی تازه آغاز شد."; return
	player=Vector2(float(data.player[0]),float(data.player[1])); day=int(data.get("day",1)); season=int(data.get("season",0)); minutes=int(data.get("minutes",480)); coins=int(data.get("coins",45)); energy=int(data.get("energy",100)); inventory=data.get("inventory",inventory); plots=data.get("plots",{}); npc_friendship=int(data.get("friendship",0)); quest_stage=int(data.get("quest",0)); message="ذخیره قبلی بارگذاری شد."

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_W,KEY_UP: move_axis.y=-1
			KEY_S,KEY_DOWN: move_axis.y=1
			KEY_A,KEY_LEFT: move_axis.x=-1
			KEY_D,KEY_RIGHT: move_axis.x=1
			KEY_E: _interact()
			KEY_1: _select_tool("hoe")
			KEY_2: _select_tool("seed")
			KEY_3: _select_tool("water")
			KEY_4: _select_tool("harvest")
	if event is InputEventKey and not event.pressed:
		match event.keycode:
			KEY_W,KEY_UP: if move_axis.y<0: move_axis.y=0
			KEY_S,KEY_DOWN: if move_axis.y>0: move_axis.y=0
			KEY_A,KEY_LEFT: if move_axis.x<0: move_axis.x=0
			KEY_D,KEY_RIGHT: if move_axis.x>0: move_axis.x=0
