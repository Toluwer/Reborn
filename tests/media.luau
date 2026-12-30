local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local task = require("@lune/task")
local fixtures = require("./fixtures")
local function load(path)
    return assert(loadstring("local Color3, task, Vector2 = ...\n" .. fs.readFile(path)))(roblox.Color3, task, roblox.Vector2)
end
local Media = load("lib/Media.luau")
local Decoder = load("lib/ImageDecoder.luau")
local GIF = load("lib/GifDecoder.luau")
local count = 0
local function check(ok, message)
    assert(ok, message)
    count = count + 1
end
local function pixel(color, r, g, b)
    return color and math.abs(color.R * 255 - r) < 2
        and math.abs(color.G * 255 - g) < 2 and math.abs(color.B * 255 - b) < 2
end
for _, value in ipairs({123, "123", " rbxassetid://123 ", "rbxasset://textures/test.png", "rbxthumb://type=Asset&id=123&w=150&h=150"}) do
    local source = Media.Source(value)
    check(source and source.Uri ~= nil, "Roblox source rejected")
end
for _, value in ipairs({0, -2, 1.5, math.huge, "", "https://example.com/image.png", "HTTP://example.com/image.png", "//example.com/image.png", "data://image"}) do
    check(Media.Source(value) == nil, "Invalid source accepted: " .. tostring(value))
end
for _, path in ipairs({ "0", "rbxassetid://0", "file:///demo.png", "https://host/path.jpg", "//share/photo.jpg", "settings.json" }) do
    check(not Media.Source(path), "Invalid path accepted: " .. path)
end
for _, path in ipairs({ "pictures/photo.png", "C:\\pictures\\photo.png", "demo.mp4", "My files/sky.GIF" }) do
    check(Media.Source(path).Path == path, "File path changed")
end
for name, data in pairs(fixtures) do
    check(Media.Format(data, name) ~= nil, "Signature rejected: " .. name)
end
for _, name in ipairs({"sample.png", "sample.jpeg", "sample.bmp", "sample.tga", "sample.qoi"}) do
    local result, why = Decoder.Decode(fixtures[name])
    check(result ~= nil, name .. ": " .. tostring(why))
    check(#result.Frames[1].Pixels == result.Width * result.Height, name .. " has missing pixels")
end
local qoi = assert(Decoder.Decode(fixtures["sample.qoi"]))
check(pixel(qoi.Frames[1].Pixels[1], 255, 0, 0), "QOI red pixel")
check(math.abs(qoi.Frames[1].Alphas[2] - 128 / 255) < 0.001, "QOI alpha")
check(qoi.Frames[1].Alphas[3] == 0, "QOI transparent pixel")
local tga = assert(Decoder.Decode(fixtures["sample.tga"]))
check(pixel(tga.Frames[1].Pixels[1], 255, 0, 0), "TGA top-left orientation")
check(pixel(tga.Frames[1].Pixels[4], 255, 255, 255), "TGA bottom-right orientation")
local gif = assert(GIF.Decode(fixtures["sample.gif"]))
check(#gif.Frames == 2, "GIF lost animation")
check(pixel(gif.Frames[1].Pixels[1], 255, 0, 0), "GIF first frame")
check(pixel(gif.Frames[2].Pixels[1], 0, 0, 255), "GIF second frame")
check(gif.Frames[1].Delay == 0.1, "GIF timing changed")
local png = Media.PNG(2, 2, { Pixels = {
    roblox.Color3.fromRGB(255, 0, 0), roblox.Color3.fromRGB(0, 255, 0),
    roblox.Color3.fromRGB(0, 0, 255), roblox.Color3.fromRGB(255, 255, 255),
}, Alphas = {1, 0.5, 0, 1} })
local roundTrip = assert(Decoder.Decode(png))
check(pixel(roundTrip.Frames[1].Pixels[1], 255, 0, 0), "PNG encoder changed colors")
check(math.abs(roundTrip.Frames[1].Alphas[2] - 128 / 255) < 0.001, "PNG encoder changed alpha")
check(roundTrip.Frames[1].Alphas[3] == 0, "PNG encoder lost transparency")
local empty = assert(Decoder.Decode(Media.PNG(1, 1, {Pixels = {}})))
check(empty.Frames[1].Alphas[1] == 0, "Empty GIF pixel became opaque")
for _, data in ipairs({"not an image", fixtures["sample.png"]:sub(1, 24), fixtures["sample.tga"]:sub(1, 19), fixtures["sample.qoi"]:sub(1, 15)}) do
    local result = Decoder.Decode(data)
    check(result == nil, "Truncated file accepted")
end
check(Media.Format("\0\0\0\24ftypavif") == nil, "AVIF was misidentified as video")
check(Media.Format("\26\69\223\163test") == "webm", "WebM not recognized")
check(Media.Format("\0\0\0\24ftypisom") == "mp4", "MP4 not recognized")
local imported = {Version = 1, SourceBytes = 123, SourceCRC = "12345678", Width = 384, Height = 216,
    FPS = 30, FrameCount = 66, Folder = "reborn-video-12345678-384-216-30", Atlases = {
        {File = "0001.png", Frames = 45, Columns = 5, Rows = 9, Bytes = 1234, CRC = "12345678"},
        {File = "0002.png", Frames = 21, Columns = 5, Rows = 5, Bytes = 1234, CRC = "87654321"},
    }}
check(Media.ValidateVideo(imported, 123, "12345678") ~= nil, "Video import rejected")
check(Media.ValidateVideo(imported, 124, "12345678") == nil, "Replaced video accepted")
check(Media.ValidateVideo(imported, 123, "87654321") == nil, "Changed video content accepted")
for _, change in ipairs({{ "FPS", 0 }, { "FPS", 61 }, { "Width", math.huge }, { "Height", 0 },
    { "FrameCount", 65 }, { "Folder", "../escape" }, { "Folder", "https://example.com" }, { "Version", 3 }}) do
    local copy = table.clone(imported)
    copy[change[1]] = change[2]
    check(Media.ValidateVideo(copy, 123, "12345678") == nil, "Malformed video manifest accepted")
end
local invalid = table.clone(imported)
invalid.Atlases = {{File = "../0001.png", Frames = 66, Columns = 5, Rows = 9}}
check(Media.ValidateVideo(invalid, 123, "12345678") == nil, "Atlas traversal accepted")
local v2 = table.clone(imported)
v2.Version, v2.Padding, v2.FrameCount = 2, 2, 8
v2.Atlases = {{File = "0001.png", Frames = 8, Columns = 2, Rows = 4, Bytes = 1234, CRC = "12345678"}}
check(Media.ValidateVideo(v2, 123, "12345678") ~= nil, "Safe padded atlas rejected")
v2.Atlases[1].Columns = 3
check(Media.ValidateVideo(v2, 123, "12345678") == nil, "Oversized v2 sheet accepted")
local Vector2 = roblox.Vector2
local frame = {RectSize = Vector2.new(372, 210), SheetSize = Vector2.new(1860, 1890)}
local native = Vector2.new(1860 * 1024 / 1890, 1024)
for row = 0, 8 do for col = 0, 4 do
    frame.RectOffset = Vector2.new(col * 372, row * 210)
    local offset, size = Media.SpriteRect(frame, native)
    check(offset.X >= 0 and offset.Y >= 0 and offset.X + size.X <= native.X + 0.01
        and offset.Y + size.Y <= native.Y + 0.01, "Resized atlas crop escaped native texture")
end end
frame.RectOffset = Vector2.new(744, 1260)
local offset, size = Media.SpriteRect(frame, native)
check(math.abs(size.X - 372 * 1024 / 1890) < 0.001 and math.abs(offset.Y - 1260 * 1024 / 1890) < 0.001,
    "Native texture scaling regression")
local fallbackOffset, fallbackSize = Media.SpriteRect(frame, Vector2.new(0, 0))
check(math.abs(fallbackSize.X - size.X) < 0.001 and math.abs(fallbackOffset.Y - offset.Y) < 0.001, "Preload crop fallback mismatch")
local status = "Success"
local provider = {}
function provider:PreloadAsync(uris, callback)
    callback(uris[1], status)
end
local stub = { GetService = function() return provider end }
local preload = assert(loadstring("local game, task, Enum = ...\n" .. fs.readFile("lib/Media.luau")))(
    stub, task, { AssetFetchStatus = { Success = "Success" } }
).Preload
local loaded, reason = preload("sample")
check(loaded and reason == nil, "Successful load returned an error")
status = "Failure"
loaded, reason = preload("sample")
check(not loaded and type(reason) == "string", "Failed load returned no reason")
loaded, reason = preload("sample", function() return false end)
check(not loaded and reason == "Cancelled", "Cancellation was ignored")
local loader = load("lib/Media.luau")
loader.Runtime = function() return nil end
check(not loader.Load("pictures/local.png"), "Local image accepted")
check(not loader.Load("sample.webm", { AllowVideo = true }), "Local video accepted")
check(loader.Load("123").Kind == "image", "Image asset failed")
for _, kind in ipairs({ "video", "Video" }) do
    check(loader.Load(123, { MediaType = kind }).Kind == "video", "Video asset failed")
end
local memory = table.clone(fixtures)
local runtime = {
    readfile = function(path) return assert(memory[path]) end,
    writefile = function(path, bytes) memory[path] = bytes end,
    getcustomasset = function(path) return path end,
}

loader.Runtime = function(name) return runtime[name] end
loader.Preload = function() return true end
local animation = assert(loader.Load(memory["sample.gif"], { DecodeGIF = GIF.Decode }))
check(#animation.Frames == 2 and animation.Frames[2].Delay == 0.1, "GIF publication lost frame timing")
local empty, emptyError = loader.Load(memory["sample.gif"], { DecodeGIF = function() return { Frames = {} } end })
check(not empty and emptyError == "Image has no frames", "Empty animations must fail cleanly")
local cancelled = loader.Load(memory["sample.gif"], { DecodeGIF = GIF.Decode }, function() return false end)
check(not cancelled, "Cancelled load should not publish")

local png = memory[animation.Frames[1].Uri]
memory["bad.ico"] = string.char(0, 0, 1, 0, 1, 0)
check(not loader.Load(memory["bad.ico"]), "Incomplete icon directory")
local entry = string.char(1, 1, 0, 0, 1, 0, 32, 0) .. string.pack("<I4I4", #png, 22)
memory["good.ico"] = memory["bad.ico"] .. entry .. png
local icon = assert(loader.Load(memory["good.ico"]))
check(memory[icon.Uri] == png, "Embedded PNG changed during icon loading")
check(loader.Load(buffer.fromstring(png)).Uri ~= nil, "Buffer rejected")
check(loader.Source("BM-images/photo.png").Path ~= nil, "Filename mistaken for a bitmap")
memory["reborn-backgrounds/picture.png"] = png
check(loader.Load("reborn-backgrounds/picture.png").Uri ~= nil, "Local PNG failed")
check(#loader.Load("sample.gif", { DecodeGIF = GIF.Decode }).Frames == 2, "Local GIF failed")
check(not loader.Load("missing.png"), "Missing file accepted")
print(string.format("%d media checks passed", count))
