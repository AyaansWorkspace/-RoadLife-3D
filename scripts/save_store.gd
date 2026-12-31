extends RefCounted
## Shared atomic ConfigFile persistence with backup recovery.
static func save_config(config: ConfigFile, path: String) -> bool:
	var temporary_path := path + ".tmp"
	var backup_path := path + ".bak"
	var write_error := config.save(temporary_path)
	if write_error != OK:
		push_warning("SaveStore: temporary write failed for %s (%s)" % [path, error_string(write_error)])
		return false
	var temporary_absolute := ProjectSettings.globalize_path(temporary_path)
	var save_absolute := ProjectSettings.globalize_path(path)
	var backup_absolute := ProjectSettings.globalize_path(backup_path)
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(backup_path):
			var remove_error := DirAccess.remove_absolute(backup_absolute)
			if remove_error != OK:
				push_warning("SaveStore: could not rotate previous backup for %s" % path)
				DirAccess.remove_absolute(temporary_absolute)
				return false
		var backup_error := DirAccess.rename_absolute(save_absolute, backup_absolute)
		if backup_error != OK:
			push_warning("SaveStore: could not protect existing save for %s" % path)
			DirAccess.remove_absolute(temporary_absolute)
			return false
	var commit_error := DirAccess.rename_absolute(temporary_absolute, save_absolute)
	if commit_error != OK:
		push_warning("SaveStore: atomic commit failed for %s (%s)" % [path, error_string(commit_error)])
		if FileAccess.file_exists(backup_path) and not FileAccess.file_exists(path):
			DirAccess.rename_absolute(backup_absolute, save_absolute)
		DirAccess.remove_absolute(temporary_absolute)
		return false
	return true

static func load_config(path: String) -> ConfigFile:
	var config := ConfigFile.new()
	if config.load(path) == OK:
		config.set_value("_save_store", "loaded", true)
		return config
	var backup := ConfigFile.new()
	if backup.load(path + ".bak") == OK:
		backup.set_value("_save_store", "loaded", true)
		push_warning("SaveStore: recovered profile from backup for %s" % path)
		return backup
	return ConfigFile.new()
