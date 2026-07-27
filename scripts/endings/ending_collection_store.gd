class_name EndingCollectionStore
extends RefCounted

func record_ending(ending_id: String) -> void:
	ProgressionManager.record_ending(ending_id)


func is_discovered(ending_id: String) -> bool:
	return ProgressionManager.is_ending_discovered(ending_id)


func get_discovered_ending_ids() -> Array[String]:
	return ProgressionManager.get_discovered_ending_ids()


func get_discovered_count(ending_definitions: Array[Dictionary]) -> int:
	var discovered_ids := get_discovered_ending_ids()
	var discovered_count := 0
	for ending in ending_definitions:
		if discovered_ids.has(str(ending.id)):
			discovered_count += 1
	return discovered_count
