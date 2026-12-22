extends RefCounted
## Trimmed regions share one backing texture per sheet. Feet align to each region's bottom.
const BREAKS := "res://art/round_cast/breaks.png"
const PLAY := "res://art/round_cast/play.png"
const WALK := "res://art/round_cast/walk.png"
const POSES := "res://art/round_cast/poses.png"
const PETS := "res://art/round_cast/pets.png"


static func row(path: String, regions: Array[Rect2]) -> Array[AtlasTexture]:
	var sheet := load(path) as Texture2D
	var result: Array[AtlasTexture] = []
	for region in regions:
		var frame := AtlasTexture.new()
		frame.atlas = sheet
		frame.region = region
		frame.filter_clip = true
		result.append(frame)
	return result
