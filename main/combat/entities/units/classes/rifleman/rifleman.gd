class_name Rifleman extends Unit


func take_damage(amount: float, _attacker: Unit = null):
    stats.health = stats.health - amount
    return
