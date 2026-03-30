@tool
class_name RomPlugins
extends EditorPlugin

var import_plugin:RomImporter = null


func _enter_tree():
	import_plugin = RomImporter.new()
	add_import_plugin(import_plugin)


func _exit_tree():
	remove_import_plugin(import_plugin)
	import_plugin = null
