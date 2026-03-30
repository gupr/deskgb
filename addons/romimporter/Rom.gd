@tool
class_name Rom
extends Resource

## Orignal Rom Size
@export_custom(PROPERTY_HINT_NONE,"",PROPERTY_USAGE_DEFAULT|PROPERTY_USAGE_READ_ONLY|PROPERTY_USAGE_STORAGE)
var size:int = 0
## Rom compressed size.
@export_custom(PROPERTY_HINT_NONE,"",PROPERTY_USAGE_DEFAULT|PROPERTY_USAGE_READ_ONLY|PROPERTY_USAGE_STORAGE)
var compressed_size:int = 0
## Compression Method Used
@export_custom(PROPERTY_HINT_ENUM,"FASTLZ:0,DEFLATE:1,ZSTD:2,GZIP:3",PROPERTY_USAGE_DEFAULT|PROPERTY_USAGE_READ_ONLY|PROPERTY_USAGE_STORAGE)
var compressionMethod:FileAccess.CompressionMode

## Raw Rom Data. First load decompresses the stored files.
var rom:PackedByteArray = []:
	get():
		if rom.is_empty():
			rom = compressed.decompress(size,compressionMethod)
		return rom

## The compressed rom data, stored to disk.
@export var compressed:PackedByteArray


func loadRom(source_file:String,c:FileAccess.CompressionMode):
	rom = FileAccess.get_file_as_bytes(source_file)
	size = rom.size()
	if c == -1:
		var s = INF
		var best = INF
		var bestCompressed = PackedByteArray()
		for comp in [FileAccess.CompressionMode.COMPRESSION_FASTLZ,FileAccess.CompressionMode.COMPRESSION_DEFLATE,FileAccess.CompressionMode.COMPRESSION_ZSTD,FileAccess.CompressionMode.COMPRESSION_GZIP]:
			compressionMethod = comp
			compressed_size = compress()
			if s > compressed.size():
				s = compressed.size()
				best = comp
				bestCompressed = compressed
		compressionMethod = best
		compressed = bestCompressed
		compressed_size = compressed.size()
	else:
		compressionMethod = c
		compressed_size = compress()

func compress()->int:
	compressed = rom.compress(compressionMethod)
	return compressed.size()
