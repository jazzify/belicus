class_name Highlighter extends TileMapLayer

enum Type { HOVER, SELECT, MOVE, ATTACK }

const ATLAS_COORDS: Dictionary[Type, Vector2i] = {
    Type.HOVER:   Vector2i(1, 0),
    Type.SELECT:  Vector2i(2, 0),
    Type.MOVE:    Vector2i(0, 0),
    Type.ATTACK:  Vector2i(0, 0),
}

var _cell_owner: Dictionary[Vector2i, Type] = {}
var _type_cells: Dictionary[Type, Array] = {
    Type.HOVER:  [],
    Type.SELECT: [],
    Type.MOVE:   [],
    Type.ATTACK: [],
}
var _hover_cell: Vector2i = Vector2i(-9999, -9999)

# --- Public API ---
func handle_hover(cell: Vector2i) -> void:
    if cell == _hover_cell:
        return
    _erase_hover()
    _hover_cell = cell
    # Don't overdraw a prioritised tile (MOVE, ATTACK, SELECT)
    if not _cell_owner.has(cell):
        _paint(cell, Type.HOVER)

func highlight(cells: Array[Vector2i], type: Type) -> void:
    for cell in cells:
        # Remove previous owner if any
        _unpaint(cell)
        _paint(cell, type)

func clear_type(type: Type) -> void:
    var cells: Array = _type_cells[type].duplicate()
    for cell in cells:
        _unpaint(cell)
        # Restore hover tile if the cursor is sitting on this cell
        if cell == _hover_cell:
            _paint(cell, Type.HOVER)

func clear_all() -> void:
    clear()
    _cell_owner.clear()
    for arr in _type_cells.values():
        arr.clear()
    _hover_cell = Vector2i(-9999, -9999)

# --- Internals ---
func _paint(cell: Vector2i, type: Type) -> void:
    set_cell(cell, 0, ATLAS_COORDS[type])
    _cell_owner[cell] = type
    _type_cells[type].append(cell)

func _unpaint(cell: Vector2i) -> void:
    if not _cell_owner.has(cell):
        return
    var owner_type: Type = _cell_owner[cell]
    erase_cell(cell)
    _cell_owner.erase(cell)
    _type_cells[owner_type].erase(cell)

func _erase_hover() -> void:
    if _hover_cell == Vector2i(-9999, -9999):
        return
    # Only erase if hover actually owns this cell (it might have been overdrawn)
    if _cell_owner.get(_hover_cell) == Type.HOVER:
        _unpaint(_hover_cell)
    _hover_cell = Vector2i(-9999, -9999)
