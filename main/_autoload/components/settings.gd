class_name GameSettings extends Resource

const SAVE_PATH: String = "user://game_settings.tres"
const TILE_SIZE: int = 16

# General
@export var language: String = "en"
@export var show_hints: bool = true
# Gameplay
@export var difficulty: float = 0.5
@export var map_size: Vector2i = Vector2(1280, 720)
@export var tile_map_size: Vector2i = Vector2i(map_size / float(TILE_SIZE))
# Audio
@export_range(0.0, 1.0, 0.01) var master_vol: float = 1.0
@export_range(0.0, 1.0, 0.01) var music_vol: float = 0.8
@export_range(0.0, 1.0, 0.01) var sfx_vol: float = 1.0
# Video
@export var fullscreen: bool = false
@export var vsync: bool = true
@export var resolution: Vector2i = Vector2i(1280, 720)

func save_current() -> void:
    print("Saving settings...")
    var err := ResourceSaver.save(self, SAVE_PATH)
    if err != OK:
        push_error("GameSettings: save failed, error %d" % err)

func load_saved() -> void:
    print("Loading settings...")
    if not ResourceLoader.exists(SAVE_PATH):
        return  # first run — keep defaults
    var loaded := ResourceLoader.load(SAVE_PATH) as GameSettings
    if loaded == null:
        push_error("GameSettings: failed to load or wrong type")
        return
    _copy_from(loaded)
    apply_changes()

func reset_to_defaults() -> void:
    _copy_from(GameSettings.new())

func apply_changes() -> void:
    print("Applying settings changes...")
    # TODO: Set-up audio
    #AudioServer.set_bus_volume_db(
        #AudioServer.get_bus_index("Master"),
        #linear_to_db(master_vol)
    #)
    DisplayServer.window_set_mode(
        DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen
        else DisplayServer.WINDOW_MODE_WINDOWED
    )
    DisplayServer.window_set_vsync_mode(
        DisplayServer.VSYNC_ENABLED if vsync
        else DisplayServer.VSYNC_DISABLED
    )
    DisplayServer.window_set_size(resolution)

func _copy_from(other: GameSettings) -> void:
    print("Copy settings from: ", other)
    master_vol  = other.master_vol
    music_vol   = other.music_vol
    sfx_vol     = other.sfx_vol
    fullscreen  = other.fullscreen
    vsync       = other.vsync
    resolution  = other.resolution
    language    = other.language
    difficulty  = other.difficulty
    show_hints  = other.show_hints
