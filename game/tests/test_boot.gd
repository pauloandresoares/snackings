extends TestCase
## Guards the project settings the Android build and release depend on.


func test_version_matches_export_preset() -> void:
	var config := ConfigFile.new()
	assert_eq(config.load("res://export_presets.cfg"), OK, "export_presets.cfg loads")
	var preset_version: String = config.get_value("preset.0.options", "version/name", "")
	assert_eq(preset_version, ProjectSettings.get_setting("application/config/version"), "preset version")


func test_portrait_orientation() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/handheld/orientation"), 1, "portrait")


func test_boot_scene_loads() -> void:
	var scene: PackedScene = load("res://scenes/boot/boot.tscn")
	assert_true(scene != null and scene.can_instantiate(), "boot scene instantiates")
