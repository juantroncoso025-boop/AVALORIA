extends Control

@export var level_scene: PackedScene

@onready var main_options: VBoxContainer = $CenterContainer/BoxContainer/MainOptions
@onready var settings_options: VBoxContainer = $SettingsOptions
@onready var volume_slider: HSlider = $SettingsOptions/VolumeSlider

func _ready() -> void:
	main_options.show()
	settings_options.hide()

	$CenterContainer/BoxContainer/MainOptions/StartButton.pressed.connect(_start_game)
	$CenterContainer/BoxContainer/MainOptions/SettingsButton.pressed.connect(_open_settings)
	$CenterContainer/BoxContainer/MainOptions/ExitButton.pressed.connect(_exit_game)
	$SettingsOptions/BackButton.pressed.connect(_close_settings)

	volume_slider.value_changed.connect(_set_volume)
	_set_volume(volume_slider.value)

func _start_game() -> void:
	if level_scene == null:
		push_error("Asigna map.tscn al campo Level Scene del menú.")
		return

	EstadoJuego.reiniciar_partida()
	get_tree().change_scene_to_packed(level_scene)

func _open_settings() -> void:
	main_options.hide()
	settings_options.show()

func _close_settings() -> void:
	settings_options.hide()
	main_options.show()

func _exit_game() -> void:
	get_tree().quit()

func _set_volume(value: float) -> void:
	var master_bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(master_bus, value == 0.0)

	if value > 0.0:
		AudioServer.set_bus_volume_db(master_bus, linear_to_db(value / 100.0))
