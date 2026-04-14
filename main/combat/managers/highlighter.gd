class_name Highlighter extends TileMapLayer

enum Type {
    HOVER,
    SELECT,
    MOVE,
    ATTACK,
}

const ATLAS_COORDS: Dictionary[Type, Vector2i] = {
    Type.HOVER: Vector2i(2, 0),
    Type.SELECT: Vector2i(1, 0),
    Type.MOVE: Vector2i(1, 0),
    Type.ATTACK: Vector2i(0, 0),
}

var _hover_cell: Vector2i
var _persisted: Dictionary[Type, Dictionary] = {
    Type.HOVER: {},
    Type.SELECT: {},
    Type.ATTACK: {},
    Type.MOVE: {},
}

func handle_hover(cell: Vector2i) -> void:
    if cell == _hover_cell:
        return
    if _is_persisted(cell):
        erase_cell(_hover_cell)
        return

    erase_cell(_hover_cell)
    _hover_cell = cell
    set_cell(_hover_cell, 0, ATLAS_COORDS[Type.HOVER])
    highlight([_hover_cell], Type.HOVER)


# Public API
func highlight(cells: Array[Vector2i], type: Type) -> void:
    for cell in cells:
        _persist(cell, type)

func clear_all() -> void:
    for type in _persisted.values():
        for cell in type.keys():
            erase_cell(cell)
        type.clear()

func clear_by_type(type: Type):
    _persisted[type].clear()

# Internals
func _persist(cell: Vector2i, type: Type) -> void:
    _persisted[type][cell] = 1
    set_cell(cell, 0, ATLAS_COORDS[type])

func _is_persisted(cell: Vector2i):
    var _cells = _persisted[Type.MOVE].duplicate()
    _cells.merge(_persisted[Type.ATTACK])
    return _cells.has(cell)
        
