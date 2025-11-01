extends Control

@export_file("*.tscn") var world_scene_path: String = "res://Asset/Scene/Areas/world.tscn"

@onready var start_btn: Button    = $Control/StartButton
@onready var settings_btn: Button = $Control/Settings
@onready var quit_btn: Button     = $Control/Quit
@onready var music: AudioStreamPlayer2D = $Music

# --- PNG manual pages (update paths if your files are elsewhere)
const MANUAL_PAGES: Array[Texture2D] = [
	preload("res://Data/setting_manual_Page_1.png"),
	preload("res://Data/setting_manual_Page_2.png"),
	preload("res://Data/setting_manual_Page_3.png"),
	preload("res://Data/setting_manual_Page_4.png"),
]

# Viewer state
var manual_win: Window = null
var manual_img: TextureRect = null
var page_idx: int = 0

func _ready() -> void:
	start_btn.pressed.connect(_on_start_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)

	if music.stream:
		music.stream.loop = true
	if not music.playing:
		music.play()

# -------------------------------------------------------------------
# Buttons
# -------------------------------------------------------------------
func _on_start_pressed() -> void:
	get_tree().change_scene_to_file(world_scene_path)

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_settings_pressed() -> void:
	_show_manual_png_viewer()

# -------------------------------------------------------------------
# PNG Manual Viewer
# -------------------------------------------------------------------
func _show_manual_png_viewer() -> void:
	if manual_win == null:
		manual_win = Window.new()
		manual_win.title = "How to Play"
		manual_win.unresizable = true
		manual_win.min_size = Vector2i(700, 900)
		manual_win.size = Vector2i(700, 900)
		add_child(manual_win)

		var root := VBoxContainer.new()
		root.name = "Root"
		root.size_flags_vertical = Control.SIZE_EXPAND_FILL
		root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		manual_win.add_child(root)

		manual_img = TextureRect.new()
		manual_img.name = "ManualImage"
		manual_img.expand_mode = TextureRect.EXPAND_FIT_WIDTH
		manual_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		manual_img.size_flags_vertical = Control.SIZE_EXPAND_FILL
		root.add_child(manual_img)

		var bar := HBoxContainer.new()
		bar.name = "Bar"
		root.add_child(bar)

		var prev_btn := Button.new()
		prev_btn.text = "◀ Prev"
		prev_btn.pressed.connect(_on_manual_prev)
		bar.add_child(prev_btn)

		var page_label := Label.new()
		page_label.name = "PageLabel"
		page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		page_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.add_child(page_label)

		var next_btn := Button.new()
		next_btn.text = "Next ▶"
		next_btn.pressed.connect(_on_manual_next)
		bar.add_child(next_btn)

		var close_btn := Button.new()
		close_btn.text = "Close"
		close_btn.pressed.connect(func(): manual_win.hide())
		bar.add_child(close_btn)

	# show current page
	page_idx = clamp(page_idx, 0, MANUAL_PAGES.size() - 1)
	manual_img.texture = MANUAL_PAGES[page_idx]
	_update_page_label()
	manual_win.popup_centered()

func _on_manual_prev() -> void:
	if MANUAL_PAGES.is_empty(): return
	page_idx = (page_idx - 1 + MANUAL_PAGES.size()) % MANUAL_PAGES.size()
	manual_img.texture = MANUAL_PAGES[page_idx]
	_update_page_label()

func _on_manual_next() -> void:
	if MANUAL_PAGES.is_empty(): return
	page_idx = (page_idx + 1) % MANUAL_PAGES.size()
	manual_img.texture = MANUAL_PAGES[page_idx]
	_update_page_label()

func _update_page_label() -> void:
	if manual_win == null: return
	var lbl := manual_win.get_node("Root/Bar/PageLabel") as Label
	lbl.text = "Page %d / %d" % [page_idx + 1, MANUAL_PAGES.size()]
