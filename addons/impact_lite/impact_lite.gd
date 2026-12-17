class_name ImpactLite
extends Object
## Free game feel for 2D Godot 4 games. Four effects, one line each, nothing to set up:
##
##   ImpactLite.shake(0.4)                                  # screen shake (0 to 1)
##   ImpactLite.hitstop(0.06)                               # freeze the game for a moment
##   ImpactLite.flash($Sprite2D)                            # flash a sprite white
##   ImpactLite.number(enemy.global_position, 12)           # floating damage number
##
## Or all of them at once for a typical hit:
##   ImpactLite.hit($Sprite2D, 12)
##
## Want more? The full Impact kit has 22 effects (knockback, squash, sparks, rings, slow motion,
## camera kick, afterimages...), reusable recipes and crowd-safe limits:
## https://spare-parts-studio.itch.io/impact

## Master switch. When false, every call does nothing.
static var enabled := true
## Player settings for your options menu. 0 turns that effect off.
static var shake_scale := 1.0
static var flash_scale := 1.0
static var hitstop_scale := 1.0
## One switch for a "Reduce motion" option: while true the screen never shakes, and a shake that is
## under way stops at once. Flashes, numbers and hit-stop still play. shake_scale is left as it was.
static var reduced_motion := false:
	set(v):
		reduced_motion = v
		if v and _runner != null and is_instance_valid(_runner):
			_runner.stop_shake()
## The camera to shake. Empty = the current Camera2D of the main viewport.
static var camera: Camera2D = null

static var _runner: ImpactLiteRunner = null


## Screen shake. trauma is 0 to 1; the shake is trauma squared and calms down on its own.
static func shake(trauma := 0.4) -> void:
	if enabled and not reduced_motion:
		runner().trauma = clampf(runner().trauma + trauma * shake_scale, 0.0, 1.0)


## Freeze the game for a few frames. Overlapping hit-stops don't add up: the longest wins.
## The game's own Engine.time_scale is given back afterwards.
static func hitstop(seconds := 0.06) -> void:
	if enabled and seconds * hitstop_scale > 0.0:
		runner().hitstop_left = maxf(runner().hitstop_left, seconds * hitstop_scale)


## Flash a sprite (any CanvasItem without its own material) toward a color, keeping its shape.
static func flash(item: CanvasItem, color := Color.WHITE, seconds := 0.12) -> void:
	if enabled and flash_scale > 0.0 and is_instance_valid(item):
		runner().add_flash(item, color, seconds)


## A floating damage number (or any short text) at a world position.
static func number(position: Vector2, amount: Variant, color := Color(1.0, 0.95, 0.85), size := 22.0) -> void:
	if not enabled:
		return
	if amount is float and is_equal_approx(amount, roundf(amount)):
		amount = int(amount)
	runner().add_number(position + Vector2(0, -36), str(amount), color, size)


## A typical hit in one line: flash, number, small shake and a short hit-stop.
static func hit(item: CanvasItem, amount: Variant = null, heavy := false) -> void:
	flash(item)
	var n2 := item as Node2D
	if amount != null and n2 != null:
		number(n2.global_position, amount, Color(1.0, 0.95, 0.85), 26.0 if heavy else 22.0)
	shake(0.35 if heavy else 0.15)
	hitstop(0.07 if heavy else 0.03)


## Stop everything and put the camera, time scale and sprites back the way they were.
static func stop_all() -> void:
	if _runner != null and is_instance_valid(_runner):
		_runner.stop_all()


static func runner() -> ImpactLiteRunner:
	if _runner == null or not is_instance_valid(_runner):
		_runner = ImpactLiteRunner.new()
		_runner.name = "ImpactLiteRunner"
		var tree := Engine.get_main_loop() as SceneTree
		if tree != null:
			tree.root.add_child.call_deferred(_runner)
	return _runner
