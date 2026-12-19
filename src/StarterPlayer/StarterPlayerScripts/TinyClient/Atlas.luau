-- ModuleScript. Supply dimensions of the actual imported texture if resized.
local sheets = {
    Icons = {1254,1254, Karakter={54,63,530,530}, JejakRoyale={645,56,530,530}, Butik={62,650,530,530}, Jelajah={645,650,530,530}},
    Arenas = {1672,941, Warteg={4,4,828,460}, Bathroom={840,4,828,460}, Garden={4,473,828,460}, Sawah={840,473,828,460}},
}
return function(image, sheetName, key, assetUri, actualSize)
    local sheet = assert(sheets[sheetName], "Unknown sheet")
    local rect = assert(sheet[key], "Unknown tile")
    local sx = actualSize and actualSize.X / sheet[1] or 1
    local sy = actualSize and actualSize.Y / sheet[2] or 1
    image.Image = assetUri
    image.ImageRectOffset = Vector2.new(math.round(rect[1]*sx), math.round(rect[2]*sy))
    image.ImageRectSize = Vector2.new(math.round(rect[3]*sx), math.round(rect[4]*sy))
    image.ScaleType = sheetName == "Icons" and Enum.ScaleType.Fit or Enum.ScaleType.Crop
end
