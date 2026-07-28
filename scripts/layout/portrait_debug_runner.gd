extends Node


func _ready() -> void:
	await get_tree().process_frame
	SettingsManager.settings.text_size = GameSettings.TextSize.EXTRA_LARGE
	SettingsManager.settings.reduced_motion = true
	SettingsManager.apply_all()
	var scene: Control = load("res://scenes/hero_selection.tscn").instantiate() as Control
	get_tree().root.add_child(scene)
	for frame in range(12):
		await get_tree().process_frame
	var choices := scene.get_node("Content/Layout/Cards/HeroChoices") as HBoxContainer
	for card_node in choices.get_children():
		var card := card_node as HeroChoiceCard
		var margin := card.get_node("Margin") as MarginContainer
		var portrait := card.get_node("Margin/Contents/Portrait") as TextureRect
		var title := card.get_node("Margin/Contents/Title") as Label
		print("PORTRAIT_DEBUG card=", card.get_global_rect())
		print("PORTRAIT_DEBUG margin=", margin.get_global_rect())
		print("PORTRAIT_DEBUG portrait=", portrait.get_global_rect())
		print("PORTRAIT_DEBUG title=", title.get_global_rect())
	get_tree().quit()
