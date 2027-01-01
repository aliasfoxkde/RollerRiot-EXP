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
	classic.floor_color = Color("#1A1A24")
	classic.accent_color = Palette.RIOT_PINK
	classic.lane_color = Palette.BLITZ_LIME
	classic.has_obstacles = false
	classic.has_powerups = true
	classic.powerup_density = 0.5
	classic.crowd_density = 0.6
	available_tracks.append(classic)

	# Track 2: Neon Circuit (Medium)
	var neon := TrackDesign.new()
	neon.name = "Neon Circuit"
	neon.difficulty = 2
	neon.description = "Fast track with tight corners and obstacles."
	neon.floor_color = Color("#0F0F18")
	neon.accent_color = Palette.BLITZ_LIME
	neon.lane_color = Palette.RIOT_PINK
	neon.has_obstacles = true
	neon.has_powerups = true
	neon.powerup_density = 0.7
	neon.crowd_density = 0.8
	available_tracks.append(neon)

	# Track 3: Inferno Ring (Hard)
	var inferno := TrackDesign.new()
	inferno.name = "Inferno Ring"
	inferno.difficulty = 3
	inferno.description = "Dangerous track with hazards and moving obstacles."
	inferno.floor_color = Color("#1A0F0F")
	inferno.accent_color = Color("#FF6B35")
	inferno.lane_color = Color("#FFD700")
	inferno.has_obstacles = true
	inferno.has_powerups = true
	inferno.powerup_density = 0.9
	inferno.crowd_density = 1.0
	available_tracks.append(inferno)

	# Track 4: Thunder Dome (Expert)
	var thunder := TrackDesign.new()
	thunder.name = "Thunder Dome"
	thunder.difficulty = 4
	thunder.description = "Extreme track with dynamic weather and lightning."
	thunder.floor_color = Color("#0A0A14")
	thunder.accent_color = Palette.BALL
	thunder.lane_color = Palette.RIOT_PINK
	thunder.has_obstacles = true
	thunder.has_powerups = true
	thunder.powerup_density = 1.0
	thunder.crowd_density = 1.0
	available_tracks.append(thunder)

	# Track 5: Downtown Stadium (Concept-Arena Match)
	var downtown := TrackDesign.new()
	downtown.name = "Downtown Stadium"
	downtown.difficulty = 2
	downtown.description = "Comic-book arena with neon city backdrop and bold pink/lime markings."
	downtown.floor_color = Color("#25262D")
	downtown.accent_color = Palette.RIOT_PINK
	downtown.lane_color = Palette.BLITZ_LIME
	downtown.has_obstacles = false
	downtown.has_powerups = true
	downtown.powerup_density = 0.6
	downtown.crowd_density = 0.9
	downtown.layout = "circular"
	downtown.sky_color = Color("#0A0A14")  # Dark night sky
	downtown.skyline_density = 1.2  # Dense skyline
	available_tracks.append(downtown)

	# Default to Downtown Stadium (concept-arena match)
	current_track = downtown


func get_track(name: String) -> TrackDesign:
	for track in available_tracks:
		if track.name == name:
			return track
	return available_tracks[0]


func set_track(track: TrackDesign) -> void:
	current_track = track


class TrackDesign:
	var name: String
	var difficulty: int  # 1=easy, 2=medium, 3=hard, 4=expert
	var description: String
	var floor_color: Color
	var accent_color: Color
	var lane_color: Color
	var has_obstacles: bool
	var has_powerups: bool
	var powerup_density: float
	var crowd_density: float
	var layout: String = "oval"  # "oval" or "circular"
	var sky_color: Color = Color("#5FB4F0")  # Daylight blue default
	var skyline_density: float = 1.0  # 0.0 to 1.0