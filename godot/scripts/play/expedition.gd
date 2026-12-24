class_name Expedition
extends Node3D
## Una zona che si gioca: tiene insieme le regole della battaglia, il palco, i comandi, la telecamera e l'interfaccia.

## La zona da aprire: «forest» o un piano, «tana@1».
@export var zone: String = "forest"

var sheet: HeroSheet
var stage: ArtStage
var battle: Battle
var flow := TimeFlow.new()
var controls: HeroControls
var director: CameraDirector
var hero_view: HeroView
var battle_view: BattleView
var interface: ArtInterface
var _direction := WorkshopDirection.new()
var _shown_sheet := Vector4.ZERO


func _ready() -> void:
	add_to_group(PhotoMode.BUSY_GROUP)
	var line := CommandLine.of_game()
	zone = line.text("zona", zone)
	if sheet == null:
		sheet = HeroSheet.newborn()
	sheet.life = sheet.life_max()
	_open_zone()
	remove_from_group(PhotoMode.BUSY_GROUP)


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	VoxelLook.open_view(Vector3.ZERO, 0.0)


func _open_zone() -> void:
	var plan: DungeonFloor = null
	if FoeSetting.DUNGEON_MARK in zone:
		plan = DungeonGenerator.new(DungeonData.from_tables(zone.get_slice("@", 0))).generate(zone.get_slice("@", 1).to_int(), 0)
	stage = ArtStage.live(zone, plan)
	add_child(stage)
	var grid: TileGrid = plan.grid if plan != null else stage.zone.grid
	var start: Vector2i = grid.free_near(plan.arrival if plan != null else stage.zone.spawn)
	battle = Battle.new(grid, sheet, Vector2(start) + Vector2(0.5, 0.5), SeededRandom.new(randi()))
	battle.is_dungeon = plan != null
	battle.setting = FoeSetting.new(zone, sheet.level, 0, sheet.difficulty)
	_populate(plan)
	stage.hero = VoxelFigure.new(VoxelModel.named("personaggi/eroe"), 7)
	stage.world.add_child(stage.hero)
	hero_view = HeroView.new(battle.hero, stage.hero)
	stage.focus = stage.hero.position
	stage.camera.focus = stage.focus
	_direction.dress(stage)
	interface = _direction.interface(sheet, stage)
	add_child(interface)
	interface.visible = not CommandLine.of_game().has("senza-interfaccia")
	interface.bag_toggled.connect(_on_bag_toggled)
	var floaters := Floaters.new(stage.camera)
	battle_view = BattleView.new(battle, zone, hero_view, floaters)
	battle_view.ground = Color("5f7a3a") if plan == null else Color("7a5a3c")
	stage.world.add_child(battle_view)
	interface.root.add_child(FoePlates.new(stage.camera, battle_view))
	interface.root.add_child(floaters)
	interface.root.move_child(floaters, 0)
	interface.root.move_child(interface.root.get_child(-1), 0)
	battle.happened.connect(_on_event)
	director = CameraDirector.new(stage.camera, battle)
	add_child(director)
	controls = HeroControls.new(battle.hero, stage.camera)
	add_child(controls)
	for foe: Foe in battle.foes:
		battle_view.view_of(foe)


func _populate(plan: DungeonFloor) -> void:
	if plan != null:
		var everyone: Array[DungeonFloor.Placement] = plan.enemies.duplicate()
		if plan.boss != null:
			everyone.append(plan.boss)
		for who: DungeonFloor.Placement in everyone:
			_spawn(who.id, Vector2(who.cell) + Vector2(0.5, 0.5))
		return
	for who: ZoneData.Entity in stage.zone.entities:
		if who.kind == ZoneData.ENEMY:
			_spawn(who.enemy, who.at)


func _spawn(kind: String, at: Vector2) -> void:
	var foe: Foe = battle.setting.make(kind)
	foe.at = at
	foe.facing = Vector2.from_angle(hash(at) % 628 * 0.01)
	battle.add_foe(foe)


func _process(delta: float) -> void:
	# delta è già rallentato dal fermo immagine: il tempo vero è quello di prima.
	var real: float = delta / maxf(Engine.time_scale, 0.001)
	if not interface.bag_open:
		for i: int in flow.advance(real):
			battle.step()
			battle_view.after_step()
		Engine.time_scale = flow.pace
		battle_view.show_all(flow.between(), delta)
	director.follow(real, stage.hero.position)
	VoxelLook.open_view(stage.hero.position + Vector3.UP * 0.8, 0.0 if director.is_held else 1.9)
	stage.focus = stage.hero.position
	_refresh_hud()


func _on_bag_toggled(open: bool) -> void:
	Engine.time_scale = 1.0
	controls.is_enabled = not open
	director.is_held = open


func _on_event(event: BattleEvent) -> void:
	match event.kind:
		&"slow":
			flow.slow(event.scale, event.seconds)
			if event.direction != Vector2.ZERO:
				director.kick(event.direction, 0.34 if event.is_strong else 0.2)
		&"hit":
			if event.is_strong or event.is_critical:
				director.shake(0.05 if event.is_critical else 0.035)
		&"hero_hurt":
			director.kick(event.direction, 0.3)
			director.shake(0.07)
		&"mark_burst", &"burst":
			director.shake(0.08)


## L'HUD si ridisegna solo quando cambia qualcosa che si vede.
func _refresh_hud() -> void:
	var now := Vector4(sheet.life, snappedf(sheet.stamina, 2.0), sheet.potions, sheet.level + sheet.life_max() * 0.001)
	if now != _shown_sheet:
		_shown_sheet = now
		interface.refresh_hud()
