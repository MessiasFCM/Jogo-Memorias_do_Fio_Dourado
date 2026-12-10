extends Control
## Minecraft-style title screen with a Tangled-like night: a slowly panning
## kingdom panorama, floating lanterns, a gold block logo, a pulsing splash
## and Marcela on a pedestal.

const SPLASHES: Array[String] = [
	"Feito com amor!",
	"Agora com lanternas!",
	"Siga o fio dourado!",
	"Uma noite mágica!",
	"Com trança colorida!",
]
const CREDITS: Array[String] = [
	"Feito por Messias, para Marcela",
	"Com Amora e Nala",
	"",
	"Feito com Godot Engine",
	"Fonte Silkscreen (SIL Open Font License)",
]
const PAN_SECONDS := 70.0

var _erase_armed := false

@onready var _panorama: TextureRect = $Panorama
@onready var _splash: Label = $Splash
@onready var _texts: Control = $Texts
@onready var _pedestal: Node2D = $Pedestal
@onready var _main: Control = $Main
@onready var _credits: Control = $Credits
@onready var _options: Control = $Options
@onready var _play: StoryButton = $Main/Play
@onready var _quit: StoryButton = $Main/Row/Quit
@onready var _fullscreen: StoryButton = $Options/Fullscreen
@onready var _music: StoryButton = $Options/Music
@onready var _erase: StoryButton = $Options/Erase
@onready var _chime: AudioStreamPlayer = $Chime


func _ready() -> void:
	_texts.draw.connect(_draw_texts)
	_pedestal.draw.connect(_draw_pedestal)
	_chime.stream = _build_chime()
	for button in _buttons(self):
		button.pressed.connect(_chime.play)

	_play.text = "Continuar" if not SaveManager.completed_rooms.is_empty() else "Jogar"
	_play.pressed.connect(GameManager.start_game)
	$Main/Credits.pressed.connect(_show.bind(_credits))
	$Main/Row/Options.pressed.connect(_show.bind(_options))
	_quit.pressed.connect(get_tree().quit)
	_quit.visible = not OS.has_feature("web")
	$Credits/Back.pressed.connect(_show.bind(_main))
	$Options/Back.pressed.connect(_show.bind(_main))
	_fullscreen.pressed.connect(_toggle_fullscreen)
	_music.pressed.connect(_change_music_volume.bind(0.1, true))
	_music.gui_input.connect(_on_music_input)
	_erase.pressed.connect(_on_erase_pressed)

	_splash.text = SPLASHES.pick_random()
	_animate()
	_update_fullscreen()
	_update_music()
	_show(_main)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not _main.visible:
		get_viewport().set_input_as_handled()
		_chime.play()
		_show(_main)


func _show(screen: Control) -> void:
	for each: Control in [_main, _credits, _options]:
		each.visible = each == screen
	_splash.visible = screen == _main
	_erase_armed = false
	_erase.text = "Apagar progresso"
	_texts.queue_redraw()
	var buttons := _buttons(screen)
	if not buttons.is_empty():
		buttons[0].grab_focus()


func _buttons(root: Node) -> Array[StoryButton]:
	var buttons: Array[StoryButton] = []
	for node in root.find_children("*", "Button", true, false):
		if node is StoryButton and node.visible:
			buttons.append(node)
	return buttons


func _animate() -> void:
	var pan := create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var travel := get_viewport_rect().size.x - _panorama.size.x
	pan.tween_property(_panorama, "position:x", travel, PAN_SECONDS)
	pan.tween_property(_panorama, "position:x", 0.0, PAN_SECONDS)

	var pulse := create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pulse.tween_property(_splash, "scale", Vector2.ONE * 1.12, 0.45)
	pulse.tween_property(_splash, "scale", Vector2.ONE, 0.45)


func _on_erase_pressed() -> void:
	if not _erase_armed:
		_erase_armed = true
		_erase.text = "Tem certeza? Apagar!"
		return
	SaveManager.reset()
	_erase_armed = false
	_erase.text = "Progresso apagado"
	_play.text = "Jogar"


## Left/right also change the volume while the button is selected.
func _on_music_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		_music.accept_event()
		_chime.play()
		_change_music_volume(0.1 if event.is_action_pressed("ui_right") else -0.1, false)


## Steps of 10%; pressing the button wraps from 100% back to 0%.
func _change_music_volume(step: float, wrap: bool) -> void:
	var volume := snappedf(SaveManager.music_volume + step, 0.1)
	if wrap and volume > 1.0:
		volume = 0.0
	GameManager.set_music_volume(clampf(volume, 0.0, 1.0))
	_update_music()


func _update_music() -> void:
	_music.text = "Música: %d%%" % roundi(SaveManager.music_volume * 100.0)
	_music.queue_redraw()


func _toggle_fullscreen() -> void:
	var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
	_update_fullscreen()


func _update_fullscreen() -> void:
	var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	_fullscreen.text = "Tela cheia: " + ("Sim" if full else "Não")
	_fullscreen.queue_redraw()


func _draw_texts() -> void:
	var screen := _texts.size
	if _credits.visible:
		var y := 104.0
		Palette.draw_text(_texts, "CRÉDITOS", Vector2(screen.x / 2.0, y), Palette.GOLD, true)
		for line in CREDITS:
			y += 12.0
			Palette.draw_text(_texts, line, Vector2(screen.x / 2.0, y), Palette.CREAM, true)
	elif _options.visible:
		Palette.draw_text(_texts, "OPÇÕES", Vector2(screen.x / 2.0, 104.0), Palette.GOLD, true)
	Palette.draw_text(_texts, "Memórias do Fio Dourado · v0.1", Vector2(4, screen.y - 4), Palette.LILAC)
	var right := "Esc volta"
	var width := Palette.FONT.get_string_size(right, HORIZONTAL_ALIGNMENT_LEFT, -1, Palette.FONT_SIZE).x
	Palette.draw_text(_texts, right, Vector2(screen.x - width - 5, screen.y - 4), Palette.LILAC)


## Marcela's pedestal: a velvet block with a gold rim and a warm glow.
func _draw_pedestal() -> void:
	Iso.draw_blob(_pedestal, Vector2(0, 2), 40.0, Color(Palette.GOLD, 0.12))
	var base := Rect2(-18, -18, 36, 36)
	Iso.draw_block(_pedestal, base, 8.0, Palette.VELVET, Palette.VELVET.darkened(0.3), Palette.VELVET.darkened(0.5))
	var top := Iso.diamond(base)
	for i in top.size():
		top[i] += Vector2(0, -8)
	top.append(top[0])
	_pedestal.draw_polyline(top, Palette.GOLD, 1.0)


## A short two-note bell for the buttons.
func _build_chime() -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 22050
	var samples := int(0.22 * sound.mix_rate)
	var data := PackedByteArray()
	data.resize(samples * 2)
	for i in samples:
		var t := float(i) / sound.mix_rate
		var envelope := exp(-t * 18.0)
		var wave := sin(TAU * 1318.5 * t) * 0.6 + sin(TAU * 1975.5 * t) * 0.4
		data.encode_s16(i * 2, int(wave * envelope * 7000.0))
	sound.data = data
	return sound
