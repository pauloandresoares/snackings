extends Control
## Placeholder boot screen: proves the project imports, runs and exports. Replaced by the real title screen later.

const BOOT_MARKER := "SNK_BOOT"


func _ready() -> void:
	print("%s %s" % [BOOT_MARKER, ProjectSettings.get_setting("application/config/version")])
