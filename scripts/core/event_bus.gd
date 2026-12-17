extends Node
## Typed, project-wide signals. Keep gameplay systems decoupled.

signal run_state_changed(previous_state: int, new_state: int)
signal score_changed(new_score: int)
signal coins_changed(total_coins: int)
signal player_hit(hit_kind: StringName)
signal run_finished(final_score: int, distance_meters: float)
signal settings_changed(setting_name: StringName, value: Variant)
