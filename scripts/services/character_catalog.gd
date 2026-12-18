extends Node
## Offline catalog of 50 original procedural runner characters.
## Selection is stored locally through the existing profile save service.

signal character_selected(character_id: int)

const CHARACTER_COUNT := 50
const CHARACTER_NAMES: Array[String] = [
	"Astra Vortex",
	"Neon Striker",
	"Golden Phantom",
	"Cyber Ranger",
	"Nova Dash",
	"Shadow Circuit",
	"Solar Ace",
	"Frost Runner",
	"Crimson Pulse",
	"Titan Spark",
	"Quantum Fox",
	"Midnight Rebel",
	"Chrome Falcon",
	"Blaze Runner",
	"Aqua Phantom",
	"Storm Rider",
	"Velvet Voltage",
	"Iron Comet",
	"Lunar Drift",
	"Prism Knight",
	"Turbo Lynx",
	"Echo Sprint",
	"Sapphire Storm",
	"Rogue Meteor",
	"Cobalt Ghost",
	"Ember Dash",
	"Glacier Ace",
	"Violet Velocity",
	"Pixel Raider",
	"Aurora Flash",
	"Steel Mirage",
	"Jade Cyclone",
	"Night Circuit",
	"Solaris Jet",
	"Ruby Rocket",
	"Arctic Pulse",
	"Cosmic Rebel",
	"Thunder Vale",
	"Phantom Gear",
	"Radiant Fox",
	"Hyper Nova",
	"Dusk Runner",
	"Silver Surge",
	"Electric Wolf",
	"Zenith Blaze",
	"Orbit Ace",
	"Crimson Comet",
	"Skyline Ghost",
	"Nexus Legend",
	"Eclipse Runner"
]
const CHARACTER_MODEL_FILES: Array[String] = [
	"mentor_zelia.glb",
	"rival_driver_breno.glb",
	"radio_host_lu.glb",
	"driver_academy_head_rafa.glb",
	"privateer_team_founder_tiao.glb",
	"team_director_marta.glb",
	"rival_team_owner_augusto.glb",
	"head_mechanic_dito.glb",
	"team_boss_rosa.glb",
	"farmer_bento.glb",
	"co_driver_caetano.glb",
	"co_driver_ines.glb",
	"co_driver_cody.glb",
	"co_driver_fiona.glb",
	"co_driver_lucia.glb",
	"rally_driver_man_01.glb",
	"rally_driver_woman_01.glb",
	"rally_driver_man_02.glb",
	"rally_driver_woman_02.glb",
	"rally_driver_man_03.glb",
	"rally_driver_woman_03.glb",
	"rally_driver_man_04.glb",
	"rally_driver_woman_04.glb",
	"rally_driver_man_05.glb",
	"rally_driver_woman_05.glb",
	"rally_driver_man_06.glb",
	"rally_driver_woman_06.glb",
	"rally_driver_man_07.glb",
	"rally_driver_woman_07.glb",
	"rally_driver_man_08.glb",
	"rally_driver_woman_08.glb",
	"crowd_spectator_man_blue_tshirt.glb",
	"crowd_spectator_woman_green_polo.glb",
	"crowd_spectator_old_man_straw_hat.glb",
	"crowd_spectator_old_woman_navy_blazer.glb",
	"crowd_spectator_man_gray_jacket.glb",
	"crowd_marshal_man_orange_vest.glb",
	"crowd_spectator_man_red_tshirt_shorts.glb",
	"crowd_mechanic_man_navy_overalls.glb",
	"crowd_spectator_woman_purple_jacket.glb",
	"crowd_spectator_man_white_polo.glb",
	"crowd_spectator_old_man_green_tshirt_cap.glb",
	"crowd_spectator_old_woman_headscarf.glb",
	"crowd_driver_man_blue_racing_suit.glb",
	"crowd_driver_woman_green_racing_suit.glb",
	"crowd_spectator_man_red_shirt_cap.glb",
	"crowd_spectator_man_green_jacket_bald.glb",
	"crowd_spectator_man_navy_suit_tie.glb",
	"crowd_marshal_man_red_vest.glb",
	"crowd_spectator_woman_pink_tshirt.glb"
]
const PROFILE_KEY := "selected_character"
var selected_id: int = 0

func _ready() -> void:
	var profile: Dictionary = SaveService.load_profile()
	selected_id = clampi(int(profile.get(PROFILE_KEY, 0)), 0, CHARACTER_COUNT - 1)

func select_character(character_id: int) -> bool:
	if character_id < 0 or character_id >= CHARACTER_COUNT:
		return false
	var profile: Dictionary = SaveService.load_profile()
	profile[PROFILE_KEY] = character_id
	if not SaveService.save_profile(profile):
		return false
	selected_id = character_id
	character_selected.emit(selected_id)
	return true

func get_character_name(character_id: int) -> String:
	if character_id < 0 or character_id >= CHARACTER_COUNT:
		return "Unknown Runner"
	return CHARACTER_NAMES[character_id]

func get_character_count() -> int:
	return CHARACTER_COUNT

func get_character_model_path(character_id: int) -> String:
	if character_id < 0 or character_id >= CHARACTER_COUNT:
		return ""
	return "res://assets/characters/" + CHARACTER_MODEL_FILES[character_id]
