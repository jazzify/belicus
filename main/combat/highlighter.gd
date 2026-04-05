class_name Highlighter extends TileMapLayer

enum TYPE {
    HOVER,
    SELECT,
    MOVE,
    ATTACK,
}

const ATLAS_COORDS: Dictionary[TYPE, Vector2i] = {
    TYPE.HOVER: Vector2i(2, 0),
    TYPE.SELECT: Vector2i(2, 0),
    TYPE.MOVE: Vector2i(1, 0),
    TYPE.ATTACK: Vector2i(0, 0),
}

var _hover_cell: Vector2i = Vector2i(-9999, -9999)
var _persisted: Dictionary = {}  # Vector2i -> Vector2i (atlas coord)
var _unique: Vector2i

func _process(_delta: float) -> void:
    var cell = local_to_map(to_local(get_global_mouse_position()))
    if cell != _hover_cell:
        _move_hover(cell)

func _move_hover(cell: Vector2i) -> void:
    # Restore previous hover cell to its persisted state, or erase it
    if _persisted.has(_hover_cell):
        set_cell(_hover_cell, 0, _persisted[_hover_cell])
    else:
        erase_cell(_hover_cell)
    _hover_cell = cell
    # Don't draw hover on top of persisted highlights
    if not _persisted.has(cell):
        set_cell(cell, 0, ATLAS_COORDS[TYPE.HOVER])

# Public API
func show_movement_range(cells: Array[Vector2i]) -> void:
    clear_all()
    for cell in cells:
        _persist(cell, TYPE.MOVE)

func show_attack_range(cells: Array[Vector2i]) -> void:
    for cell in cells:
        _persist(cell, TYPE.ATTACK)

func clear_all() -> void:
    for cell in _persisted.keys():
        erase_cell(cell)
    _persisted.clear()

func select_unique(cell: Vector2i, type: TYPE):
    clear_cell(_unique)
    _persist(cell, type)
    _unique = cell

func clear_cell(cell: Vector2i) -> void:
    if _persisted.get(cell, null):
        erase_cell(cell)
        _persisted.erase(cell)

# Internals
func _persist(cell: Vector2i, type: TYPE) -> void:
    var coords = ATLAS_COORDS[type]
    _persisted[cell] = coords
    set_cell(cell, 0, coords)

func _get_radius_cells(center: Vector2i, radius: int) -> Array[Vector2i]:
    var result: Array[Vector2i] = []
    for x in range(-radius, radius + 1):
        for y in range(-radius, radius + 1):
            if abs(x) + abs(y) <= radius:  # manhattan diamond
                result.append(center + Vector2i(x, y))
    return result
