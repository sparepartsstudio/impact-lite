class_name ImpactLiteRunner
extends Node2D
## Does the work behind ImpactLite. Created automatically under the scene tree root.
## Runs on real time, so hit-stop (Engine.time_scale = 0) can't freeze the shake and flashes.

const SHADER := preload("res://addons/impact_lite/impact_lite_flash.gdshader")

var shake_max_offset := 18.0
var shake_frequency := 24.0
var shake_decay := 1.6
var max_numbers := 300
var font: Font = null

var trauma := 0.0
var hitstop_left := 0.0
## For tests: when true, _process does nothing and you call step(dt).
var manual := false

var _noise := FastNoiseLite.new()
var _t := 0.0
var _applied := Vector2.ZERO
var _cam: Camera2D = null
var _has_applied := false       # true while a shake offset of ours is on a camera (which may since have been freed)
var _owns_time := false
var _user_time_scale := 1.0
var _last_usec := 0
var _flashes: Array = []        # [item, material, color, seconds, left]
var _nums: Array = []           # [pos, vel, text, color, size, life, max_life]


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 1000
	z_index = 4000
	z_as_relative = false
	_noise.frequency = 1.0
	_noise.seed = 7


func _ready() -> void:
	_last_usec = Time.get_ticks_usec()


func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	var dt := clampf((now - _last_usec) / 1000000.0, 0.0, 0.1)
	_last_usec = now
	if not manual:
		step(dt)


func _exit_tree() -> void:
	stop_all()


func step(dt: float) -> void:
	# hit-stop
	if hitstop_left > 0.0:
		if not _owns_time:
			_owns_time = true
			_user_time_scale = Engine.time_scale
		Engine.time_scale = 0.0
		hitstop_left -= dt
	elif _owns_time:
		Engine.time_scale = _user_time_scale
		_owns_time = false
	var game_dt := dt * Engine.time_scale
	# shake
	_t += dt
	trauma = maxf(trauma - shake_decay * dt, 0.0)
	var off := Vector2.ZERO
	if trauma > 0.0:
		var k := _t * shake_frequency
		off = Vector2(_noise.get_noise_2d(k, 0.0), _noise.get_noise_2d(0.0, k + 100.0)) * trauma * trauma * shake_max_offset
	_apply_camera(off)
	# flashes
	var i := 0
	while i < _flashes.size():
		var f: Array = _flashes[i]
		f[4] -= dt
		var item: Variant = f[0]
		if f[4] <= 0.0 or not is_instance_valid(item):
			_end_flash(f)
			_flashes.remove_at(i)
			continue
		var k: float = 1.0 - float(f[4]) / float(f[3])
		var a: float = 1.0 if k < 0.35 else 1.0 - (k - 0.35) / 0.65
		(f[1] as ShaderMaterial).set_shader_parameter("flash", a * minf(ImpactLite.flash_scale, 1.0))
		i += 1
	# numbers
	i = 0
	while i < _nums.size():
		var n: Array = _nums[i]
		n[5] -= game_dt
		if n[5] <= 0.0:
			_nums.remove_at(i)
			continue
		n[1] = n[1] + Vector2(0, 280.0 * game_dt)
		n[0] = n[0] + n[1] * game_dt
		i += 1
	queue_redraw()


func add_flash(item: CanvasItem, color: Color, seconds: float) -> void:
	for f in _flashes:
		if f[0] == item:
			f[2] = color; f[3] = seconds; f[4] = seconds
			(f[1] as ShaderMaterial).set_shader_parameter("flash_color", color)
			return
	if item.material != null:
		return                          # leave nodes with their own material alone
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("flash_color", color)
	m.set_shader_parameter("flash", 1.0)
	item.material = m
	_flashes.append([item, m, color, seconds, seconds])


func add_number(at: Vector2, text: String, color: Color, size: float) -> void:
	if _nums.size() >= max_numbers:
		_nums.remove_at(0)
	_nums.append([at, Vector2(randf_range(-40, 40), -170), text, color, size, 0.75, 0.75])


func number_count() -> int:
	return _nums.size()


func flash_count() -> int:
	return _flashes.size()


func stop_all() -> void:
	for f in _flashes:
		_end_flash(f)
	_flashes.clear()
	_nums.clear()
	trauma = 0.0
	hitstop_left = 0.0
	if _owns_time:
		Engine.time_scale = _user_time_scale
		_owns_time = false
	_apply_camera(Vector2.ZERO)
	queue_redraw()


func _end_flash(f: Array) -> void:
	var item: Variant = f[0]
	if is_instance_valid(item) and item.material == f[1]:
		item.material = null


func _apply_camera(off: Vector2) -> void:
	var cam := ImpactLite.camera if ImpactLite.camera != null and is_instance_valid(ImpactLite.camera) else (get_viewport().get_camera_2d() if get_viewport() != null else null)
	# a camera that was freed (a scene change mid-shake) compares equal to null, so it is tracked with
	# its own flag: what was added to it must never be taken off the next camera
	if _has_applied and (not is_instance_valid(_cam) or cam != _cam):
		if is_instance_valid(_cam):
			_cam.offset -= _applied
		_applied = Vector2.ZERO
		_cam = null
		_has_applied = false
	if cam != null:
		cam.offset += off - _applied
		_applied = off
		_cam = cam
		_has_applied = true


## Drops the shake and puts the camera back (used when ImpactLite.reduced_motion is switched on).
func stop_shake() -> void:
	trauma = 0.0
	_apply_camera(Vector2.ZERO)


func _draw() -> void:
	var f := font if font != null else ThemeDB.fallback_font
	for n in _nums:
		var age: float = n[6] - n[5]
		var fs := maxi(int(n[4] * (1.0 + 0.6 * maxf(0.0, 1.0 - age / 0.12))), 6)
		var a := clampf(n[5] / (n[6] * 0.35), 0.0, 1.0)
		var w := f.get_string_size(n[2], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var at: Vector2 = n[0] + Vector2(-w * 0.5, fs * 0.35)
		var c: Color = n[3]
		c.a *= a
		draw_string_outline(f, at, n[2], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0.05, 0.04, 0.08, 0.9 * a))
		draw_string(f, at, n[2], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)
