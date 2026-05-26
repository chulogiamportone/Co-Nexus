extends Node

var music_player: AudioStreamPlayer 
var sfx_container: Node 

var p1_character: String = ""
var p2_character: String = ""


var sounds: Dictionary = {
	"lobby":preload("uid://b3v5i8kfatr8t"),
	"hall": preload("uid://76n1fojk8uxm")
	
	
}

func _ready() -> void:
	# Inicialización de nodos en tiempo de ejecución
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	
	sfx_container = Node.new()
	sfx_container.name = "SFXContainer"
	add_child(sfx_container)

func play_music(music: AudioStream) -> void:
	if music_player.stream == music:
		return

	music_player.stream = music
	music_player.play()

func play_sfx(sound_name: String, volume: float = 0.0) -> void:
	if not sounds.has(sound_name):
		print("No existe sonido: ", sound_name)
		return

	var player: AudioStreamPlayer = AudioStreamPlayer.new()

	player.stream = sounds[sound_name]
	player.volume_db = volume

	sfx_container.add_child(player)

	player.play()

	player.finished.connect(func() -> void:
		player.queue_free()
	)
