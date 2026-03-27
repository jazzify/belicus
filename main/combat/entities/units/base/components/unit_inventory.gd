class_name UnitInventory
extends Resource

signal ammo_changed(new_amount: int)
signal grenade_changed(new_amount: int)

@export var max_ammo: int = 300
@export var max_grenades: int = 2

var ammo: int
var grenades: int

func initialize():
    ammo = max_ammo
    grenades = max_grenades

func has_ammo() -> bool:
    return ammo > 0

func use_ammo(amount: int = 1) -> bool:
    if ammo < amount:
        return false
    ammo -= amount
    ammo_changed.emit(ammo)
    return true

func reload():
    ammo = max_ammo
    ammo_changed.emit(ammo)

func has_grenades() -> bool:
    return grenades > 0

func use_grenade() -> bool:
    if grenades <= 0:
        return false
    grenades -= 1
    grenade_changed.emit(grenades)
    return true

func add_grenades(amount: int):
    grenades = min(grenades + amount, max_grenades)
    grenade_changed.emit(grenades)
