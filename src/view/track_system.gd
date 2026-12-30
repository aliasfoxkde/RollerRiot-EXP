extends Node
## Track system for Roller Riot
## Manages different track designs and difficulty levels

class_name TrackSystem

var current_track: TrackDesign
var available_tracks: Array[TrackDesign] = []


func _init() -> void:
	_initialize_tracks()


func _initialize_tracks() -> void:
	# Track 1: Classic Oval (Easy)
	var classic := TrackDesign.new()
	classic.name = "Classic Oval"
	classic.difficulty = 1
	classic.description = "Standard oval track. Great for beginners."
	classic.floor_color = Color("#2A2A35")
	classic.accent_color = Color("#FF2E91")
	classic.has_obstacles = false
	classic.has_powerups = true
	classic.powerup_density = 0.5
	available_tracks.append(classic)
	
	# Track 2: Neon Circuit (Medium)
	var neon := TrackDesign.new()
	neon.name = "Neon Circuit"
	neon.difficulty = 2
	neon.description = "Fast track with tight corners and obstacles."
	neon.floor_color = Color("#1A1A2E")
	neon.accent_color = Color("#B7F52B")
	neon.has_obstacles = true
	neon.has_powerups = true
	neon.powerup_density = 0.7
	available_tracks.append(neon)
	
	# Track 3: Inferno Ring (Hard)
	var inferno := TrackDesign.new()
	inferno.name = "Inferno Ring"
	inferno.difficulty = 3
	inferno.description = "Dangerous track with hazards and moving obstacles."
	inferno.floor_color = Color("#2E1A1A")
	inferno.accent_color = Color("#FF6B35")
	inferno.has_obstacles = true
	inferno.has_powerups = true
	inferno.powerup_density = 0.9
	available_tracks.append(inferno)
	
	current_track = available_tracks[0]


func get_track(name: String) -> TrackDesign:
	for track in available_tracks:
		if track.name == name:
			return track
	return available_tracks[0]


func set_track(track: TrackDesign) -> void:
	current_track = track


class TrackDesign:
	var name: String
	var difficulty: int  # 1=easy, 2=medium, 3=hard
	var description: String
	var floor_color: Color
	var accent_color: Color
	var has_obstacles: bool
	var has_powerups: bool
	var powerup_density: float