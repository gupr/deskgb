@tool
class_name RomImporter
extends EditorImportPlugin

func _get_importer_name():
	return "RomImporter"
#
func _get_visible_name():
	return "Rom Importer"

func _get_recognized_extensions():
	return ["gb","gba","gbc"]

func _get_save_extension():
	return "tres"

func _get_resource_type():
	return "Rom"

enum Presets { DEFAULT }
func _get_preset_count():
	return Presets.size()

func _get_priority():
	return 1.0

func _get_import_order() -> int:
	return 0


	
	
	
	

func _get_preset_name(preset_index):
	match preset_index:
		Presets.DEFAULT:
			return "Default"
		_:
			return "Unknown"

func _get_import_options(path, preset_index):
	return [{
			"name": "compression",
			"default_value": 0,
			"property_hint" : PROPERTY_HINT_ENUM,
			"hint_string" : "BEST:-1,FASTLZ:0,DEFLATE:1,ZSTD:2,GZIP:3"
			}]

func _get_option_visibility(path, option_name, options):
	return true

func _import(source_file, save_path, options, r_platform_variants, r_gen_files):
	#print(
	#"source_file:" , source_file, 
	#"\nsave_path:" , save_path, 
	#"\noptions:" , options, 
	#"\nr_platform_variants:" , r_platform_variants, 
	#"\nr_gen_files:" , r_gen_files
	#)
	var file = FileAccess.open(source_file, FileAccess.READ)
	if file == null:
		return FileAccess.get_open_error()
	
	var compression = FileAccess.CompressionMode.COMPRESSION_FASTLZ
	#print("option selected:", options.compression)
	match options.compression:
		-1:
			compression = -1
		0:
			compression = FileAccess.CompressionMode.COMPRESSION_FASTLZ
		1:
			compression = FileAccess.CompressionMode.COMPRESSION_DEFLATE
		2:
			compression = FileAccess.CompressionMode.COMPRESSION_ZSTD
		3:
			compression = FileAccess.CompressionMode.COMPRESSION_GZIP
	
	var rom = Rom.new()
	rom.loadRom(source_file,compression)
	return ResourceSaver.save(rom, "%s.%s" % [save_path, _get_save_extension()])
