class_name Rifleman extends Unit

func setup_components():
    stats = UnitStats.new()
    inventory = UnitInventory.new()
    inventory.initialize()

func take_damage(amount: float, _attacker: Unit = null):
    stats.health = stats.health - amount
    return
