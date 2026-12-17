extends Node2D
## Impact Lite demo. Space or click: hit. H: heavy hit. J: juice on/off.

const BG := Color("1b1825")
const YELLOW := Color("ffc940")
const CREAM := Color("f6f1e7")
const MUTED := Color("aaa4b9")
const FULL_URL := "https://spare-parts-studio.itch.io/impact"

var dummy: Sprite2D
var player: Sprite2D
var hp := 100.0
var _banner: Label


func _ready() -> void:
	RenderingServer.set_default_clear_color(BG)
	var cam := Camera2D.new()
	cam.position = Vector2(640, 360)
	add_child(cam)
	cam.make_current()
	player = _sprite(ImpactLiteDemoArt.creature(Color("5aa9e6"), 0, 96), Vector2(420, 400))
	dummy = _sprite(ImpactLiteDemoArt.creature(Color("e8555f"), 0, 96), Vector2(760, 400))
	dummy.scale = Vector2.ONE * 1.3
	_build_ui()


func _sprite(tex: Texture2D, at: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.position = at
	add_child(s)
	return s


func _hit(heavy: bool) -> void:
	var dmg := randi_range(16, 24) if heavy else randi_range(6, 12)
	hp -= dmg
	if hp <= 0.0:
		hp = 100.0
	ImpactLite.hit(dummy, dmg, heavy)
	var tw := create_tween()
	tw.tween_property(player, "position:x", 560.0, 0.06)
	tw.tween_property(player, "position:x", 420.0, 0.16)
	queue_redraw()


func _draw() -> void:
	var at := dummy.position + Vector2(-50, -90)
	draw_rect(Rect2(at, Vector2(100, 8)), Color(0, 0, 0, 0.5))
	draw_rect(Rect2(at, Vector2(100 * hp / 100.0, 8)), Color("6fd08c"))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_hit(false)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE: _hit(false)
			KEY_H: _hit(true)
			KEY_J:
				ImpactLite.enabled = not ImpactLite.enabled
				if not ImpactLite.enabled:
					ImpactLite.stop_all()
				_banner.text = "JUICE ON" if ImpactLite.enabled else "JUICE OFF"
				_banner.add_theme_color_override("font_color", YELLOW if ImpactLite.enabled else MUTED)


func _build_ui() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	_banner = _label("JUICE ON", 30, YELLOW)
	_banner.position = Vector2(24, 16)
	ui.add_child(_banner)
	var v := VBoxContainer.new()
	v.position = Vector2(24, 540)
	ui.add_child(v)
	v.add_child(_label("Impact Lite: shake, hit-stop, flash and damage numbers, free.", 20, CREAM))
	v.add_child(_label("Space / click: hit     H: heavy hit     J: juice on/off", 17, MUTED))
	var b := Button.new()
	b.text = "The full Impact kit adds 18 more effects, like knockback, squash, sparks, rings and slow motion"
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 16)
	b.pressed.connect(func(): OS.shell_open(FULL_URL))
	v.add_child(b)


func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l
