class_name DiaryPanel extends Panel

# Texts
const DIARY_TEXTS: Dictionary = {
	1: [
		"Lunedi' 26 ottobre 2026.\n\nAnche oggi un'altra giornata pesante... Sto pian piano perdendo la voglia di vivere. E' brutto scritto in questo modo, ma mi sento cosi' tanto fuori posto, ogni giorno di piu'... Quando vado li', sono costretta a vedere e interagire con persone che mi giudicano e mi insultano, facendomi sentire inutile e sbagliata. Mi danno della cagna, mi dicono di chiudere quella fogna per ogni cosa che provo a dire, e chi non lo fa sta li' a guardare, girandosi dall'altro lato.",
		"Prima di trasferirmi, ero eccitata per tutto cio' che avrei potuto fare. Il fatto che avrei potuto conoscere nuove persone, cambiare vita, e lavorare sui miei sogni e progetti... E' veramente ironico come tutto quello che avevo inizialmente idealizzato sia improvvisamente diventato la mia condanna a morte. Non ho nemmeno nessuno con cui parlare o confrontarmi, mi sono lasciata tutto alle spalle pensando che la nuova pagina che avrei scritto avrebbe dato un senso a tutto. Ero una persona estremamente positiva, forse anche un po' troppo, e ora mi ritrovo a scrivere su questo diario come unico mezzo di sfogo. E' l'unica cosa che faccio quando torno a casa, sono troppo stanca e demotivata per fare qualsiasi altra cosa, voglio solo andare a dormire.",
		"Detto cio', oggi ho parlato con un signore sul bus. Ha perso da un po' la moglie, e nonostante questo e' riuscito a trovare la forza per rimanere positivo. Mi chiedo se sia io il problema. Se mi facessi scivolare piu' facilmente le cose, sarebbe piu' semplice... Forse sono davvero solo una piagnucolona. Quel signore mi ha detto che il trucco e' vedere il bicchiere mezzo pieno, e andra' tutto bene, ma non so come fare... Sento che non c'e' nulla che vada bene nella mia vita al momento."
	],
	2: [
		"Martedì 27 ottobre 2026.\n\nNon ce la faccio piu', basta. Tutti i giorni mi sento nel posto sbagliato, e mi chiedo come sia finita qui con tutte le strade che potevo percorrere. E' come se vivessimo in una festa di etichette, e io fossi tra quelli che non sanno ballare. Tutti si divertono e sono a loro agio, mentre io resto emarginata e vista come strana. Probabilmente non sono cosi' importante, dopotutto quando succede qualcosa e' sempre colpa mia, e gli altri sono piu' bravi di me in tutto. Quando penso a queste cose vorrei scompormi in fattori primi. Vorrei non avere un genere, una corporatura, una personalita', una voce...",
		"Eppure, non capisco perche' ragiono cosi'. Forse sto solo impazzendo, o sono una persona estremamente incoerente che scrive contraddicendosi rispetto al proprio modo di essere. E' tutto cosi' complicato... Quella bambina sul bus aveva ragione. Le persone, me compresa, si riempono di aspettative e si trucidano la testa di pensieri spesso e volentieri superflui. Vorrei che le cose fossero piu' semplici, e che ognuno potesse decidere di vivere come meglio crede, in base a com'e' nato e alle sue esperienze. Mi chiedo se sia per caso un'utopia..."
	],
	3: [
        "Mercoledì 28 ottobre 2026.\n\n"
	],
	4: [
        "Giovedì 29 ottobre 2026.\n\n"
	],
	5: [
        "Venerdì 30 ottobre 2026.\n\n"
	],
	6: [
        "Sabato 31 ottobre 2026.\n\n"
	],
	7: [
		"Domenica 1 novembre 2026.\n\nOggi posso restare a casa. Per una volta non devo guardare l'orologio o prepararmi per uscire...",
		"Ripenso alle persone che ho incontrato e alle loro parole. Forse ho ancora molto da imparare, anche su me stessa."
	]
}

# Nodes
@export var text1: Label
@export var text2: Label
@onready var _state_manager: StateManager = get_tree().get_first_node_in_group("state_manager")

# Variables
var _entries: Array = []
var _next_entry_index := 0
var _entries_on_spread := 0
var _is_animating := false
var _is_rereading := false
var _typing_label: Label
var _typing_character_index := 0
var _typing_seconds_per_step := 0.02
var _typing_time_until_next_character := 0.0
var _background_tween: Tween
const FADE_DURATION := 0.3
const PAGE_TEXT_FADE_DURATION := 0.2
const DIALOGUE_PAUSE_CHARACTERS := ".?!"
const DIALOGUE_PAUSE_DURATION := 0.3
const COMMA_PAUSE_DURATION := 0.2


func _ready() -> void:
	set_process_input(true)
	visible = false
	modulate = Color.WHITE
	if text1 != null:
		text1.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
		text1.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	if text2 != null:
		text2.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
		text2.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_clear_text()

func _process(delta: float) -> void:
	if _typing_label == null or not visible:
		return
	_typing_time_until_next_character -= delta
	while _typing_label != null and _typing_character_index < _typing_label.text.length() and _typing_time_until_next_character <= 0.0:
		var character := _typing_label.text.substr(_typing_character_index, 1)
		_typing_character_index += 1
		_typing_label.visible_characters = _typing_character_index
		_typing_time_until_next_character += _typing_seconds_per_step
		if DIALOGUE_PAUSE_CHARACTERS.contains(character):
			_typing_time_until_next_character += DIALOGUE_PAUSE_DURATION
		elif character == ",":
			_typing_time_until_next_character += COMMA_PAUSE_DURATION
	if _typing_label != null and _typing_character_index >= _typing_label.text.length():
		_typing_label = null

func _input(event: InputEvent) -> void:
	if not visible or not event.is_action_pressed("interact") or event.is_echo():
		return
	get_viewport().set_input_as_handled()
	if _is_animating:
		return
	if _typing_label != null:
		_finish_typing()
		return
	_advance_diary()

func open_diary() -> void:
	if _state_manager == null or not _state_manager.can_open_diary() or visible or _is_animating:
		return
	var current_day := clampi(_state_manager.current_day, 1, 7)
	var day_entries: Array = DIARY_TEXTS.get(current_day, [])
	_entries = day_entries.duplicate()
	_is_rereading = _state_manager.has_read_diary or _state_manager.is_final_day()
	_next_entry_index = 0
	_entries_on_spread = 0
	text1.text = ""
	text2.text = ""
	_set_page_text_opacity(1.0)
	if _is_rereading:
		_show_read_spread()
	_set_player_enabled(false)
	_is_animating = true
	modulate = Color(1.0, 1.0, 1.0, 0.0)
	show()
	_play_diary_turn()
	await _fade_to(1.0)
	_is_animating = false
	if _state_manager.is_final_day():
		var background := get_theme_stylebox("panel").duplicate() as StyleBoxFlat
		add_theme_stylebox_override("panel", background)
		_background_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_background_tween.tween_property(background, "bg_color", Color("#24083c"), 2.0)

func close_diary() -> void:
	if not visible or _is_animating:
		return
	_is_animating = true
	_typing_label = null
	if _state_manager != null and _state_manager.is_final_day():
		var scene_manager := get_tree().get_first_node_in_group("scene_manager")
		if scene_manager != null:
			await scene_manager.play_ending(self)
		else:
			await _fade_to(0.0)
	else:
		await _fade_to(0.0)
	hide()
	modulate = Color.WHITE
	if _background_tween != null:
		_background_tween.kill()
		_background_tween = null
		remove_theme_stylebox_override("panel")
	_clear_text()
	_entries.clear()
	_set_player_enabled(true)
	_is_animating = false

func _advance_diary() -> void:
	if _next_entry_index >= _entries.size():
		if _state_manager != null:
			_state_manager.has_read_diary = true
		close_diary()
		return
	if _is_rereading:
		_turn_read_spread()
		return
	if _entries_on_spread >= 2:
		_turn_to_blank_spread()
		return
	var entry := str(_entries[_next_entry_index])
	if _entries_on_spread == 0:
		_show_entry(text1, entry)
		text2.text = ""
	else:
		_show_entry(text2, entry)
	_next_entry_index += 1
	_entries_on_spread += 1
	_play_diary_scribble()

func _turn_to_blank_spread() -> void:
	_is_animating = true
	_play_diary_turn()
	await _fade_page_text_to(0.0)
	text1.text = ""
	text2.text = ""
	_entries_on_spread = 0
	_is_animating = false

func _turn_read_spread() -> void:
	_is_animating = true
	_play_diary_turn()
	await _fade_page_text_to(0.0)
	_show_read_spread()
	_set_page_text_opacity(0.0)
	await _fade_page_text_to(1.0)
	_is_animating = false

func _show_read_spread() -> void:
	_typing_label = null
	text1.text = str(_entries[_next_entry_index])
	text1.visible_characters = -1
	text1.modulate = Color.WHITE
	_next_entry_index += 1
	text2.text = ""
	text2.visible_characters = -1
	text2.modulate = Color.WHITE
	if _next_entry_index < _entries.size():
		text2.text = str(_entries[_next_entry_index])
		_next_entry_index += 1

func _show_entry(label: Label, entry: String) -> void:
	label.text = entry
	label.visible_characters = 0
	label.modulate = Color.WHITE
	_typing_label = label
	_typing_character_index = 0
	_typing_seconds_per_step = maxf(float(Engine.get_meta(&"dialogue_seconds_per_step", 0.02)), 0.0)
	_typing_time_until_next_character = 0.0

func _finish_typing() -> void:
	if _typing_label == null:
		return
	_typing_label.visible_characters = -1
	_typing_label = null

func _play_diary_turn() -> void:
	var audio_manager := get_tree().get_first_node_in_group("audio_manager")
	if audio_manager != null:
		audio_manager.play_diary_turn()

func _play_diary_scribble() -> void:
	var audio_manager := get_tree().get_first_node_in_group("audio_manager")
	if audio_manager != null:
		audio_manager.play_diary_scribble()

func _fade_to(alpha: float) -> void:
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, alpha), FADE_DURATION)
	await tween.finished

func _fade_page_text_to(alpha: float) -> void:
	var target_color := Color(1.0, 1.0, 1.0, alpha)
	var tween := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(text1, "modulate", target_color, PAGE_TEXT_FADE_DURATION)
	tween.tween_property(text2, "modulate", target_color, PAGE_TEXT_FADE_DURATION)
	await tween.finished

func _set_page_text_opacity(alpha: float) -> void:
	var tint := Color(1.0, 1.0, 1.0, alpha)
	text1.modulate = tint
	text2.modulate = tint

func _clear_text() -> void:
	_typing_label = null
	if text1 != null:
		text1.text = ""
		text1.modulate = Color.WHITE
	if text2 != null:
		text2.text = ""
		text2.modulate = Color.WHITE

func _set_player_enabled(enabled: bool) -> void:
	var player_sprite := get_tree().get_first_node_in_group("player_sprite")
	if player_sprite == null:
		return
	var player := player_sprite.get_parent() as Player
	if player != null:
		player.velocity = Vector3.ZERO
		player.set_physics_process(enabled)
		player.get_node("Components/InteractComponent").set_process_unhandled_input(enabled)
