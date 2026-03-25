extends Node

# Tactical Map Events
@warning_ignore("unused_signal")
signal node_selected(node: GameNode)
@warning_ignore("unused_signal")
signal node_hover_entered(node: GameNode)
@warning_ignore("unused_signal")
signal node_hover_exited()

# Combat Events  
@warning_ignore("unused_signal")
signal combat_started(scenario_data: Dictionary)
@warning_ignore("unused_signal")
signal combat_ended(victory: bool)
@warning_ignore("unused_signal")
signal end_turn
