extends Node

# Tactical Map Events
signal node_selected(node: GameNode)
signal node_hover_entered(node: GameNode)
signal node_hover_exited()

# Combat Events  
signal combat_started(scenario_data: Dictionary)
signal combat_ended(victory: bool)
signal unit_spawn_requested
