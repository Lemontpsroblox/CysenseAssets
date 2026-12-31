--[[
============================================================
 sin of maaaul.xyz  //  sin ruins games
 Cysense Client v1.5

 TABLE OF CONTENTS
 01  Bootstrap & Constants
 02  Logging
 03  Asset Loading
 04  Nametags
 05  WindUI Themes & Window
 06  Loading Screen
 07  Main Startup
 08  Core Helpers & UI Wrapper
 09  Combat Modules
 10  Utilities Modules
 11  Movement Modules
 12  Visuals Modules
 13  Exploit Modules
 14  Config System
 15  Autosave & Persistence
 16  Runtime & Shutdown
============================================================
]]

-- sin of maaaul.xyz
-- sin ruins games
-- ============================================================
-- 01  BOOTSTRAP & CONSTANTS
-- ============================================================

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = nil

local env = (type(getgenv) == "function" and getgenv()) or _G

local function DetectMobileDevice()
local uis = game:GetService("UserInputService")
local touch = uis.TouchEnabled == true
local keyboard = uis.KeyboardEnabled == true
local isDelta = false
pcall(function()
if type(identifyexecutor) == "function" then
local a, b = identifyexecutor()
local name = (tostring(a or "") .. " " .. tostring(b or "")):lower()
isDelta = name:find("delta", 1, true) ~= nil
end
end)
return (touch and not keyboard) or (touch and isDelta)
end





local ROOT_FOLDER = "CysenseClient"
local ASSET_FOLDER = "CysenseAssets"
local AUTOSAVE_PATH = ROOT_FOLDER .. "/autosave.json"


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



local DEBUG = false
local LOG_PATH = ROOT_FOLDER .. "/log.txt"


local OWNER_USERNAME = {unanchoredchaos = true, idif_soldler = true, compyshiro = true}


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


-- ============================================================
-- 02  LOGGING
-- ============================================================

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

local LOG_W, LOG_H, HEADER_H = 430, 230, 30

local frame = Instance.new("Frame")

frame.AnchorPoint = Vector2.new(0, 1)
frame.Position = UDim2.new(0, 8, 1, -8)
frame.Size = UDim2.fromOffset(156, HEADER_H)
frame.BackgroundColor3 = Color3.fromRGB(9, 8, 6)
frame.BackgroundTransparency = 0.08
frame.BorderSizePixel = 0
frame.Parent = gui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 10)
frameCorner.Parent = frame

local frameStroke = Instance.new("UIStroke")
frameStroke.Color = GOLD_DARK
frameStroke.Thickness = 1.4
frameStroke.Transparency = 0.15
frameStroke.Parent = frame

local dot = Instance.new("Frame")
dot.Size = UDim2.fromOffset(6, 6)
dot.Position = UDim2.new(0, 11, 0, 12)
dot.BackgroundColor3 = GOLD_LIGHT
dot.BorderSizePixel = 0
dot.Parent = frame

local dotCorner = Instance.new("UICorner")
dotCorner.CornerRadius = UDim.new(1, 0)
dotCorner.Parent = dot

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -30, 0, HEADER_H)
title.Position = UDim2.new(0, 24, 0, 0)
title.BackgroundTransparency = 1
title.Text = "CYSENSE  /  LOG"
title.TextColor3 = GOLD_LIGHT
title.Font = Enum.Font.GothamBold
title.TextSize = 11
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local header = Instance.new("TextButton")
header.Size = UDim2.new(1, 0, 0, HEADER_H)
header.BackgroundTransparency = 1
header.Text = ""
header.AutoButtonColor = false
header.ZIndex = 5
header.Parent = frame

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -16, 1, -(HEADER_H + 10))
scroll.Position = UDim2.new(0, 8, 0, HEADER_H + 4)
scroll.BackgroundColor3 = Color3.fromRGB(14, 12, 9)
scroll.BackgroundTransparency = 0.35
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 3
scroll.ScrollBarImageColor3 = GOLD_DARK
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Visible = false
scroll.Parent = frame

local scrollCorner = Instance.new("UICorner")
scrollCorner.CornerRadius = UDim.new(0, 7)
scrollCorner.Parent = scroll

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, -10, 0, 0)
label.Position = UDim2.new(0, 5, 0, 3)
label.AutomaticSize = Enum.AutomaticSize.Y
label.BackgroundTransparency = 1
label.Text = ""
label.TextColor3 = Color3.fromRGB(232, 224, 207)
label.Font = Enum.Font.Code
label.TextSize = 11
label.TextWrapped = true
label.RichText = false
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextYAlignment = Enum.TextYAlignment.Top
label.Parent = scroll

local function makeButton(text, offset, callback)

local button = Instance.new("TextButton")
button.Size = UDim2.fromOffset(48, 20)
button.Position = UDim2.new(1, offset, 0, 5)
button.BackgroundColor3 = Color3.fromRGB(24, 20, 13)
button.AutoButtonColor = false
button.BorderSizePixel = 0
button.Text = text
button.TextColor3 = GOLD_LIGHT
button.Font = Enum.Font.GothamBold
button.TextSize = 10
button.ZIndex = 6
button.Visible = false
button.Parent = frame

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 6)
corner.Parent = button

local stroke = Instance.new("UIStroke")
stroke.Color = GOLD_DARK
stroke.Thickness = 1
stroke.Transparency = 0.35
stroke.Parent = button

button.MouseButton1Click:Connect(callback)

return button

end

local expanded = false

local function ToggleLog(force)

if force ~= nil then
expanded = force and true or false
else
expanded = not expanded
end

scroll.Visible = expanded

for _, button in ipairs(frame:GetChildren()) do
if button:IsA("TextButton") and button ~= header then
button.Visible = expanded
end
end

frame.Size = expanded and UDim2.fromOffset(LOG_W, LOG_H) or UDim2.fromOffset(156, HEADER_H)
frameStroke.Color = expanded and GOLD_LIGHT or GOLD_DARK

end

makeButton("Clear", -58, function()
table.clear(logLines)
logFileDirty = true
RefreshLogGui()
end)

makeButton("Copy", -112, function()

if type(setclipboard) == "function" then
local ok = pcall(setclipboard, table.concat(logLines, "\n"))
Log(ok and "INFO" or "WARN", ok and "log copied to the clipboard" or "could not copy the log")
else
Log("WARN", "setclipboard is not available, read the log from " .. LOG_PATH)
end

end)

header.MouseButton1Click:Connect(function()
ToggleLog()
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
env.CysenseLogToggle = ToggleLog

end


task.spawn(function()

while logAlive do

task.wait(1)

if DEBUG and logFileReady and logFileDirty and type(writefile) == "function" then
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





local PNG_HEADER = string.char(
137, 80, 78, 71, 13, 10, 26, 10
)

local function IsValidPNG(data)
return type(data) == "string"
and #data > 8
and data:sub(1, 8) == PNG_HEADER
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





local function LoadAsset(fileName)

local path = ASSET_FOLDER .. "/" .. fileName



if IsFile(path) and type(readfile) == "function" then

local success, data = pcall(readfile, path)

if success and IsValidPNG(data) then

local asset = GetCustomAsset(path)

if asset then
Log("INFO", "asset " .. fileName .. ": loaded from the saved file")
return asset
end

Log("WARN", "asset " .. fileName .. ": saved file exists but could not be turned into an asset")

else
Log("WARN", "asset " .. fileName .. ": saved file is not a valid PNG, downloading it again")
end

end



local data = nil

for _, baseUrl in ipairs(BASE_URLS) do

data = DownloadData(baseUrl .. fileName)

if data then
break
end

end

if not data then
Log("WARN", "asset " .. fileName .. ": download failed")
return ""
end



if not IsValidPNG(data) then
Log("WARN", "asset " .. fileName .. ": the download is not a PNG (" .. #data .. " bytes), starts with: "
.. data:sub(1, 40):gsub("%c", " "))
return ""
end



if type(writefile) ~= "function" then
Log("WARN", "asset " .. fileName .. ": writefile unavailable")
return ""
end

local success, err = pcall(function()
writefile(path, data)
end)

if not success then
Log("WARN", "asset " .. fileName .. ": save failed: " .. tostring(err))
return ""
end



if type(readfile) == "function" then

local readSuccess, savedData = pcall(readfile, path)

if not readSuccess or not IsValidPNG(savedData) then
Log("WARN", "asset " .. fileName .. ": the saved file did not verify")
return ""
end

end



local asset = GetCustomAsset(path)

if not asset then
Log("WARN", "asset " .. fileName .. ": getcustomasset returned nothing")
return ""
end

Log("INFO", "asset " .. fileName .. ": downloaded and loaded")

return asset
end


-- ============================================================
-- 03  ASSET LOADING
-- ============================================================

local function LoadAllAssets()

local files = {
Background = "background.png",
Logo = "CysenseClient.png",
Community = "community.png",
Crown = "cysensecrown.png",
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

Background = results.Background or ""
Logo = results.Logo or ""
Community = results.Community or ""
CrownAsset = results.Crown or ""

end





local TweenService = game:GetService("TweenService")

local function IsOwnerPlayer(player)
return player ~= nil and OWNER_USERNAME[string.lower(player.Name)] == true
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





-- ============================================================
-- 04  NAMETAGS
-- ============================================================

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





local function CreateOwnerNametag(player, character)

RemoveOwnerTag(player)

local Head = character:WaitForChild("Head", 10)

if not Active or not Head then
return
end

if player.Character ~= character
or player.Parent ~= Players then
return
end



local Billboard = Instance.new("BillboardGui")

Billboard.Name = "CysenseOwnerTag"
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





local function IsOwner(player)

return OWNER_USERNAME[string.lower(player.Name)] == true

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

do
local RunService = game:GetService("RunService")
local function isFirstPerson()
local camera = workspace.CurrentCamera
if not camera or camera.CameraType ~= Enum.CameraType.Custom then return false end
if LocalPlayer.CameraMode == Enum.CameraMode.LockFirstPerson then return true end
local subject = camera.CameraSubject
local char = LocalPlayer.Character
if subject and char and subject:IsA("Humanoid") and subject.Parent == char then
local head = char:FindFirstChild("Head")
if head and head:IsA("BasePart") then
return (camera.CFrame.Position - head.Position).Magnitude < 1.5
end
end
return false
end
local renderConn = RunService.RenderStepped:Connect(function()
if not Active then return end
local localFirst = isFirstPerson()
for player, tag in pairs(PlayerTags) do
if tag and tag.Parent then
local want = not (player == LocalPlayer and localFirst)
if tag.Enabled ~= want then tag.Enabled = want end
end
end
end)
TrackConnection(renderConn)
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





-- ============================================================
-- 05  WINDUI THEMES & WINDOW
-- ============================================================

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





local THEME_ORDER = {"Cysense Gold", "Cysense Crimson", "Cysense Emerald", "Cysense Violet", "Cysense Frost"}

local function BuildThemeTable(WindUI, name, palette)

local function grad(c1, c2, rotation)
return WindUI:Gradient({
["0"] = {Color = Color3.fromHex(c1), Transparency = 0},
["100"] = {Color = Color3.fromHex(c2), Transparency = 0},
}, {Rotation = rotation or 45})
end

return {
Name = name,

Accent = grad(palette.a1, palette.a2, 45),
Dialog = Color3.fromHex(palette.dialog),
Outline = Color3.fromHex(palette.accent),
Text = Color3.fromHex(palette.text),
Placeholder = Color3.fromHex(palette.placeholder),
Background = Color3.fromHex(palette.background),
Button = Color3.fromHex(palette.button),
Icon = Color3.fromHex(palette.accent),
Toggle = Color3.fromHex(palette.accent),
Slider = Color3.fromHex(palette.accent),
Checkbox = Color3.fromHex(palette.accent),
Primary = Color3.fromHex(palette.accent),
SliderIcon = Color3.fromHex(palette.placeholder),

PanelBackground = Color3.fromHex(palette.panel),
PanelBackgroundTransparency = 0.35,
ElementBackground = Color3.fromHex(palette.element),
ElementBackgroundTransparency = 0,

LabelBackground = Color3.fromHex("#000000"),
LabelBackgroundTransparency = 0.35,

DropdownTabBackground = Color3.fromHex(palette.element),
DropdownBackground = Color3.fromHex(palette.dialog),

TabBackground = Color3.fromHex(palette.background),
TabBackgroundHover = Color3.fromHex(palette.element),
TabBackgroundHoverTransparency = 0,
TabBackgroundActive = Color3.fromHex(palette.panel),
TabBackgroundActiveTransparency = 0,
}

end

local function RegisterCysenseThemes(WindUI)

if type(WindUI.AddTheme) ~= "function" or type(WindUI.Gradient) ~= "function" then
return nil
end

local palettes = {
["Cysense Gold"] = {
a1 = "#FFE08A", a2 = "#B8860B", accent = "#E8B645", dialog = "#14110B",
background = "#070605", panel = "#15110B", element = "#1C1710",
text = "#FFF8E7", placeholder = "#A99A7C", button = "#C79A2E",
},
["Cysense Crimson"] = {
a1 = "#FF8A8A", a2 = "#8E1B1B", accent = "#E5484D", dialog = "#140A0A",
background = "#070505", panel = "#150B0B", element = "#1C1010",
text = "#FFF1F1", placeholder = "#A67C7C", button = "#B91C1C",
},
["Cysense Emerald"] = {
a1 = "#8AF5C8", a2 = "#047857", accent = "#34D399", dialog = "#0A1410",
background = "#050807", panel = "#0B1511", element = "#0F1D17",
text = "#ECFDF5", placeholder = "#7BA895", button = "#047857",
},
["Cysense Violet"] = {
a1 = "#D6CCFF", a2 = "#6D28D9", accent = "#A78BFA", dialog = "#120B22",
background = "#07050B", panel = "#120C1E", element = "#191130",
text = "#F5F3FF", placeholder = "#9B8CC4", button = "#6D28D9",
},
["Cysense Frost"] = {
a1 = "#B8F6FF", a2 = "#0284C7", accent = "#38BDF8", dialog = "#08141D",
background = "#04070A", panel = "#0A141C", element = "#0E1C26",
text = "#F0F9FF", placeholder = "#7FA3B8", button = "#0369A1",
},
}

local first = nil
for _, name in ipairs(THEME_ORDER) do
local ok = pcall(function()
WindUI:AddTheme(BuildThemeTable(WindUI, name, palettes[name]))
end)
if ok then
first = first or name
end
end

return first
end

local function BuildWindowConfig(useImages, themeName)

local uis = game:GetService("UserInputService")
local cam = workspace.CurrentCamera
local viewport = cam and cam.ViewportSize or Vector2.new(1280, 720)
local touch = uis.TouchEnabled == true
local mobile = DetectMobileDevice() or (touch and (viewport.X < 1024 or viewport.Y < 600))
local winW = mobile and math.clamp(viewport.X * 0.94, 300, 760) or 640
local winH = mobile and math.clamp(viewport.Y * 0.88, 240, 540) or 500
local sideBar = mobile and (viewport.X < 520 and 104 or 128) or 172

local config = {

Title = "Cysense Client",
Author = "Unstable SMP FFA  •  by .fakenoah  •  sin of maaaul.xyz",

Folder = "CysenseClient",
Theme = themeName or "Dark",
ToggleKey = Enum.KeyCode.Insert,

Size = UDim2.fromOffset(winW, winH),
MinSize = mobile and Vector2.new(280, 220) or Vector2.new(560, 400),
MaxSize = mobile and Vector2.new(math.max(320, viewport.X - 4), math.max(240, viewport.Y - 4)) or Vector2.new(860, 560),
Radius = 18,
NewElements = true,
Resizable = true,
Acrylic = false,
Transparent = true,
ShadowTransparency = 0.45,
HideSearchBar = false,
ScrollBarEnabled = true,
SideBarWidth = sideBar,
Topbar = {
Height = mobile and 46 or 54,
ButtonsType = "Default",
},

OpenButton = {

Title = "CYSENSE",

Enabled = true,
Draggable = true,

Scale = mobile and 0.72 or 0.58,
CornerRadius = UDim.new(0, 18),
StrokeThickness = 2,

Color = ColorSequence.new({

ColorSequenceKeypoint.new(0, GOLD_DARK),
ColorSequenceKeypoint.new(0.5, GOLD_LIGHT),
ColorSequenceKeypoint.new(1, GOLD_DARK),

}),

},

}

if useImages and Logo ~= "" then
config.Icon = Logo
config.IconThemed = false
config.OpenButton.Icon = Logo
end

if useImages and Background ~= "" then
config.Background = Background
config.BackgroundImageTransparency = 0.82
end

return config
end

local function CreateWindow(WindUI)

local themeName = nil

local themeOk, themeResult = pcall(RegisterCysenseThemes, WindUI)
if themeOk then
themeName = themeResult
else
Log("WARN", "custom themes failed: " .. tostring(themeResult))
end

if themeName then
Log("INFO", "custom theme registered: " .. themeName)
end

local success, window = pcall(function()
return WindUI:CreateWindow(BuildWindowConfig(true, themeName))
end)

if success and window then
Log("INFO", "window created")
return window
end

Log("WARN", "window with images failed, retrying without them: " .. tostring(window))

success, window = pcall(function()
return WindUI:CreateWindow(BuildWindowConfig(false, themeName))
end)

if success and window then
Log("INFO", "window created without images")
return window
end

if themeName then
Log("WARN", "custom theme window failed, retrying with stock theme: " .. tostring(window))
success, window = pcall(function()
return WindUI:CreateWindow(BuildWindowConfig(false, "Dark"))
end)
if success and window then
Log("INFO", "window created with fallback theme")
return window
end
end

Log("ERROR", "window creation failed: " .. tostring(window))
return nil
end





-- ============================================================
-- 06  LOADING SCREEN
-- ============================================================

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
if type(writefile) ~= "function" then
error("Executor filesystem is missing writefile().")
end

local customAssetFunction = getcustomasset or getsynasset
if type(customAssetFunction) ~= "function" then
error("Executor is missing getcustomasset() / getsynasset().")
end

local filePath = ASSET_FOLDER .. "/" .. fileName
local fileExists = false

if type(isfile) == "function" then
local ok, result = pcall(isfile, filePath)
fileExists = ok and result == true
elseif type(readfile) == "function" then
local ok = pcall(readfile, filePath)
fileExists = ok
end

if not fileExists then
local data = FetchUrl(BASE_URL .. fileName)
if data:sub(1, 8) ~= "\137PNG\r\n\26\n" then
error(fileName .. " did not return a valid PNG file.")
end
writefile(filePath, data)
end

local ok, assetUri = pcall(customAssetFunction, filePath)
if not ok or type(assetUri) ~= "string" then
error("Could not register local asset: " .. fileName)
end

return assetUri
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

Make("TextLabel", {
Name = "SinWatermark",
Position = UDim2.fromOffset(0, 6),
Size = UDim2.fromOffset(1100, 22),
BackgroundTransparency = 1,
Font = Enum.Font.Arcade,
Text = "sin of maaaul.xyz  //  sin ruins games",
TextColor3 = GOLD_LIGHT,
TextTransparency = 0.22,
TextSize = 16,
TextXAlignment = Enum.TextXAlignment.Center,
ZIndex = 20,
}, Layout)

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

ApplyAsset("CysenseclientText.png", Logo, "Loading Cysense identity...")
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





-- ============================================================
-- 07  MAIN STARTUP
-- ============================================================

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

logFileReady = rootOk
Log("INFO", "folders: root=" .. tostring(rootOk) .. " assets=" .. tostring(assetOk))

if not IsFile(AUTOSAVE_PATH) and type(writefile) == "function" then
pcall(writefile, AUTOSAVE_PATH, "{}")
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

pcall(function()
if type(Window.SetToggleKey) == "function" then
Window:SetToggleKey(Enum.KeyCode.Insert)
end
end)
Log("INFO", "window toggle key: Insert")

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

-- ============================================================
-- 08  CORE HELPERS
-- ============================================================

local K = {}

-- Device detection: PC and mobile run separate code paths.
do
local uis = game:GetService("UserInputService")
local executor = ""
pcall(function()
if type(identifyexecutor) == "function" then
local a, b = identifyexecutor()
executor = tostring(a or "") .. " " .. tostring(b or "")
end
end)
local lowerExec = string.lower(executor)
local isDelta = lowerExec:find("delta", 1, true) ~= nil
local touch = uis.TouchEnabled == true
local keyboard = uis.KeyboardEnabled == true
local mobile = DetectMobileDevice()
K.executorName = executor
K.isDelta = isDelta
K.isMobile = mobile == true
K.isPC = not K.isMobile
K.device = K.isMobile and "mobile" or "pc"
Log("INFO", "device: " .. K.device .. " | touch=" .. tostring(touch) .. " keyboard=" .. tostring(keyboard) .. " executor=" .. executor)
end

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
GlobalAntiKB = false,
}

K.humanizeOn = true
K.jitterMax = 1
K.aimJitter = 0.2
K.maceCooldown = 6
K.maceTargetMode = "Nearest"
K.killAuraOn = false
K.auraAutoHit = true
K.killAuraMode = "Nearest"
K.killAuraRange = 3.4
K.killAuraCps = 8
K.auraFov = 360
K.auraRequireLos = true
K.auraRequireWeapon = true
K.triggerBotOn = false
K.triggerBotFov = 12
K.triggerBotDelay = 0.12
K.stripForeignFlag = true
K.antiFallOn = false
K.antiKick = false
K.sniffOut = false
K.sniffIn = false
K.sniffRate = 8
K.stunSlamOn = true
K.autoSpearOn = false
K.autoSpearRange = 8
K.tridentMaceOn = false
K.tridentMaceRange = 12
K.autoWindOn = false
K.windSetupRange = 6
K.blockOn = false
K.blockRange = 3.5
K.blockHoldTicks = 5
K.autoThrowOn = false
K.throwItem = "Ender Pearl"
K.throwRange = 20
K.throwFov = 45
K.targetHudOn = false
K.netOutCount = 0
K.netInCount = 0

function K.randFloat(a, b)
if b <= a then return a end
return a + math.random() * (b - a)
end

function K.jitterTicks(base)
base = tonumber(base) or 0
if not K.humanizeOn then return base end
local extra = math.floor(tonumber(K.jitterMax) or 0)
if extra <= 0 then return base end
return base + math.random(0, extra)
end

function K.jitterSeconds(base)
base = tonumber(base) or 0
if not K.humanizeOn then return base end
local extra = tonumber(K.jitterMax) or 0
if extra <= 0 then return base end
return base + math.random() * extra * 0.012
end

function K.aimJitterAngles(yaw, pitch)
if not K.humanizeOn then return yaw, pitch end
local deg = tonumber(K.aimJitter) or 0
if deg <= 0 then return yaw, pitch end
local jitter = math.rad(deg)
return yaw + (math.random() * 2 - 1) * jitter,
math.clamp(pitch + (math.random() * 2 - 1) * jitter, -1.45, 1.45)
end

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
if type(btFn) == "function" then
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

table.insert(Controller.onTick, onPostTick)

-- Virtual input helpers: safe on mobile executors where Input.enabled can be false.
local function virtualSet(action, down)
if type(Input) ~= "table" or type(Input.setVirtual) ~= "function" then return false end
local wasEnabled = Input.enabled == true
local ok = pcall(function()
if not wasEnabled then Input.enabled = true end
Input.setVirtual(action, down)
end)
if not wasEnabled then pcall(function() Input.enabled = false end) end
return ok
end

local function virtualTap(action)
if type(Input) ~= "table" or type(Input.setVirtual) ~= "function" then return false end
local down = false
if type(Input.isDown) == "function" then
local okDown, res = pcall(Input.isDown, action)
down = okDown and res == true
end
local wasEnabled = Input.enabled == true
local ok = pcall(function()
if not wasEnabled then Input.enabled = true end
if down then Input.setVirtual(action, false) end
Input.setVirtual(action, true)
if not down then
task.defer(function() pcall(Input.setVirtual, action, false) end)
end
end)
if not wasEnabled then pcall(function() Input.enabled = false end) end
return ok
end

K.ourTicks = {}
local tickErrors = {}

function K.guard(name, fn)
local wrapper = function(...)
local ok, err = xpcall(fn, function(e)
return debug.traceback(tostring(e), 2)
end, ...)
if not ok then
local n = (tickErrors[name] or 0) + 1
tickErrors[name] = n
if n <= 3 or n % 200 == 0 then
Log("ERROR", name .. " tick error #" .. n .. ": " .. tostring(err))
end
pcall(onPostTick)
end
end
K.ourTicks[wrapper] = true
return wrapper
end


function K.sideJob()
return K.potionJob ~= nil or K.potionBusy == true or K.lungeBusy == true
end

K.extraActive = {}
K.extraCancel = {}
function K.extraBusy(except)
for id, active in pairs(K.extraActive or {}) do
if active and id ~= except then return true end
end
return false
end
function K.extraStopAll()
for _, cancel in pairs(K.extraCancel or {}) do pcall(cancel) end
for id in pairs(K.extraActive or {}) do K.extraActive[id] = nil end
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

-- ============================================================
-- UI WRAPPER & TABS
-- ============================================================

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

K.quick = {}

function K.quickPaint(q)
if not q.btn then return end
local entry = K.entryByEl[q.toggleEl]
local on = entry ~= nil and entry.value == true
local label = q.text .. (on and ": ON" or ": OFF")
if q.btn.Text ~= label then q.btn.Text = label end
local stroke = q.btn:FindFirstChild("Stroke")
if stroke and stroke:IsA("UIStroke") then
stroke.Color = on and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(70, 50, 10)
stroke.Transparency = on and 0.05 or 0.35
end
local accent = q.btn:FindFirstChild("Accent")
if accent and accent:IsA("Frame") then
accent.BackgroundTransparency = on and 0.2 or 0.6
end
end

function K.quickFlip(q)
local entry = K.entryByEl[q.toggleEl]
if not entry then return end
local newVal = not (entry.value == true)
entry.value = newVal
pcall(function() q.toggleEl:Set(newVal) end)
if entry.cb then pcall(entry.cb, newVal) end
K.autosaveDirty = true
if K.cfgOnChange then pcall(K.cfgOnChange) end
notify(q.name, newVal and "Enabled" or "Disabled")
K.quickPaint(q)
end

function K.buildQuickGui(q)
if q.gui or not K.makeFloatBtn then return end
local ok, gui, btn = pcall(K.makeFloatBtn, q.text, function() K.quickFlip(q) end, q.xOffset, function() return q.locked end, q.yScale)
if not ok or not gui or not btn then return end
q.gui, q.btn = gui, btn
btn.TextSize = 11
btn.TextWrapped = true
gui.Enabled = q.btnOn
K.quickPaint(q)
end

function K.registerQuick(tab, id, name, toggleEl, text, xOffset, yScale)
local q = {id = id, name = name, text = text, toggleEl = toggleEl, xOffset = xOffset, yScale = yScale, btnOn = false, locked = false}
K.quick[id] = q
q.buttonEl = tab:Toggle({
Title = name .. " Button",
Desc = "Mobile: shows a floating " .. text .. " button that turns " .. name .. " on or off with one tap, no menu needed.",
Default = false,
Callback = function(val)
q.btnOn = val and true or false
if q.gui then q.gui.Enabled = q.btnOn end
end,
})
q.lockEl = tab:Toggle({
Title = "Lock " .. name .. " Button",
Desc = "Pins the floating button so taps never drag it. Needs the " .. name .. " button on.",
Default = false,
Callback = function(val)
if val and not K.loading and not q.btnOn then
notify(name, "Turn the " .. name .. " button on first!")
q.locked = false
K.forceToggle(q.lockEl, false)
else
q.locked = val and true or false
end
end,
})
K.buildQuickGui(q)
return q
end


-- ============================================================
-- UI TABS & INFO
-- ============================================================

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

InfoTab:Paragraph({
Title = "sin of maaaul.xyz",
Desc = "sin ruins games",
})

local CombatTab = Window:Tab({Title = "Combat", Icon = "swords"})
local UtilitiesTab = Window:Tab({Title = "Utilities", Icon = "wrench"})
local MovementTab = Window:Tab({Title = "Movement", Icon = "footprints"})
local VisualsTab = Window:Tab({Title = "Visuals", Icon = "eye"})
local SettingsTab = Window:Tab({Title = "Settings", Icon = "settings"})
local TestingTab = Window:Tab({Title = "Testing", Icon = "flask-conical"})
local ExploitsTab = Window:Tab({Title = "Exploits", Icon = "skull"})

-- ============================================================
-- 09  UTILITIES MODULES
-- ============================================================

UtilitiesTab:Section({ Title = "Auto Shield Break" })

K.qEl_shield = UtilitiesTab:Toggle({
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

K.registerQuick(UtilitiesTab, "shield", "Auto Shield Break", K.qEl_shield, "SHIELD BREAK", -550, 0.15)

UtilitiesTab:Section({ Title = "Auto Block Hit" })

K.qEl_block = UtilitiesTab:Toggle({
Title = "Auto Block Hit",
Desc = "When a player gets close in front of you with clear line of sight, raises your shield for a moment, then swaps back to your weapon and swings at them. Needs a shield in the hotbar.",
Default = false,
Callback = function(val)
K.blockOn = val and true or false
end,
})

UtilitiesTab:Slider({
Title = "Block Range",
Desc = "Blocks. How close a player has to be to trigger the block.",
Step = 0.5,
Value = {Min = 2, Max = 5, Default = 3.5},
Callback = function(val)
K.blockRange = math.clamp(tonumber(val) or 3.5, 2, 5)
end,
})

UtilitiesTab:Slider({
Title = "Block Hold Ticks",
Desc = "Ticks the shield stays up before the counter swing. 20 ticks = 1 second.",
Step = 1,
Value = {Min = 2, Max = 12, Default = 5},
Callback = function(val)
K.blockHoldTicks = math.floor(math.clamp(tonumber(val) or 5, 2, 12))
end,
})

K.registerQuick(UtilitiesTab, "block", "Auto Block Hit", K.qEl_block, "BLOCK HIT", -150, 0.15)

UtilitiesTab:Section({ Title = "Auto Throw" })

K.qEl_throw = UtilitiesTab:Toggle({
Title = "Auto Throw",
Desc = "Throws a pearl, trident or throwing disc on a ballistic arc at the closest player to your crosshair. Pearl physics are exact; trident and disc arcs are estimated from their item stats.",
Default = false,
Callback = function(val)
K.autoThrowOn = val and true or false
end,
})

UtilitiesTab:Dropdown({
Title = "Throw Item",
Desc = "Which item gets thrown. It needs to be in your hotbar.",
Values = {"Ender Pearl", "Trident", "Throwing Disc"},
Value = "Ender Pearl",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.throwItem = option end
end,
})

UtilitiesTab:Slider({
Title = "Throw Range",
Desc = "Blocks. Max distance to the target. A disc fades past 27 blocks.",
Step = 1,
Value = {Min = 4, Max = 40, Default = 20},
Callback = function(val)
K.throwRange = math.clamp(tonumber(val) or 20, 4, 40)
end,
})

UtilitiesTab:Slider({
Title = "Throw FOV",
Desc = "Degrees around your crosshair to look for a target.",
Step = 5,
Value = {Min = 10, Max = 180, Default = 45},
Callback = function(val)
K.throwFov = math.clamp(tonumber(val) or 45, 10, 180)
end,
})


K.registerQuick(UtilitiesTab, "throw", "Auto Throw", K.qEl_throw, "AUTO THROW", -350, 0.15)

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

-- ============================================================
-- MODULE: FLOATING BUTTONS
-- ============================================================

local function makeFloatBtn(text, callback, xOffset, lockFn, yScale)
local gui = Instance.new("ScreenGui")
gui.Name = "CysenseFloat_" .. tostring(text):gsub("%W", "")
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 500
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Enabled = false
local parented = pcall(function() gui.Parent = GetGuiParent() end)
if not parented or not gui.Parent then
gui.Parent = LP:WaitForChild("PlayerGui")
end

local btnUIS = game:GetService("UserInputService")
local btnCam = workspace.CurrentCamera
local btnViewport = btnCam and btnCam.ViewportSize or Vector2.new(1280, 720)
local touchDevice = DetectMobileDevice() or (btnUIS.TouchEnabled == true and (btnViewport.X < 1024 or btnViewport.Y < 600))
local BTN_SIZE = touchDevice and 92 or 84
local homeLeft = math.clamp(btnViewport.X + (xOffset or 0), 8, math.max(8, btnViewport.X - BTN_SIZE - 8))
local homeTop = math.clamp(btnViewport.Y * (yScale or 0.5), 8, math.max(8, btnViewport.Y - BTN_SIZE - 8))
local home = UDim2.fromOffset(homeLeft, homeTop)

local btn = Instance.new("TextButton")
btn.Size = UDim2.fromOffset(BTN_SIZE, BTN_SIZE)
btn.Position = home
btn.AnchorPoint = Vector2.new(0, 0)
btn.BackgroundColor3 = Color3.fromRGB(232, 182, 69)
btn.BackgroundTransparency = 0.05
btn.AutoButtonColor = false
btn.Active = true
btn.TextColor3 = Color3.fromRGB(0, 0, 0)
btn.Text = text
btn.Font = Enum.Font.GothamBold
btn.TextSize = touchDevice and 14 or 12
btn.TextWrapped = true
btn.BorderSizePixel = 0
btn.Parent = gui

local c = Instance.new("UICorner")
c.CornerRadius = UDim.new(0, 16)
c.Parent = btn

local stroke = Instance.new("UIStroke")
stroke.Name = "Stroke"
stroke.Color = Color3.fromRGB(35, 25, 5)
stroke.Thickness = 1.6
stroke.Transparency = 0.15
stroke.Parent = btn

local accent = Instance.new("Frame")
accent.Name = "Accent"
accent.AnchorPoint = Vector2.new(0.5, 0)
accent.Position = UDim2.new(0.5, 0, 0, 7)
accent.Size = UDim2.fromOffset(20, 2)
accent.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
accent.BackgroundTransparency = 0.45
accent.BorderSizePixel = 0
accent.Parent = btn

local accentCorner = Instance.new("UICorner")
accentCorner.CornerRadius = UDim.new(1, 0)
accentCorner.Parent = accent

local scale = Instance.new("UIScale")
scale.Scale = 1
scale.Parent = btn

local drag, dragStart, startPos, wasDragged = false, nil, nil, false
local activeInputType = nil
local dragThreshold = 8

local function setPressed(pressed)
pcall(function()
TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Scale = pressed and 0.92 or 1,
}):Play()
end)
end

btn.InputBegan:Connect(function(i)
if drag then return end
if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
drag = true
activeInputType = i.UserInputType
dragThreshold = i.UserInputType == Enum.UserInputType.Touch and 14 or 8
wasDragged = false
dragStart = i.Position
startPos = btn.Position
setPressed(true)
end
end)

btn.InputChanged:Connect(function(i)
local locked = lockFn and lockFn() or false
local isTouchDrag = activeInputType == Enum.UserInputType.Touch
local validMove = (isTouchDrag and i.UserInputType == Enum.UserInputType.Touch) or (not isTouchDrag and i.UserInputType == Enum.UserInputType.MouseMovement)
if drag and validMove then
local d = i.Position - dragStart
if math.abs(d.X) > dragThreshold or math.abs(d.Y) > dragThreshold then
wasDragged = true
setPressed(false)
end
if not locked then
local camera = workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
local left = startPos.X.Scale * viewport.X + startPos.X.Offset + d.X
local top = startPos.Y.Scale * viewport.Y + startPos.Y.Offset + d.Y
left = math.clamp(left, 4, math.max(4, viewport.X - BTN_SIZE - 4))
top = math.clamp(top, 4, math.max(4, viewport.Y - BTN_SIZE - 4))
btn.Position = UDim2.fromOffset(left, top)
end
end
end)

btn.InputEnded:Connect(function(i)
if not drag then return end
if i.UserInputType ~= activeInputType then return end
drag = false
activeInputType = nil
setPressed(false)
if wasDragged then
K.autosaveDirty = true
else
task.spawn(callback)
end
end)

K.floatReg = K.floatReg or {}
K.floatReg[text] = {gui = gui, btn = btn, home = home}
return gui, btn
end


K.makeFloatBtn = makeFloatBtn
for _, q in pairs(K.quick) do K.buildQuickGui(q) end
do
local paintAcc = 0
track(RunService.Heartbeat:Connect(function(dt)
paintAcc = paintAcc + dt
if paintAcc < 0.25 then return end
paintAcc = 0
for _, q in pairs(K.quick) do K.quickPaint(q) end
end))
end

local UserInputService = game:GetService("UserInputService")
K.carts = {}
K.keys = {}
K.featureKeys = {}
K.featCaptureKey = nil
K.captureId = nil
K.captureStamp = 0
local carts = K.carts

local function isPC()
return K.isPC == true
end


function K.refreshCarts()
for _, cart in pairs(carts) do
if cart.gui then
local shown = (cart.on and cart.btnOn and (not cart.canShow or cart.canShow())) and true or false
cart.gui.Enabled = shown
if cart.btn then
local stroke = cart.btn:FindFirstChild("Stroke")
if stroke and stroke:IsA("UIStroke") then
stroke.Color = cart.on and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(70, 50, 10)
stroke.Transparency = cart.on and 0.05 or 0.35
end
local accent = cart.btn:FindFirstChild("Accent")
if accent and accent:IsA("Frame") then
accent.BackgroundTransparency = cart.on and 0.2 or 0.6
end
end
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

-- ============================================================
-- COMBAT MODULES
-- ============================================================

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

CombatTab:Section({ Title = "Auto Charged Spear" })

K.qEl_spear = CombatTab:Toggle({
Title = "Auto Charged Spear",
Desc = "Holds a fully charged spear aimed at the best player near your crosshair in range, then releases on the full charge so the game sends the real charged spear hit. Swaps back to your previous slot after each throw. Needs a spear in the hotbar.",
Default = false,
Callback = function(val)
K.autoSpearOn = val and true or false
end,
})

CombatTab:Slider({
Title = "Charged Spear Range",
Desc = "Blocks. Max distance to a target. Spear max reach is 4.5 normally.",
Step = 0.5,
Value = {Min = 4.5, Max = 30, Default = 8},
Callback = function(val)
K.autoSpearRange = math.clamp(tonumber(val) or 8, 4.5, 30)
end,
})

K.registerQuick(CombatTab, "spear", "Auto Charged Spear", K.qEl_spear, "CHARGED SPEAR", -350, 0.3)

CombatTab:Section({ Title = "Trident Mace" })

K.qEl_trident = CombatTab:Toggle({
Title = "Trident Mace",
Desc = "Looks at the player around your crosshair, swaps to a trident, throws it at them, then swaps to your mace and slams them. Needs a trident and a mace in the hotbar.",
Default = false,
Callback = function(val)
K.tridentMaceOn = val and true or false
end,
})

CombatTab:Slider({
Title = "Trident Mace Range",
Desc = "Blocks. How far away a target can be for Trident Mace to start.",
Step = 0.5,
Value = {Min = 4, Max = 30, Default = 12},
Callback = function(val)
K.tridentMaceRange = math.clamp(tonumber(val) or 12, 4, 30)
end,
})

K.registerQuick(CombatTab, "trident", "Trident Mace", K.qEl_trident, "TRIDENT MACE", -550, 0.3)

CombatTab:Section({ Title = "Auto Attack" })

CombatTab:Toggle({
Title = "Kill Aura",
Desc = "Automatically swings your weapon at players around you. Waits for your weapon to recharge between hits so it stays close to normal combat.",
Default = false,
Callback = function(val)
K.killAuraOn = val and true or false
end,
})

CombatTab:Toggle({
Title = "Aura Auto Hit",
Desc = "Actually sends the hits while Kill Aura is on. Turn off to find targets without swinging.",
Default = true,
Callback = function(val)
K.auraAutoHit = val and true or false
end,
})

CombatTab:Slider({
Title = "Aura Range",
Desc = "Blocks. Keep it near 3.4; the server rejects attacks that are too long.",
Step = 0.1,
Value = {Min = 2.5, Max = 6, Default = 3.4},
Callback = function(val)
K.killAuraRange = val
end,
})

CombatTab:Slider({
Title = "Aura CPS",
Desc = "Maximum swings per second. Real swing rate is still limited by your weapon's cooldown.",
Step = 1,
Value = {Min = 1, Max = 20, Default = 8},
Callback = function(val)
K.killAuraCps = math.floor(val)
end,
})

CombatTab:Dropdown({
Title = "Aura Target",
Desc = "Nearest: closest player. Crosshair: closest to where you are looking. Lowest Health: weakest player nearby.",
Values = {"Nearest", "Crosshair", "Lowest Health"},
Value = "Nearest",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.killAuraMode = option end
end,
})

CombatTab:Toggle({
Title = "Aura Line of Sight",
Desc = "Skips players behind walls.",
Default = true,
Callback = function(val)
K.auraRequireLos = val and true or false
end,
})

CombatTab:Toggle({
Title = "Aura Needs Weapon",
Desc = "Only swings while you hold a sword, axe, spear or mace.",
Default = true,
Callback = function(val)
K.auraRequireWeapon = val and true or false
end,
})

CombatTab:Toggle({
Title = "Trigger Bot",
Desc = "Swings when a player is right under your crosshair after a short reaction delay.",
Default = false,
Callback = function(val)
K.triggerBotOn = val and true or false
end,
})

CombatTab:Slider({
Title = "Trigger Bot FOV",
Desc = "How close to your crosshair a player has to be, in degrees.",
Step = 1,
Value = {Min = 2, Max = 45, Default = 12},
Callback = function(val)
K.triggerBotFov = val
end,
})

CombatTab:Slider({
Title = "Trigger Bot Delay",
Desc = "Reaction time in seconds before the trigger swings.",
Step = 0.01,
Value = {Min = 0, Max = 0.5, Default = 0.12},
Callback = function(val)
K.triggerBotDelay = val
end,
})

CombatTab:Section({ Title = "Bypass & Humanizer" })

CombatTab:Toggle({
Title = "Strip Foreign-Caller Flag",
Desc = "Removes the q flag the game attaches when Net actions come from outside its own scripts. Cleans every action Cysense sends.",
Default = true,
Callback = function(val)
K.stripForeignFlag = val and true or false
end,
})

CombatTab:Toggle({
Title = "Humanizer",
Desc = "Adds small random timing and aim variation to Auto Mace, Kill Aura and Trigger Bot.",
Default = true,
Callback = function(val)
K.humanizeOn = val and true or false
end,
})

CombatTab:Slider({
Title = "Timing Jitter",
Desc = "Extra random ticks added to automated swings.",
Step = 1,
Value = {Min = 0, Max = 4, Default = 1},
Callback = function(val)
K.jitterMax = math.floor(val)
end,
})

CombatTab:Slider({
Title = "Aim Jitter",
Desc = "Small random angle offset in degrees on silent aim, hides perfectly snapped aim.",
Step = 0.05,
Value = {Min = 0, Max = 1.5, Default = 0.2},
Callback = function(val)
K.aimJitter = val
end,
})

CombatTab:Toggle({
Title = "Global Anti-Knockback",
Desc = "Ignores incoming knockback at all times. Can desync you from the server. Off by default.",
Default = false,
Callback = function(val)
Cfg.GlobalAntiKB = val and true or false
if K.akSet then K.akSet(val) end
end,
})

CombatTab:Toggle({
Title = "Block Local Kick Calls",
Desc = "Stops Lua kick calls on your own player. Server kicks still go through.",
Default = false,
Callback = function(val)
K.antiKick = val and true or false
if K.setAntiKick then K.setAntiKick(K.antiKick) end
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
K.elyRoofCheck = true
K.elyWallCheck = true
K.elyReequipOnHit = true
K.elyAutoTrigger = false
K.elyAutoNext = 0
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
Title = "Stun Slams",
Desc = "When Auto Mace, Auto Shield Break, Kill Aura or Trigger Bot targets someone actively holding up a shield, swaps to your axe, lands the shield-disabling hit (stun), then swaps to your mace and slams them. Needs an axe and a mace in the hotbar.",
Default = true,
Callback = function(val)
K.stunSlamOn = val and true or false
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

local smashDefault = 1.5
pcall(function()
local shared = ReplicatedStorage:WaitForChild("GameShared", 2)
local combat = require(shared.Systems.Combat)
smashDefault = tonumber(combat.SMASH_MIN_FALL) or smashDefault
end)

CombatTab:Dropdown({
Title = "Auto Mace Target",
Desc = "Nearest: closest player in reach. Crosshair: closest to your aim. Lowest Health: weakest player in reach.",
Values = {"Nearest", "Crosshair", "Lowest Health"},
Value = "Nearest",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.maceTargetMode = option end
end,
})

CombatTab:Slider({
Title = "Auto Mace Reach",
Desc = "Blocks. Default 4.9. Higher values may be rejected by the server.",
Step = 0.1,
Value = {Min = 2.5, Max = 6, Default = 4.9},
Callback = function(val)
K.MACE_REACH = val
end,
})

CombatTab:Slider({
Title = "Auto Mace Min Fall",
Desc = "Minimum fall distance before a smash is sent. Lower hits easier, just weaker.",
Step = 0.1,
Value = {Min = 0.5, Max = 4, Default = smashDefault},
Callback = function(val)
K.maceMinFallSetting = val
K.maceMinFall = val
end,
})

CombatTab:Slider({
Title = "Auto Mace Swing Delay",
Desc = "Base ticks between mace swings. 6 is the default. Humanizer adds a little on top.",
Step = 1,
Value = {Min = 3, Max = 12, Default = 6},
Callback = function(val)
K.maceCooldown = math.floor(val)
end,
})

K.qEl_wind = CombatTab:Toggle({
Title = "Auto Wind Charge Setup",
Desc = "While Auto Mace is on and a player is close on your level, throws a wind charge at your feet and jumps so you launch up and come down on them with the mace. Needs wind charges and a mace in the hotbar.",
Default = false,
Callback = function(val)
K.autoWindOn = val and true or false
end,
})

CombatTab:Slider({
Title = "Wind Setup Range",
Desc = "Blocks. How close a player has to be before the wind charge is thrown at your feet.",
Step = 0.5,
Value = {Min = 2, Max = 12, Default = 6},
Callback = function(val)
K.windSetupRange = math.clamp(tonumber(val) or 6, 2, 12)
end,
})

K.registerQuick(CombatTab, "wind", "Auto Wind Charge Setup", K.qEl_wind, "WIND SETUP", -750, 0.3)

CombatTab:Section({ Title = "Elytra Mace" })

buildCartControls("ely", "Auto Ely Mace", "auto ely mace", "Auto ely mace",
"Look at a player and tap the button (or press the key): you launch with the elytra, climb with a firework, dive on them and smash them with your mace. Needs a mace and fireworks in the hotbar and an elytra.",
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
if K.isMobile then
tab:Toggle({
Title = "Ely Roof Check",
Desc = "Skips players who have a roof above them and tells you \"No space\", because there is no room to dive on them. Also checks that you have room above you to launch.",
Default = true,
Callback = function(val)
K.elyRoofCheck = val and true or false
end,
})
tab:Toggle({
Title = "Ely Wall Check",
Desc = "If a wall is between you and the player while you fly at them, it flies around the wall. If it can't find a way it backs off and tries again, then stops.",
Default = true,
Callback = function(val)
K.elyWallCheck = val and true or false
end,
})
else
tab:Toggle({
Title = "Re-Equip Elytra On Hit",
Desc = "After the mace hits, puts the elytra back on, aims up and starts gliding again, even if the target died or the chain stops.",
Default = true,
Callback = function(val)
K.elyReequipOnHit = val and true or false
end,
})
tab:Toggle({
Title = "Auto Trigger Ely Mace",
Desc = "With Auto Ely Mace on, starts Elytra Mace by itself whenever a player is in front of you. Off: use the button or keybind.",
Default = false,
Callback = function(val)
K.elyAutoTrigger = val and true or false
end,
})
end
end,
})

-- ============================================================
-- 10  MOVEMENT MODULES
-- ============================================================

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

UtilitiesTab:Toggle({
Title = "Auto Potion",
Desc = "Throws a selected potion again the moment its effect runs out. The potion is thrown straight up at the sky and lands on you.",
Default = false,
Callback = function(val)
K.autoPotionOn = val and true or false
end,
})

UtilitiesTab:Toggle({
Title = "Potion Button",
Desc = "Mobile: shows a floating POTION button that throws every selected potion at once.",
Default = false,
Callback = function(val)
K.potionBtnOn = val and true or false
if K.potionGui then K.potionGui.Enabled = K.potionBtnOn end
end,
})

UtilitiesTab:Toggle({
Title = "Lock Potion Button",
Desc = "Pins the floating potion button so taps never drag it.",
Default = false,
Callback = function(val)
K.potionBtnLocked = val and true or false
end,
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

UtilitiesTab:Section({ Title = "Wind Charge" })

UtilitiesTab:Toggle({
Title = "Wind Charge At Feet",
Desc = "Every wind charge you throw goes to your feet instead of where you aim, and on the ground you jump at the same moment for a stronger launch.",
Default = false,
Callback = function(val)
K.windFeetOn = val and true or false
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

-- ============================================================
-- 11  VISUALS MODULES
-- ============================================================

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

VisualsTab:Toggle({
Title = "ESP Tracers",
Desc = "Draws a gold line from the bottom of your screen to every visible player.",
Default = false,
Callback = function(val) K.espTracers = val and true or false end,
})

VisualsTab:Section({ Title = "Environment & Overlay" })

VisualsTab:Toggle({
Title = "Fullbright",
Desc = "Lights up the whole map so nothing hides in the dark.",
Default = false,
Callback = function(val)
if K.setFullbright then K.setFullbright(val) end
end,
})

VisualsTab:Toggle({
Title = "Show HUD",
Desc = "Small overlay with your FPS, ping, player count and network meter (outgoing and incoming actions per second).",
Default = false,
Callback = function(val)
if K.setHud then K.setHud(val) end
end,
})

VisualsTab:Toggle({
Title = "Show Target HUD",
Desc = "Panel under the HUD for the player closest to your crosshair: name, health, distance, what they hold and what they are using.",
Default = false,
Callback = function(val)
K.targetHudOn = val and true or false
if K.setTargetHud then K.setTargetHud(val) end
end,
})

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
for otherId, otherCart in pairs(carts) do
if otherId ~= id and K.keys[otherId] == code then
notify(cart.name, "That key is already used for " .. otherCart.lower .. "! Press another key.")
return
end
end
for featKey, featCode in pairs(K.featureKeys or {}) do
if featCode == code then
local featTitle = tostring(featKey):match("/([^/]+)$") or featKey
notify(cart.name, "That key is already used for " .. featTitle .. "! Press another key.")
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
if K.featCaptureKey then return end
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


-- ============================================================
-- SETTINGS & TESTING MODULES
-- ============================================================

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
Desc = "Ticks between the pearl and the wind charge. The vertical catch lands you about 19 blocks up at 3, 25 at 7, 28 at 10.",
Step = 1,
Value = {Min = 3, Max = 20, Default = 7},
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

SettingsTab:Section({ Title = "Interface" })

SettingsTab:Dropdown({
Title = "Theme Accent",
Desc = "Color palette for the whole Cysense window.",
Values = THEME_ORDER,
Value = "Cysense Gold",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then
pcall(function() WindUI:SetTheme(option) end)
end
end,
})

SettingsTab:Button({
Title = "Reset Floating Buttons",
Desc = "Puts every mobile button back where it started.",
Icon = "refresh-cw",
Callback = function()
for _, reg in pairs(K.floatReg or {}) do
if reg.btn and reg.home then pcall(function() reg.btn.Position = reg.home end) end
end
K.autosaveDirty = true
notify("Cysense", "Floating buttons reset")
end,
})


SettingsTab:Section({ Title = "Client" })

SettingsTab:Button({
Title = "Unload Cysense Client",
Desc = "Removes the window, floating buttons and all hooks.",
Icon = "power",
Callback = function()
if unloadCysense then unloadCysense() end
end,
})

TestingTab:Section({ Title = "Diagnostics" })

TestingTab:Button({
Title = "Copy Diagnostics",
Desc = "Copies executor, game, module resolution, character, state and queue info.",
Icon = "copy",
Callback = function()
if K.testDiagnostics then K.testDiagnostics() end
end,
})

TestingTab:Button({
Title = "Copy Player List",
Desc = "Copies every player with distance, health and game attributes.",
Icon = "copy",
Callback = function()
if K.testPlayerList then K.testPlayerList() end
end,
})

TestingTab:Button({
Title = "Copy State & Queue",
Desc = "Copies the controller state and input queue values.",
Icon = "copy",
Callback = function()
if K.testStateQueue then K.testStateQueue() end
end,
})

TestingTab:Button({
Title = "Dump World Targets",
Desc = "Copies the World.targets list to your clipboard.",
Icon = "scroll-text",
Callback = function()
if K.testDumpTargets then K.testDumpTargets() end
end,
})

TestingTab:Button({
Title = "Copy Remote List",
Desc = "Lists every remote under GameShared.Remotes.",
Icon = "copy",
Callback = function()
if K.testRemotes then K.testRemotes() end
end,
})

TestingTab:Button({
Title = "Copy Local Attributes",
Desc = "Copies attributes on your player, character and workspace.",
Icon = "copy",
Callback = function()
if K.testAttributes then K.testAttributes() end
end,
})

TestingTab:Button({
Title = "Benchmark FPS (2s)",
Desc = "Measures average, low and high FPS for two seconds.",
Icon = "refresh-cw",
Callback = function()
if K.testBenchmark then K.testBenchmark() end
end,
})

TestingTab:Section({ Title = "Packet Sniffer" })

TestingTab:Toggle({
Title = "Log Outgoing Actions",
Desc = "Logs Action, State and Request packets sent to the server. Rate limited.",
Default = false,
Callback = function(val)
K.sniffOut = val and true or false
end,
})

TestingTab:Toggle({
Title = "Log Incoming Events",
Desc = "Logs events coming from the server through Remotes.Event.",
Default = false,
Callback = function(val)
K.sniffIn = val and true or false
end,
})

TestingTab:Slider({
Title = "Sniffer Lines Per Second",
Desc = "Cap on how many sniffed packets are written to the log each second.",
Step = 1,
Value = {Min = 1, Max = 30, Default = 8},
Callback = function(val)
K.sniffRate = math.floor(val)
end,
})

TestingTab:Section({ Title = "Custom Snippet" })

local testSnippet = ""

TestingTab:Input({
Title = "Luau Snippet",
Desc = "Any Luau you want to run inside this executor.",
Placeholder = "print(game.PlaceId)",
Value = "",
Callback = function(val)
testSnippet = val or ""
end,
})

TestingTab:Button({
Title = "Run Snippet",
Desc = "Runs the code in the snippet box and reports the result in the log.",
Icon = "zap",
Callback = function()
local code = tostring(testSnippet or "")
if code:match("^%s*$") then
notify("Testing", "Type some code in the Luau Snippet box first")
return
end
local loader = loadstring or (type(load) == "function" and load)
if not loader then
notify("Testing", "loadstring is not available in this executor")
return
end
local fn, err = loader(code, "=CysenseSnippet")
if not fn then
Log("ERROR", "snippet compile: " .. tostring(err))
notify("Testing", "Compile error: " .. tostring(err))
return
end
local ok, res = pcall(fn)
if ok then
Log("INFO", "snippet result: " .. tostring(res))
notify("Testing", "Ran: " .. tostring(res))
else
Log("ERROR", "snippet error: " .. tostring(res))
notify("Testing", "Error: " .. tostring(res))
end
end,
})

TestingTab:Section({ Title = "Safety" })

TestingTab:Button({
Title = "Panic: Stop Automations",
Desc = "Turns off combat and movement automations, stops running jobs and restores hitbox/reach.",
Icon = "zap",
Callback = function()
if K.panicStop then K.panicStop() end
end,
})

TestingTab:Button({
Title = "Test Notification",
Desc = "Fires a WindUI notification to check the theme.",
Icon = "info",
Callback = function()
notify("Cysense Testing", "Notification test works")
end,
})

local HS = game:GetService("HttpService")
K.FOLDER = ROOT_FOLDER
pcall(function() makefolder(K.FOLDER) end)

local function saveToFile(name, data)
pcall(function() writefile(K.FOLDER .. "/" .. name .. ".json", HS:JSONEncode(data)) end)
end

local function loadFromFile(name)
local function read(folder)
local ok, result = pcall(function()
return HS:JSONDecode(readfile(folder .. "/" .. name .. ".json"))
end)
return ok and type(result) == "table" and result or nil
end
return read(K.FOLDER)
end

K.XBOW_REACH = 4.5
K.XBOW_STEP_TICKS = 1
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
for _, axis in ipairs({"X", "Y", "Z"}) do
local o, d = origin[axis], dir[axis]
local lo, hi = center[axis] - half, center[axis] + half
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

function K.cartAimPoint(eye, center)
local cells = {}
local fire = World.folder and World.folder:FindFirstChild("Fire")
if fire and BLOCK then
for _, part in ipairs(fire:GetChildren()) do
if part:IsA("BasePart") then table.insert(cells, part.Position / BLOCK) end
end
end
local candidates = {center}
for _, off in ipairs({
{0, 0.3, 0}, {0.3, 0, 0}, {-0.3, 0, 0}, {0, 0, 0.3}, {0, 0, -0.3},
{0.3, 0.3, 0}, {-0.3, 0.3, 0}, {0, 0.3, 0.3}, {0, 0.3, -0.3},
{0.4, 0.2, 0.4}, {-0.4, 0.2, 0.4}, {0.4, 0.2, -0.4}, {-0.4, 0.2, -0.4},
{0, -0.25, 0}, {0.4, 0, 0}, {-0.4, 0, 0}, {0, 0, 0.4}, {0, 0, -0.4},
}) do
table.insert(candidates, center + Vector3.new(off[1], off[2], off[3]))
end
for _, point in ipairs(candidates) do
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
if eye then
if job.holdAim and tick <= job.holdAim.untilTick then
aimAt(job.holdAim.point)
elseif step and step.kind == "use" then
if step.rail then
aimAt(xbowAimPoint(job.floor, eye, {"Solid"}))
elseif step.fire then
aimAt(xbowAimPoint(job.fireFloor, eye, {"Solid"}))
elseif step.cart then
aimAt(xbowAimPoint(job.floor, eye, {"Solid", "Rails"}))
else
local cart = K.findCart(job.floor, 2.5)
aimAt(cart and K.cartAimPoint(eye, cart) or (job.floor + Vector3.new(0, 0.35, 0)))
end
end
end
if tick < job.nextTick then return end
if not step then
finishXbow(job)
return
end
if step.kind == "use" and step.cart then
local ready = false
if eye then
local delta = job.floor - eye
if delta.Magnitude > 1e-4 then
local rh = World.blockRay(eye, delta.Unit, 8, {"Solid", "Rails"})
ready = rh ~= nil and rh.part ~= nil and rh.part:GetAttribute("Block") == "Rail"
end
end
if not ready then
job.waited = (job.waited or 0) + 1
if job.waited > 30 then
notify("Xbow Cart", "The rail did not place")
finishXbow(job)
end
return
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
job.nextTick = tick + K.XBOW_STEP_TICKS
elseif not job.charging then
if Hands.using then pcall(Hands.stopUsing, false) end
if Hands.inv.selected ~= step.slot then u116_queue.select = step.slot end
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
return Cfg.GlobalAntiKB == true or (Cfg.XbowAntiKB == true and xbowJob ~= nil)
end


function K.akSet(enabled)
local want = Cfg.GlobalAntiKB == true or Cfg.XbowAntiKB == true
if want and not K.akRestore then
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
elseif not want and K.akRestore then
pcall(K.akRestore)
end
end

local function startXbowCart()
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or (K.extraBusy and K.extraBusy()) or not isAlive() then return end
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
table.insert(steps, {kind = "use", slot = cartSlot, cart = true})
table.insert(steps, {kind = "use", slot = fireSlot, fire = true})
table.insert(steps, {kind = "use", slot = bowSlot})
local toPlayer = Vector3.new(state.pos.X - (hit.cell.X + 0.5), 0, state.pos.Z - (hit.cell.Z + 0.5))
local side
if math.abs(toPlayer.X) >= math.abs(toPlayer.Z) then
side = Vector3.new(toPlayer.X >= 0 and 1 or -1, 0, 0)
else
side = Vector3.new(0, 0, toPlayer.Z >= 0 and 1 or -1)
end
xbowJob = {
steps = steps,
idx = 1,
nextTick = Controller.tickCount,
prevSlot = Hands.inv.selected,
floor = hit.pos,
fireFloor = hit.cell + side + Vector3.new(0.5, 1, 0.5),
}
end

local function startInstaCart()
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or (K.extraBusy and K.extraBusy()) or not isAlive() then return end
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
if char and not (tried and os.clock() - tried < 0.25) then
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
K.shieldCooldownUntil = os.clock() + 0.1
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
if job.phase == "mace" then
if tick < job.maceAt then
shieldLook(eye, pos)
return
end
local attacks = rawget(u116_queue, "attacks")
if type(attacks) ~= "number" or (pos - eye).Magnitude > K.SHIELD_REACH + 0.8 then
finishShield(job)
return
end
shieldLook(eye, pos)
u116_queue.attacks = attacks + 1
job.phase = "restore"
job.doneAt = tick + 2
return
end
if job.phase == "maceSelect" then
shieldLook(eye, pos)
if tick < job.maceAt then return end
if u116_queue.select then return end
if Hands.inv.selected ~= job.maceSlot then
u116_queue.select = job.maceSlot
job.maceAt = tick + 1
return
end
local attacks = rawget(u116_queue, "attacks")
if type(attacks) ~= "number" or (pos - eye).Magnitude > K.SHIELD_REACH + 0.8 then
finishShield(job)
return
end
shieldLook(eye, pos)
u116_queue.attacks = attacks + 1
job.phase = "restore"
job.doneAt = tick + 2
return
end
if job.phase == "restore" then
if tick >= job.doneAt then finishShield(job) end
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
job.doneAt = tick + 2
return
end
shieldLook(eye, pos)
if tick >= job.doneAt then
local maceSlot = nil
if K.stunSlamOn and job.target and job.target.Character then
local tchar = job.target.Character
local tmode = tchar:GetAttribute("Gamemode")
local hum = tchar:FindFirstChildOfClass("Humanoid")
local alive = tchar:GetAttribute("Alive") ~= false and tmode ~= "spectator" and (not hum or hum.Health > 0)
if alive then
if K.maceSwitch and K.getBestMaceSlot then maceSlot = K.getBestMaceSlot(tonumber(state.fallDistance) or 0) end
if not maceSlot then
for i = 1, 9 do
local it = hotbarAt(i)
if type(it) == "table" and it.id == "mace" then maceSlot = i break end
end
end
end
end
if maceSlot then
job.phase = "mace"
job.maceSlot = maceSlot
if Hands.inv.selected ~= maceSlot then
u116_queue.select = maceSlot
job.phase = "maceSelect"
job.maceAt = tick + 1
else
job.maceAt = tick
end
return
end
finishShield(job)
end
return
end

if not K.shieldOn or not state or not isAlive() or not u116_queue then return end
if xbowJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() then return end
if K.extraBusy and K.extraBusy() then return end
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
local newJob = {target = target, prevSlot = Hands.inv.selected, attacked = false, attackAt = tick, phase = "axe"}
shieldJob = newJob
if Hands.inv.selected ~= axeSlot then
u116_queue.select = axeSlot
newJob.attackAt = tick + 1
return
end
local pos = charPos(target.Character)
if pos then shieldLook(eye, pos) end
u116_queue.attacks = attacks + 1
newJob.attacked = true
newJob.doneAt = tick + 2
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
if not K.gapOn or gapJob or xbowJob or shieldJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or (K.extraBusy and K.extraBusy()) or not isAlive() then return end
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
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or (K.extraBusy and K.extraBusy()) or not isAlive() then return end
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
K.maceMinFall = K.maceMinFallSetting or ((Combat and tonumber(Combat.SMASH_MIN_FALL)) or 1.5)


local u224_targets = nil
local lastTargetBind = -100

local function looksLikeTargetQueue(t)
return type(t) == "table" and rawget(t, "inv") == nil
and rawget(t, "attacks") == nil and rawget(t, "select") == nil
end

local function bindTargetQueue()
lastTargetBind = os.clock()
for _, btFn in ipairs(Controller.beforeTick) do
if type(btFn) == "function" and isQueue(upv(btFn, 1)) then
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
if not K.maceSwitch and not K.elyTarget then
local held = hotbarAt(Hands.inv.selected)
if type(held) == "table" and held.id == "mace" then return Hands.inv.selected end
return nil
end
local densitySlot, densityLevel, breachSlot, breachLevel, anySlot = nil, 0, nil, 0, nil
for i = 1, 9 do
local item = hotbarAt(i)
if type(item) == "table" and item.id == "mace" then
anySlot = anySlot or i
local density = maceEnch(item, "density")
local breach = maceEnch(item, "breach")
if density > 0 or maceEnch(item, "wind_burst") > 0 then
if not densitySlot or density > densityLevel then
densitySlot, densityLevel = i, density
end
end
if breach > 0 and (not breachSlot or breach > breachLevel) then
breachSlot, breachLevel = i, breach
end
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
local slot, _, where = findAnySlot(function(it)
local def = defOf(it)
if wantElytra == true then return it.id == "elytra" end
if wantElytra == false then return def and def.kind == "armor" and def.slot == "chest" end
return it.id == "elytra" or (def and def.kind == "armor" and def.slot == "chest")
end)
if not slot then return false end
if hotbarOnly and where ~= "hotbar" then return false end
K.lastArmorSwapTick = Controller.tickCount
if where == "hotbar" then
local previous = Hands.inv.selected
if K.isMobile then
local canSelect = previous == slot or type(Hands.select) == "function"
if canSelect then
if previous ~= slot then
pcall(Hands.select, slot)
K.pendingRestore = {slot = previous, tick = Controller.tickCount + 1}
end
if virtualTap("use") then return true end
end
end
if u116_queue then
if previous ~= slot then
u116_queue.select = slot
K.pendingRestore = {slot = previous, tick = Controller.tickCount + 1}
end
u116_queue.uses = (u116_queue.uses or 0) + 1
return true
end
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

local function pickMaceTarget(maxReach)
local eye = Controller.eye()
if not eye then return nil end
local look = Controller.look()
local mode = K.maceTargetMode or "Nearest"
local best, bestScore = nil, math.huge
for _, t in ipairs(World.targets()) do
local allowed = t.model ~= nil and t.feet ~= nil and not K.isOwnerModel(t.model)
if allowed then
local alive = t.model:GetAttribute("Alive")
local hp = t.model:GetAttribute("Health")
if alive == false or (type(hp) == "number" and hp <= 0) then
allowed = false
elseif type(hp) ~= "number" then
local hum = t.model:FindFirstChildOfClass("Humanoid")
if hum and hum.Health <= 0 then allowed = false end
end
end
if allowed then
local aimDir = getBestAimPointAndAngles(eye, t)
local hitDist = World.rayBox(eye, aimDir, t.feet, t.height, 0, t.width)
if hitDist and hitDist <= maxReach then
local wall = World.blockRay(eye, aimDir, hitDist, {"Solid"})
if not wall or wall.dist >= hitDist then
local score
if mode == "Crosshair" then
score = math.acos(math.clamp(look:Dot(aimDir), -1, 1))
elseif mode == "Lowest Health" then
local hp = tonumber(t.model:GetAttribute("Health"))
if not hp then
local hum = t.model:FindFirstChildOfClass("Humanoid")
hp = hum and hum.Health or 20
end
score = hp + hitDist * 0.05
else
score = hitDist
end
if type(score) == "number" and score < bestScore then
best, bestScore = t, score
end
end
end
end
end
return best
end

K.forceTarget = forceTarget
K.getTargetAim = getBestAimPointAndAngles
K.getClosestAimTarget = getClosestTarget
K.pickMaceTarget = pickMaceTarget
K.getShieldBreakSlot = getShieldBreakSlot
K.getBestMaceSlot = getBestMaceSlot

function K.finishMace(job)
maceJob = nil
local restore = K.pendingRestore
if restore then
if K.isMobile then
if Hands.inv.selected ~= restore.slot and type(Hands.select) == "function" then pcall(Hands.select, restore.slot) end
K.pendingRestore = nil
elseif u116_queue then
if Hands.inv.selected ~= restore.slot then u116_queue.select = restore.slot end
K.pendingRestore = nil
end
end
end


local function stunSlamStart(target)
if K.stunSlamOn ~= true then return false end
if not K.maceSwitch or not target or not target.model or (not u116_queue and not K.isMobile) then return false end
if not K.isShielding(target.model) then return false end
if (K.stunLock[target.id] or 0) > Controller.tickCount then return false end
local axeSlot = getShieldBreakSlot()
local eye = Controller.eye()
if not axeSlot or not eye then return false end
local _, aimYaw, aimPitch = getBestAimPointAndAngles(eye, target)
aimYaw, aimPitch = K.aimJitterAngles(aimYaw, aimPitch)
K.slamPrev = Hands.inv.selected
if K.isMobile then
if Hands.inv.selected ~= axeSlot and type(Hands.select) == "function" then pcall(Hands.select, axeSlot) end
silentLook(aimYaw, aimPitch)
virtualTap("attack")
else
if Hands.inv.selected ~= axeSlot then u116_queue.select = axeSlot end
silentLook(aimYaw, aimPitch)
u116_queue.attacks = 1
forceTarget(target)
end
K.stunLock[target.id] = Controller.tickCount + 40
K.slam = {at = os.clock() + 0.1, started = os.clock()}
maceJob = {untilTick = Controller.tickCount + 4}
return true
end

local function queueMaceSmash(target)
local state = Controller.state
local eye = Controller.eye()
if not state or not eye or not target or (not u116_queue and not K.isMobile) then return false end
if Controller.tickCount - K.lastSmashTick < math.max(2, K.jitterTicks(tonumber(K.maceCooldown) or 6)) then return false end
local aimYaw, aimPitch
if K.maceSilent or K.isMobile then
local _
_, aimYaw, aimPitch = getBestAimPointAndAngles(eye, target)
aimYaw, aimPitch = K.aimJitterAngles(aimYaw, aimPitch)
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
if K.isMobile then
if maceSlot ~= origSlot then
if type(Hands.select) == "function" then pcall(Hands.select, maceSlot) end
if returnSlot and returnSlot ~= maceSlot then
K.pendingRestore = {slot = returnSlot, tick = Controller.tickCount + 1}
end
end
K.slamPrev = nil
if aimYaw then silentLook(aimYaw, aimPitch) end
if not virtualTap("attack") then return false end
K.lastSmashTick = Controller.tickCount
maceJob = {untilTick = Controller.tickCount + 3}
return true
end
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

local lastMaceScan = 0

local function onMaceTick(state)
local restore = K.pendingRestore
if restore and Controller.tickCount >= restore.tick then
if K.isMobile then
if Hands.inv.selected ~= restore.slot and type(Hands.select) == "function" then pcall(Hands.select, restore.slot) end
K.pendingRestore = nil
elseif u116_queue then
if not u116_queue.select and Hands.inv.selected ~= restore.slot then u116_queue.select = restore.slot end
K.pendingRestore = nil
end
end
if maceJob and Controller.tickCount > maceJob.untilTick then maceJob = nil end
if K.slam and os.clock() - K.slam.started > 2 then
K.slam = nil
K.slamPrev = nil
end

local chainOn = K.elyTarget ~= nil
if not (K.maceOn or chainOn) or not state or not isAlive() or (not u116_queue and not K.isMobile) then return end

if Hands.using then return end
if xbowJob or shieldJob or gapJob or clutchJob or webJob or pearlJob or K.sideJob() or (K.extraBusy and K.extraBusy()) then return end

local fall = tonumber(state.fallDistance) or 0
if getBestMaceSlot(fall) == nil then return end

local scanNow = os.clock()
if K.maceElytraDive and (K.isMobile or not K.elyTarget) and state.gliding and fall > 2.0 then
if scanNow - lastMaceScan >= 0.1 then
lastMaceScan = scanNow
if getClosestTarget(K.MACE_REACH + 2.5, 360) and swapChestArmor(false, true) then return end
end
end

if fall > K.maceMinFall and not state.gliding then
if scanNow - lastMaceScan >= 0.05 then
lastMaceScan = scanNow
local target = K.pickMaceTarget(K.MACE_REACH)
if target and queueMaceSmash(target) and K.elyTarget then
K.elyPendingHit = K.lastSmashTick
end
end
end
end

table.insert(Controller.beforeTick, 1, K.guard("Auto Mace", onMaceTick))
Log("INFO", "feature registered: Auto Mace")




local EL
if K.isMobile then
-- Elytra Mace (mobile): launch chain with roof and wall checks
EL = {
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
roofRange = 24,
selfRoofRange = 10,
roofEvery = 10,
roofTick = 0,
detourRadius = 6,
detourMax = 160,
detourNext = 0,
detourTicks = 0,
detour = nil,
wallSince = nil,
wallGrace = 4,
retreatUntil = 0,
retreatTicks = 30,
retreats = 0,
maxRetreats = 3,
detourRockets = 2,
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
EL.detour = nil
EL.detourTicks = 0
EL.wallSince = nil
EL.retreatUntil = 0
end

local function rayBlocked(from, to, slack)
local delta = to - from
local dist = delta.Magnitude
if dist < 1e-3 then return false end
local hit = World.blockRay(from, delta.Unit, dist, {"Solid"})
return hit ~= nil and type(hit.dist) == "number" and hit.dist < dist - (slack or 0.3)
end

local function solidAbove(origin, range)
local hit = World.blockRay(origin, Vector3.new(0, 1, 0), range, {"Solid"})
if hit and type(hit.dist) == "number" and hit.dist <= range then return hit.dist end
return nil
end

local function roofAbove(feet, width, height, range)
local w = (width or Config.WIDTH or 0.6) * 0.5
local top = Vector3.new(feet.X, feet.Y + (height or Config.HEIGHT or 1.8) + 0.05, feet.Z)
if solidAbove(top, range) then return true end
local corners = 0
for _, off in ipairs({Vector3.new(w, 0, w), Vector3.new(-w, 0, w), Vector3.new(w, 0, -w), Vector3.new(-w, 0, -w)}) do
if solidAbove(top + off, range) then corners = corners + 1 end
end
return corners >= 2
end

local function wallBetween(eye, feet, target)
local h = target.height or Config.HEIGHT or 1.8
local chest = feet + Vector3.new(0, h * 0.5, 0)
local head = feet + Vector3.new(0, h * 0.9, 0)
return rayBlocked(eye, chest, 0.5) and rayBlocked(eye, head, 0.5)
end

local function pickDetour(eye, feet, target)
local h = math.max(EL.height + 3, 12)
local aimPoint = feet + Vector3.new(0, (target.height or Config.HEIGHT or 1.8) * 0.6, 0)
local cands = {feet + Vector3.new(0, h, 0), feet + Vector3.new(0, h + 8, 0)}
for i = 0, 7 do
local a = i * math.pi / 4
local dir = Vector3.new(math.cos(a), 0, math.sin(a))
table.insert(cands, feet + dir * EL.detourRadius + Vector3.new(0, h, 0))
table.insert(cands, feet + dir * EL.detourRadius * 1.8 + Vector3.new(0, h + 4, 0))
end
local best, bestScore = nil, math.huge
for _, c in ipairs(cands) do
if not rayBlocked(eye, c, 0.4) and not rayBlocked(c, aimPoint, 0.6) then
local score = (c - eye).Magnitude + (c - aimPoint).Magnitude * 0.5
if score < bestScore then best, bestScore = c, score end
end
end
return best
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
EL.retreats = 0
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
if K.elyRoofCheck ~= false and tick - EL.roofTick >= EL.roofEvery then
EL.roofTick = tick
if roofAbove(target.feet, target.width, target.height, EL.roofRange) then
K.elyStop()
notify("Elytra Mace", "No space")
return
end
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

if EL.phase == "launch" then
if not wearingElytra then
if not state.gliding then swapChestArmor(true, false) end
return
end
chainLook(headYaw, math.rad(70))
if state.gliding then
EL.phase = "climb"
return
end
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
chainLook(headYaw, EL.climbPitch)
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

if EL.phase == "aim" then
if not wearingElytra then
chainLook(aimYaw, aimPitch)
swapChestArmor(true, false)
return
end
if not state.gliding then
chainLook(aimYaw, aimPitch)
if tick - EL.lastJump >= 4 then
pulseJump()
EL.lastJump = tick
end
return
end
local steerYaw, steerPitch = aimYaw, aimPitch
local walled = false
if K.elyWallCheck ~= false and eye then
if EL.retreatUntil > tick then
walled = true
steerYaw, steerPitch = headYaw + math.pi, math.rad(35)
elseif wallBetween(eye, predicted, target) then
EL.wallSince = EL.wallSince or tick
if tick - EL.wallSince >= EL.wallGrace then
walled = true
EL.detourTicks = EL.detourTicks + 1
if tick >= EL.detourNext then
EL.detour = pickDetour(eye, predicted, target)
EL.detourNext = tick + 10
end
if EL.detour and EL.detourTicks <= EL.detourMax then
local dv = EL.detour - eye
if dv.Magnitude > 1e-3 then
local u = dv.Unit
steerYaw, steerPitch = math.atan2(-u.X, -u.Z), math.asin(math.clamp(u.Y, -0.999, 0.999))
end
else
EL.retreats = EL.retreats + 1
EL.detour = nil
EL.detourTicks = 0
EL.wallSince = nil
if EL.retreats > EL.maxRetreats then
K.elyStop()
notify("Elytra Mace", "Stopped: wall in the way")
return
end
EL.retreatUntil = tick + EL.retreatTicks
steerYaw, steerPitch = headYaw + math.pi, math.rad(35)
notify("Elytra Mace", "Wall in the way, backing off")
end
end
else
EL.wallSince = nil
EL.detour = nil
EL.detourTicks = 0
end
end
chainLook(steerYaw, steerPitch)
local rocketCap = EL.aimRocketsMax + (walled and EL.detourRockets or 0)
if not rocketActive and EL.aimRockets < rocketCap and tick - EL.lastFirework >= 8 then
if chainFire(tick) then EL.aimRockets = EL.aimRockets + 1 end
end
if not walled and dist3 <= EL.swapRange then EL.phase = "strike" end
return
end

chainLook(aimYaw, aimPitch)
if dist3 > EL.swapRange + 12 then
EL.phase = "aim"
return
end
if K.elyWallCheck ~= false and wearingElytra and eye and wallBetween(eye, predicted, target) then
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
if not getFireworkSlot() then table.insert(missing, "fireworks (hotbar)") end
local worn = Hands.inv.armor and Hands.inv.armor.chest
if not (worn and worn.id == "elytra") and not findAnySlot(function(it) return it.id == "elytra" end) then
table.insert(missing, "elytra")
end
if #missing > 0 then
notify("Elytra Mace", "Missing: " .. table.concat(missing, ", "))
return
end
if K.elyRoofCheck ~= false then
if roofAbove(target.feet, target.width, target.height, EL.roofRange) then
notify("Elytra Mace", "No space")
return
end
local selfEye = Controller.eye()
if selfEye and solidAbove(selfEye, EL.selfRoofRange) then
notify("Elytra Mace", "No space above you")
return
end
end
K.elyStop()
K.elyTarget = target.id
EL.retreats = 0
EL.roofTick = Controller.tickCount
EL.detourNext = 0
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
else
-- Elytra Mace (PC)
EL = {
height = 9,
maxRockets = 1,
swapRange = 16,
climbPitch = math.rad(70),
launchPitch = math.rad(82),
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
jumpHeld = false,
jumpStartTick = 0,
jumpNext = 0,
recoverUntil = 0,
onceAfterHit = false,
}
K.elyTarget = nil

local function findTargetById(id)
for _, t in ipairs(World.targets()) do
if t.id == id then return t end
end
return nil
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

local function setElyJump(hold)
if EL.jumpHeld == hold then return end
EL.jumpHeld = hold
if hold then
K.jumpOwner = "ely"
virtualSet("jump", true)
elseif K.jumpOwner == "ely" then
virtualSet("jump", false)
K.jumpOwner = nil
end
end

local function releaseElyJump()
if EL.jumpHeld then setElyJump(false) end
EL.jumpStartTick = 0
EL.jumpNext = 0
end

function EL.jumpCycle(tick)
if EL.jumpHeld then
if tick - EL.jumpStartTick >= 2 then
setElyJump(false)
EL.jumpNext = tick + 2
end
elseif tick >= EL.jumpNext then
setElyJump(true)
EL.jumpStartTick = tick
end
end

function EL.equipElytra()
local chest = Hands.inv.armor and Hands.inv.armor.chest
if chest ~= nil and chest.id == "elytra" then return false end
if Controller.tickCount - K.lastArmorSwapTick < 2 then return false end
K.lastArmorSwapTick = -100
K.pendingRestore = nil
return swapChestArmor(true, false)
end

local function chainFire(tick)
local fireworkSlot = getFireworkSlot()
if not fireworkSlot then return false end
local previous = Hands.inv.selected
if K.isMobile then
local canSelect = previous == fireworkSlot or type(Hands.select) == "function"
if canSelect then
if previous ~= fireworkSlot then
pcall(Hands.select, fireworkSlot)
K.pendingRestore = {slot = previous, tick = tick + 1}
end
if virtualTap("use") then
EL.lastFirework = tick
return true
end
end
end
if u116_queue then
if previous ~= fireworkSlot then
u116_queue.select = fireworkSlot
K.pendingRestore = {slot = previous, tick = tick + 1}
end
u116_queue.uses = (u116_queue.uses or 0) + 1
EL.lastFirework = tick
return true
end
return false
end

local function resetChainCycle()
EL.rockets = 0
EL.aimRockets = 0
EL.phase = "launch"
EL.flipTick = nil
EL.swapTick = nil
EL.onceAfterHit = false
end

local carts_ely = carts.ely

function K.elyStop()
K.elyTarget = nil
releaseElyJump()
resetChainCycle()
EL.feet = nil
EL.trackTick = nil
EL.vel = Vector3.new(0, 0, 0)
EL.lastPhase = nil
EL.onceAfterHit = false
if carts_ely and carts_ely.btn then carts_ely.btn.Text = "ELY MACE" end
end

local function onElytraChainTick(state)
local tick = Controller.tickCount
if K.elyPendingHit and K.elyPendingHit ~= EL.mark then
EL.mark = K.elyPendingHit
EL.hitTick = tick
EL.stuck = 0
if K.elyReequipOnHit ~= false then
EL.recoverUntil = tick + 180
EL.recoverStartTick = tick + 1
EL.recoverYaw = Controller.yaw
end
releaseElyJump()
if K.elyTarget then
resetChainCycle()
EL.onceAfterHit = K.elyType == "Once"
EL.lastPhase = nil
Log("INFO", "elytra mace: hit landed, re-equipping elytra and aiming up")
return
end
Log("INFO", "elytra mace: hit landed, chain ended, recovering elytra")
end
if not K.elyTarget then
if state and isAlive() and (u116_queue or K.isMobile) and K.elyReequipOnHit ~= false and EL.recoverUntil > tick and tick >= (EL.recoverStartTick or 0) then
local chest = Hands.inv.armor and Hands.inv.armor.chest
local worn = chest ~= nil and chest.id == "elytra"
chainLook(EL.recoverYaw or Controller.yaw, EL.launchPitch)
if not worn then
releaseElyJump()
EL.equipElytra()
elseif state.gliding then
releaseElyJump()
EL.recoverUntil = 0
else
EL.jumpCycle(tick)
end
return
end
if K.elyAutoTrigger and carts_ely and carts_ely.on and state and isAlive() and tick >= (K.elyAutoNext or 0) then
local autoTarget = getClosestTarget(EL.pickRange, EL.pickCone, true)
if autoTarget and autoTarget.model then
K.elyAutoNext = tick + 40
K.elyStart()
end
end
releaseElyJump()
return
end
if not state or not isAlive() or (not u116_queue and not K.isMobile) then
if not isAlive() then K.elyStop() end
return
end
local target = findTargetById(K.elyTarget)
if not target then
K.elyStop()
return
end
if EL.feet and EL.trackTick and tick > EL.trackTick then
EL.vel = EL.vel:Lerp((target.feet - EL.feet) / (tick - EL.trackTick), 0.5)
end
EL.feet, EL.trackTick = target.feet, tick
if Hands.using then
releaseElyJump()
return
end
if getBestMaceSlot(tonumber(state.fallDistance) or 0) == nil then
releaseElyJump()
return
end
if state.onGround and EL.phase ~= "launch" then resetChainCycle() end
if EL.phase ~= "launch" and tick - K.lastSmashTick < 4 then return end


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

if EL.phase ~= "launch" then releaseElyJump() end

if EL.phase == "launch" then
chainLook(headYaw, EL.launchPitch)
if EL.onceAfterHit and K.elyReequipOnHit == false then
EL.onceAfterHit = false
K.elyStop()
return
end
if not wearingElytra then
releaseElyJump()
EL.equipElytra()
return
end
if EL.onceAfterHit then
EL.onceAfterHit = false
K.elyStop()
return
end
if state.gliding then
releaseElyJump()
EL.recoverUntil = 0
EL.phase = "climb"
return
end
EL.jumpCycle(tick)
return
end

if EL.phase == "climb" then
if not state.gliding then
EL.phase = "launch"
return
end
chainLook(headYaw, EL.climbPitch)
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

if EL.phase == "aim" then
chainLook(aimYaw, aimPitch)
if not wearingElytra then
EL.equipElytra()
return
end
if not state.gliding then
EL.jumpCycle(tick)
return
end
if not rocketActive and EL.aimRockets < EL.aimRocketsMax and tick - EL.lastFirework >= 8 then
if chainFire(tick) then EL.aimRockets = EL.aimRockets + 1 end
end
if dist3 <= EL.swapRange then EL.phase = "strike" end
return
end

chainLook(aimYaw, aimPitch)
if dist3 > EL.swapRange + 12 then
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
if not getFireworkSlot() then table.insert(missing, "fireworks (hotbar)") end
local worn = Hands.inv.armor and Hands.inv.armor.chest
if not (worn and worn.id == "elytra") and not findAnySlot(function(it) return it.id == "elytra" end) then
table.insert(missing, "elytra")
end
if #missing > 0 then
notify("Elytra Mace", "Missing: " .. table.concat(missing, ", "))
return
end
K.elyStop()
K.elyTarget = target.id
K.elyPendingHit = K.lastSmashTick
EL.mark = K.lastSmashTick
EL.recoverUntil = 0
EL.startTick = Controller.tickCount
EL.lastPhase = nil
EL.stuck = 0
resetChainCycle()
if K.jumpOwner == "glide" then
K.jumpOwner = nil
K.glideJumpReleaseAt = nil
virtualSet("jump", false)
end
if carts_ely and carts_ely.btn then carts_ely.btn.Text = "ELY: ON" end
end

function K.elyToggle()
if K.elyTarget then
EL.recoverUntil = 0
K.elyStop()
else
K.elyStart()
end
end

table.insert(Controller.beforeTick, math.min(2, #Controller.beforeTick + 1), K.guard("Elytra Mace", onElytraChainTick))
Log("INFO", "feature registered: Elytra Mace")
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
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or (K.extraBusy and K.extraBusy()) then return end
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




K.potionBusy = false
K.potionJob = nil
K.potionBtnOn = false
K.POTION_ORDER = {"swiftness", "strength", "fire_resistance"}
K.POTION_NAMES = {swiftness = "Speed", strength = "Strength", fire_resistance = "Fire Resistance"}
K.POTION_EFFECT = {swiftness = {"speed", "swiftness"}, strength = {"strength"}, fire_resistance = {"fire_resistance"}}
K.potionRetry = {}
K.potionWarn = {}
K.lastPotionThrow = {swiftness = -1000, strength = -1000, fire_resistance = -1000}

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


local function potionEffectActive(potionType)
local raw = LP:GetAttribute("Effects")
if type(raw) ~= "string" or raw == "" then return false end
local names = K.POTION_EFFECT[potionType] or {potionType}
if K.statusEffects then
local ok, effects = pcall(K.statusEffects.decode, raw)
if ok and type(effects) == "table" then
for _, name in ipairs(names) do
local e = effects[name]
if e and (type(e) ~= "table" or (e.ticks or 1) > 0) then return true end
end
return false
end
end
for _, name in ipairs(names) do
if raw:find(name, 1, true) then return true end
end
return false
end

local function selectedPotionTypes(dueOnly)
local list = {}
for _, potionType in ipairs(K.POTION_ORDER) do
if K.potionPick[potionType] then
if not dueOnly or (not potionEffectActive(potionType)
and os.clock() - K.lastPotionThrow[potionType] >= 3
and os.clock() >= (K.potionRetry[potionType] or 0)) then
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
K.lastPotionThrow[e.type] = os.clock()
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
if not ok then
Log("ERROR", "potions: " .. tostring(err))
pcall(function() Net.send({a = "inv", op = "close"}) end)
if u116_queue and previous ~= nil and Hands.inv.selected ~= previous and not K.potionJob then
u116_queue.select = previous
end
end

for _, potionType in ipairs(missing) do
K.potionRetry[potionType] = os.clock() + 10
if os.clock() - (K.potionWarn[potionType] or -100) > 30 then
K.potionWarn[potionType] = os.clock()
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
if job.sentAt then
local stack = hotbarAt(item.slot)
local gone = stack == nil or not isPotion(stack, item.type) or (stack.count or 1) < item.startCount
if gone then
item.done = true
job.idx = job.idx + 1
job.sentAt = nil
job.tries = 0
elseif os.clock() - job.sentAt > 0.35 then
job.sentAt = nil
job.tries = job.tries + 1
if job.tries >= 3 then
job.idx = job.idx + 1
job.tries = 0
end
end
return
end
local stack = hotbarAt(item.slot)
if not isPotion(stack, item.type) then
job.idx = job.idx + 1
return
end
item.startCount = stack.count or 1
if Hands.inv.selected ~= item.slot then u116_queue.select = item.slot end
silentLook(Controller.yaw, math.rad(89))
u116_queue.uses = (u116_queue.uses or 0) + 1
job.sentAt = os.clock()
end

table.insert(Controller.beforeTick, math.min(9, #Controller.beforeTick + 1), K.guard("Potions", onPotionTick))
Log("INFO", "feature registered: Potions")

function K.throwSelectedPotions()
local list = selectedPotionTypes(false)
if #list == 0 then
notify("Potions", "Pick a potion in Use Potions first")
return
end
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or (K.extraBusy and K.extraBusy()) then return end
for _, potionType in ipairs(list) do K.lastPotionThrow[potionType] = 0 end
throwPotions(list)
end

do
local clock = 0
track(RunService.Heartbeat:Connect(function(dt)
if not K.autoPotionOn then return end
clock = clock + dt
if clock < 0.25 then return end
clock = 0
if K.potionBusy or not isAlive() then return end
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or (K.extraBusy and K.extraBusy()) then return end
local due = selectedPotionTypes(true)
if #due > 0 then task.spawn(throwPotions, due) end
end))
end
end


do
local function defOf(item)
local ok, def = pcall(Items.def, item)
return ok and def or nil
end

local function pulseJump(owner)
owner = owner or "misc"
K.jumpOwner = owner
virtualSet("jump", true)
task.delay(0.08, function()
if K.jumpOwner == owner then
virtualSet("jump", false)
K.jumpOwner = nil
end
end)
end

local function chestIsElytra()
local chest = Hands.inv.armor and Hands.inv.armor.chest
return chest ~= nil and chest.id == "elytra"
end


K.lastGlideJump = -100
K.glideJumpReleaseAt = nil

local function onGlideTick(state)
local tick = Controller.tickCount
if K.glideJumpReleaseAt and tick >= K.glideJumpReleaseAt then
if K.jumpOwner == "glide" then
virtualSet("jump", false)
K.jumpOwner = nil
end
K.glideJumpReleaseAt = nil
end
if not K.autoGlideOn or not state or not isAlive() then return end
if K.elyTarget or (EL and EL.recoverUntil and EL.recoverUntil > tick) or clutchJob or state.gliding or state.onGround or state.inWater then return end
if (tonumber(state.fallDistance) or 0) < 0.6 then return end
if not state.vel or state.vel.Y >= 0 then return end
if not chestIsElytra() then return end
if K.glideJumpReleaseAt then return end
if tick - K.lastGlideJump < 8 then return end
K.lastGlideJump = tick
K.jumpOwner = "glide"
virtualSet("jump", true)
K.glideJumpReleaseAt = tick + 2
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
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or K.elyTarget or (K.extraBusy and K.extraBusy()) then return end
local held = hotbarAt(Hands.inv.selected)
if not (held and held.id == "wind_charge") then return end
silentLook(Controller.yaw, -math.rad(89.5))
if state.onGround and not state.inWater then pulseJump("wind") end
end


K.totemLast = -100
K.totemBusy = false

local function isTotemStack(stack)
local def = stack and defOf(stack)
return def ~= nil and def.kind == "totem"
end

local function onTotemTick(state)
if not K.autoTotemOn or not state or not isAlive() or not u116_queue or K.totemBusy then return end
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
local ok, err = pcall(function()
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
end)
pcall(function() Net.send({a = "inv", op = "close"}) end)
if not ok then Log("ERROR", "auto totem: " .. tostring(err)) end
task.wait(0.1)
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
local parented = pcall(function() gui.Parent = GetGuiParent() end)
if not parented or not gui.Parent then gui.Parent = PlayerGui end
K.espGui = gui

local rows = {}
local fx = {}
local tracers = {}
local Lighting = game:GetService("Lighting")
local fullbrightOriginal = nil

local function createTracer()
local line = Instance.new("Frame")
line.Name = "CysenseTracer"
line.AnchorPoint = Vector2.new(0.5, 0.5)
line.BackgroundColor3 = GOLD_LIGHT_C
line.BackgroundTransparency = 0.4
line.BorderSizePixel = 0
line.Size = UDim2.fromOffset(2, 0)
line.ZIndex = 0
line.Visible = false
line.Parent = gui
local gradient = Instance.new("UIGradient")
gradient.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.35),
NumberSequenceKeypoint.new(1, 1),
})
gradient.Parent = line
return line
end

function K.setFullbright(on)
if on then
if not fullbrightOriginal then
fullbrightOriginal = {
Brightness = Lighting.Brightness,
Ambient = Lighting.Ambient,
OutdoorAmbient = Lighting.OutdoorAmbient,
}
end
Lighting.Brightness = 2
Lighting.Ambient = Color3.new(1, 1, 1)
Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
elseif fullbrightOriginal then
Lighting.Brightness = fullbrightOriginal.Brightness
Lighting.Ambient = fullbrightOriginal.Ambient
Lighting.OutdoorAmbient = fullbrightOriginal.OutdoorAmbient
fullbrightOriginal = nil
end
end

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
slot.Size = UDim2.new(0, 26, 0, 31)
slot.BackgroundTransparency = 1
slot.LayoutOrder = order
slot.Visible = false
slot.Parent = parent
local iconBox = Instance.new("Frame")
iconBox.Size = UDim2.new(0, 26, 0, 26)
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
barBack.Size = UDim2.new(0, 26, 0, 3)
barBack.Position = UDim2.new(0, 0, 0, 28)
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
row.items.Size = UDim2.new(1, 0, 0, 31)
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


local function clearFx(char)
local entry = fx[char]
if not entry then return end
if entry.highlight then pcall(function() entry.highlight:Destroy() end) end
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

local function applyFx(char, kind)
local entry = fx[char]
if entry and entry.kind ~= kind then
clearFx(char)
entry = nil
end
if not entry then
entry = {kind = kind, parts = {}, stamp = 0}
fx[char] = entry
end
if kind == "Forcefield" then
if os.clock() - entry.stamp > 0.5 then
entry.stamp = os.clock()
for _, part in ipairs(char:GetDescendants()) do
if part:IsA("BasePart") and part.Transparency < 1 and part.Name ~= "HumanoidRootPart" then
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
if not entry.highlight or not entry.highlight.Parent then
local highlight = Instance.new("Highlight")
highlight.Name = "CysenseEspHighlight"
highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
highlight.Adornee = char
highlight.Parent = char
entry.highlight = highlight
end
local highlight = entry.highlight
highlight.OutlineColor = kind == "Chams" and GOLD_LIGHT_C or GOLD
highlight.FillColor = GOLD
highlight.FillTransparency = kind == "Chams" and 0.25 or 1
highlight.OutlineTransparency = kind == "Chams" and 0.55 or 0
end

local function hideRow(row)
if row and row.holder.Visible then row.holder.Visible = false end
end

local errorCount = 0

local function render()
local wantText = K.espName or K.espDist or K.espHealth or K.espItems
local camera = workspace.CurrentCamera
if not camera or (not wantText and not K.espChar and not K.espTracers) then
for _, row in pairs(rows) do hideRow(row) end
for char in pairs(fx) do clearFx(char) end
for _, tracer in pairs(tracers) do tracer.Visible = false end
return
end
local cameraPos = camera.CFrame.Position
local viewport = camera.ViewportSize
local originX, originY = viewport.X * 0.5, viewport.Y
local seen = {}
for _, player in ipairs(Players:GetPlayers()) do
local tracer = tracers[player]
if tracer then tracer.Visible = false end
if player ~= LP then
local char = player.Character
local row = rows[player]
local head = char and (char:FindFirstChild("Head") or char.PrimaryPart)
local alive = char and char:GetAttribute("Alive") ~= false and char:GetAttribute("Gamemode") ~= "spectator"
local studs = head and (head.Position - cameraPos).Magnitude
local inRange = studs and studs / BLOCK_STUDS <= K.espRange
if head and alive and inRange then
seen[char] = true
if K.espChar then applyFx(char, K.espCharType) elseif fx[char] then clearFx(char) end
local pos, onScreen = camera:WorldToViewportPoint(head.Position + Vector3.new(0, 1.4, 0))
if K.espTracers and onScreen and pos.Z > 0 then
if not tracer then
tracer = createTracer()
tracers[player] = tracer
end
local dx, dy = pos.X - originX, pos.Y - originY
local length = math.sqrt(dx * dx + dy * dy)
tracer.Position = UDim2.fromOffset((originX + pos.X) * 0.5, (originY + pos.Y) * 0.5)
tracer.Size = UDim2.fromOffset(2, length)
tracer.Rotation = math.deg(math.atan2(dx, -dy))
tracer.Visible = true
end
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

track(RunService.RenderStepped:Connect(function()
local ok, err = pcall(render)
if not ok then
errorCount = errorCount + 1
if errorCount <= 3 then Log("ERROR", "esp: " .. tostring(err)) end
end
end))

track(Players.PlayerRemoving:Connect(function(player)
local row = rows[player]
if row then row.holder:Destroy() end
rows[player] = nil
local tracer = tracers[player]
if tracer then tracer:Destroy() end
tracers[player] = nil
if player.Character then clearFx(player.Character) end
end))

function K.espUnload()
for char in pairs(fx) do clearFx(char) end
K.setFullbright(false)
if K.espGui then K.espGui:Destroy() end
end
Log("INFO", "feature registered: Player ESP, Tracers, Fullbright")
end

do
local HUD_W, HUD_H = 340, 32
local hudGui, hudStats, hudBar, hudTarget, hudTargetName, hudTargetInfo
local frames, lastSample, fps = 0, os.clock(), 60
local lastOut, lastIn = 0, 0
local lastTargetUpdate = 0
local Stats = game:GetService("Stats")

local function ensureHud()
if hudGui and hudGui.Parent then return end

hudGui = Instance.new("ScreenGui")
hudGui.Name = "CysenseHud"
hudGui.ResetOnSpawn = false
hudGui.IgnoreGuiInset = true
hudGui.DisplayOrder = 2000
hudGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local ok = pcall(function() hudGui.Parent = GetGuiParent() end)
if not ok or not hudGui.Parent then hudGui.Parent = PlayerGui end

local frame = Instance.new("Frame")
frame.Name = "Bar"
frame.AnchorPoint = Vector2.new(0.5, 0)
frame.Position = UDim2.new(0.5, 0, 0, 10)
frame.Size = UDim2.fromOffset(HUD_W, HUD_H)
frame.BackgroundColor3 = Color3.fromRGB(11, 9, 7)
frame.BackgroundTransparency = 0.12
frame.BorderSizePixel = 0
frame.Parent = hudGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = GOLD_DARK
stroke.Thickness = 1.3
stroke.Transparency = 0.2
stroke.Parent = frame

local badge = Instance.new("Frame")
badge.Position = UDim2.new(0, 11, 0.5, -8)
badge.Size = UDim2.fromOffset(3, 16)
badge.BackgroundColor3 = GOLD_LIGHT
badge.BorderSizePixel = 0
badge.Parent = frame
local badgeCorner = Instance.new("UICorner")
badgeCorner.CornerRadius = UDim.new(1, 0)
badgeCorner.Parent = badge

local brand = Instance.new("TextLabel")
brand.Position = UDim2.new(0, 21, 0, 0)
brand.Size = UDim2.fromOffset(72, HUD_H)
brand.BackgroundTransparency = 1
brand.Text = "CYSENSE"
brand.TextColor3 = GOLD_LIGHT
brand.Font = Enum.Font.GothamBold
brand.TextSize = 12
brand.TextXAlignment = Enum.TextXAlignment.Left
brand.Parent = frame

local divider = Instance.new("Frame")
divider.Position = UDim2.new(0, 92, 0.5, -8)
divider.Size = UDim2.fromOffset(1, 16)
divider.BackgroundColor3 = GOLD_DARK
divider.BackgroundTransparency = 0.45
divider.BorderSizePixel = 0
divider.Parent = frame

local stats = Instance.new("TextLabel")
stats.Position = UDim2.new(0, 100, 0, 0)
stats.Size = UDim2.new(1, -110, 1, 0)
stats.BackgroundTransparency = 1
stats.Text = "60 FPS  |  -- ms  |  out --  in -- /s"
stats.TextColor3 = Color3.fromRGB(226, 216, 196)
stats.Font = Enum.Font.GothamMedium
stats.TextSize = 11
stats.TextXAlignment = Enum.TextXAlignment.Right
stats.Parent = frame

local tframe = Instance.new("Frame")
tframe.Name = "Target"
tframe.AnchorPoint = Vector2.new(0.5, 0)
tframe.Position = UDim2.new(0.5, 0, 0, 48)
tframe.Size = UDim2.fromOffset(300, 46)
tframe.BackgroundColor3 = Color3.fromRGB(11, 9, 7)
tframe.BackgroundTransparency = 0.16
tframe.BorderSizePixel = 0
tframe.Visible = false
tframe.Parent = hudGui

local tcorner = Instance.new("UICorner")
tcorner.CornerRadius = UDim.new(0, 10)
tcorner.Parent = tframe

local tstroke = Instance.new("UIStroke")
tstroke.Color = GOLD_DARK
tstroke.Thickness = 1.2
tstroke.Transparency = 0.25
tstroke.Parent = tframe

local tbadge = Instance.new("Frame")
tbadge.Position = UDim2.new(0, 11, 0.5, -14)
tbadge.Size = UDim2.fromOffset(3, 28)
tbadge.BackgroundColor3 = GOLD_LIGHT
tbadge.BorderSizePixel = 0
tbadge.Parent = tframe
local tbadgeCorner = Instance.new("UICorner")
tbadgeCorner.CornerRadius = UDim.new(1, 0)
tbadgeCorner.Parent = tbadge

local tname = Instance.new("TextLabel")
tname.Position = UDim2.new(0, 21, 0, 5)
tname.Size = UDim2.new(1, -32, 0, 17)
tname.BackgroundTransparency = 1
tname.Text = "Target"
tname.TextColor3 = GOLD_LIGHT
tname.Font = Enum.Font.GothamBold
tname.TextSize = 11
tname.TextXAlignment = Enum.TextXAlignment.Left
tname.Parent = tframe

local tinfo = Instance.new("TextLabel")
tinfo.Position = UDim2.new(0, 21, 0, 23)
tinfo.Size = UDim2.new(1, -32, 0, 17)
tinfo.BackgroundTransparency = 1
tinfo.Text = ""
tinfo.TextColor3 = Color3.fromRGB(226, 216, 196)
tinfo.Font = Enum.Font.GothamMedium
tinfo.TextSize = 10
tinfo.TextXAlignment = Enum.TextXAlignment.Left
tinfo.Parent = tframe

hudStats = stats
hudBar = frame
hudTarget = tframe
hudTargetName = tname
hudTargetInfo = tinfo
end

local function refreshHudVisible()
if not hudGui then return end
local barOn = K.hudOn == true
local targetOn = K.targetHudOn == true
hudGui.Enabled = barOn or targetOn
if hudBar then hudBar.Visible = barOn end
if hudTarget and not targetOn then hudTarget.Visible = false end
end

local function readPing()
local ok, value = pcall(function()
return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
end)
if ok and type(value) == "number" then return math.floor(value + 0.5) end
return nil
end

local function pickHudTarget()
local okTargets, targets = pcall(World.targets)
if not okTargets or type(targets) ~= "table" then return nil end
local eye = Controller.eye()
if not eye then return nil end
local look = Controller.look()
local best, bestScore, bestDist, bestHp = nil, math.huge, 0, 20
for _, t in ipairs(targets) do
local m = t.model
if m and t.feet and not K.isOwnerModel(m) then
local alive = m:GetAttribute("Alive")
local hp = m:GetAttribute("Health")
if type(hp) ~= "number" then
local hum = m:FindFirstChildOfClass("Humanoid")
hp = hum and hum.Health or 20
end
if alive ~= false and hp > 0 then
local center = t.feet + Vector3.new(0, (tonumber(t.height) or 1.8) * 0.5, 0)
local delta = center - eye
local dist = delta.Magnitude
if dist > 0.1 and dist <= 96 then
local facing = look:Dot(delta / dist)
local score = dist * (2 - facing)
if score < bestScore then
best, bestScore, bestDist, bestHp = t, score, dist, hp
end
end
end
end
end
return best, bestDist, bestHp
end

local function updateTargetPanel()
if not hudTarget or not hudTargetName or not hudTargetInfo then return end
if K.targetHudOn ~= true then
hudTarget.Visible = false
return
end
local t, dist, hp = pickHudTarget()
if not t then
hudTarget.Visible = false
return
end
local plr = Players:GetPlayerFromCharacter(t.model)
local displayName = (plr and plr.DisplayName) or t.model.Name
local held = t.model:GetAttribute("Held")
local using = t.model:GetAttribute("Using")
if type(held) ~= "string" or held == "" then held = "none" end
if type(using) ~= "string" or using == "" then using = "none" end
hudTargetName.Text = string.format("%s  |  %.1f HP  |  %.1f blocks", tostring(displayName), tonumber(hp) or 0, tonumber(dist) or 0)
hudTargetInfo.Text = "Held: " .. held .. "   Using: " .. using
hudTarget.Visible = true
end

function K.setHud(on)
K.hudOn = on and true or false
if K.hudOn or K.targetHudOn then ensureHud() end
refreshHudVisible()
end

function K.setTargetHud(on)
K.targetHudOn = on and true or false
if K.hudOn or K.targetHudOn then ensureHud() end
refreshHudVisible()
if K.targetHudOn then updateTargetPanel() end
end

track(RunService.RenderStepped:Connect(function()
frames = frames + 1
local now = os.clock()
local elapsed = now - lastSample
if elapsed >= 0.5 then
fps = frames / elapsed
frames = 0
lastSample = now
if hudGui and hudGui.Enabled then
local ping = readPing()
local outCount = tonumber(K.netOutCount) or 0
local inCount = tonumber(K.netInCount) or 0
local outRate = math.max(0, (outCount - lastOut) / elapsed)
local inRate = math.max(0, (inCount - lastIn) / elapsed)
lastOut, lastIn = outCount, inCount
if hudStats and K.hudOn then
hudStats.Text = string.format("%d FPS  |  %s ms  |  %dP  |  out %d  in %d /s",
math.floor(fps + 0.5), ping and tostring(ping) or "--", #Players:GetPlayers(),
math.floor(outRate + 0.5), math.floor(inRate + 0.5))
end
end
end
if now - lastTargetUpdate >= 0.1 then
lastTargetUpdate = now
if K.targetHudOn then
if not hudGui then
if K.hudOn or K.targetHudOn then ensureHud() end
refreshHudVisible()
end
updateTargetPanel()
end
end
end))

K.hudUnload = function()
if hudGui then hudGui:Destroy() hudGui = nil end
hudBar, hudTarget, hudTargetName, hudTargetInfo = nil, nil, nil, nil
end
end

K.PEARL_SPEED = 1.5
K.pearlDelay = 7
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
for _, dd in ipairs({dPref, dPref - 1, dPref + 1, dPref - 2, dPref + 2}) do
if dd >= 3 then
if not horizontal then
for n = dd + 1, dd + 60 do
local r = catchResidual(eye, vel, airborne, yaw, math.pi / 2, dd, n)
if r <= 0 then
local rPrev = n - 1 > dd and catchResidual(eye, vel, airborne, yaw, math.pi / 2, dd, n - 1) or math.huge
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
for n = dd + 2, dd + 50 do
local signLo = catchResidual(eye, vel, airborne, yaw, lo, dd, n) <= 0
local signHi = catchResidual(eye, vel, airborne, yaw, hi, dd, n) <= 0
if signLo ~= signHi then
local a, b = lo, hi
for _ = 1, 30 do
local mid = (a + b) / 2
if (catchResidual(eye, vel, airborne, yaw, mid, dd, n) <= 0) == signLo then a = mid else b = mid end
end
local pitch = (a + b) / 2
candidates[#candidates + 1] = {n = n, d = dd, pitch = pitch,
score = math.abs(pitch - pitch0) * 2 + 0.05 * math.abs(dd - dPref)}
end
end
end
end
end
table.sort(candidates, function(x, y) return x.score < y.score end)
for _, c in ipairs(candidates) do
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
if Hands.using then pcall(Hands.stopUsing, false) end
if Hands.inv.selected ~= job.pearlSlot then
u116_queue.select = job.pearlSlot
job.nextTick = tick + 2
else
job.nextTick = tick
end
job.phase = 2
elseif job.phase == 2 then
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
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or (K.extraBusy and K.extraBusy()) or not isAlive() then return end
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
if not K.clutchOn or not state or not isAlive() or not u116_queue then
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

carts.inf.gui, carts.inf.btn = makeFloatBtn("BOOST", carts.inf.start, -150, function() return carts.inf.locked end, 0.3)
carts.inf.btn.TextSize = 11

carts.lunge.start = K.startLunge
carts.lunge.gui, carts.lunge.btn = makeFloatBtn("LUNGE", K.startLunge, -150, function() return carts.lunge.locked end)
carts.lunge.btn.TextSize = 11
carts.lunge.btn.TextWrapped = true


K.potionGui, K.potionBtn = makeFloatBtn("POTION", K.throwSelectedPotions, -150, function() return K.potionBtnLocked end, 0.7)
K.potionBtn.TextSize = 11
K.potionGui.Enabled = K.potionBtnOn == true

K.refreshCarts()

unloadCysense = function()
if K.autosaveSave then pcall(K.autosaveSave) end
for _, conn in ipairs(connections) do pcall(function() conn:Disconnect() end) end
connections = {}
for _, list in ipairs({Controller.beforeTick, Controller.onTick}) do
for i = #list, 1, -1 do
if K.ourTicks[list[i]] or list[i] == onPostTick then table.remove(list, i) end
end
end
if xbowJob then finishXbow(xbowJob) end
if shieldJob then finishShield(shieldJob) end
if gapJob then finishGap(gapJob) end
if clutchJob then finishClutch(clutchJob) end
if webJob then finishWeb(webJob) end
if maceJob then K.finishMace(maceJob) end
if pearlJob then finishPearl(pearlJob) end
if K.extraStopAll then pcall(K.extraStopAll) end
K.autoPotionOn = false
K.autoSpearOn = false
K.autoWindOn = false
K.blockOn = false
K.autoThrowOn = false
K.tridentMaceOn = false
K.potionJob = nil
K.featCaptureKey = nil
if K.elyStop then pcall(K.elyStop) end
if K.potionGui then K.potionGui:Destroy() end
if K.espUnload then pcall(K.espUnload) end
if K.hudUnload then pcall(K.hudUnload) end
if K.newVisualsCleanup then pcall(K.newVisualsCleanup) end
if K.kickRestore then pcall(K.kickRestore) end
if K.netWrap then pcall(function() Net.send = K.netWrap end) end
if K.ownerGuardOriginal then pcall(function() Net.send = K.ownerGuardOriginal end) end
if K.inSniffConn then pcall(function() K.inSniffConn:Disconnect() end) end
onPostTick()
K.captureId = nil
for _, cart in pairs(carts) do
if cart.gui then cart.gui:Destroy() end
end
for _, q in pairs(K.quick) do
if q.gui then q.gui:Destroy() end
end
if K.akRestore then pcall(K.akRestore) end
if K.pickRestore then pcall(K.pickRestore) end
LP:SetAttribute("CreatorReach", K.origCreatorReach)
if env.CysenseClientCleanup then pcall(env.CysenseClientCleanup) end
pcall(function() Window:Destroy() end)
env.CysenseClientUnload = nil
end
env.CysenseClientUnload = unloadCysense


-- ============================================================
-- 15  AUTOSAVE & PERSISTENCE
-- ============================================================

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
data.featureKeys = {}
for uiKey, key in pairs(K.featureKeys or {}) do data.featureKeys[uiKey] = key.Name end
return data
end

function K.autosaveSignature(data)
local parts = {}
for key, v in pairs(data.ui) do table.insert(parts, key .. "=" .. tostring(v)) end
for name, p in pairs(data.pos) do table.insert(parts, name .. "@" .. table.concat(p, ",")) end
for id, keyName in pairs(data.keys or {}) do table.insert(parts, "key:" .. id .. "=" .. keyName) end
for potionType, on in pairs(data.potions or {}) do table.insert(parts, "potion:" .. potionType .. "=" .. tostring(on)) end
for uiKey, keyName in pairs(data.featureKeys or {}) do table.insert(parts, "featkey:" .. uiKey .. "=" .. keyName) end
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
local cam = workspace.CurrentCamera
local viewport = cam and cam.ViewportSize or Vector2.new(1280, 720)
local size = reg.btn.Size.X.Offset > 0 and reg.btn.Size.X.Offset or 84
local left = math.clamp(p[1] * viewport.X + p[2], 4, math.max(4, viewport.X - size - 4))
local top = math.clamp(p[3] * viewport.Y + p[4], 4, math.max(4, viewport.Y - size - 4))
reg.btn.Position = UDim2.fromOffset(left, top)
end
end
for id, keyName in pairs(data.keys or {}) do
local okKey, code = pcall(function() return Enum.KeyCode[keyName] end)
if okKey and code and carts[id] then K.keys[id] = code end
end
K.featureKeys = K.featureKeys or {}
for uiKey, keyName in pairs(data.featureKeys or {}) do
local entry = K.ui[uiKey]
if entry and entry.kind == "Toggle" then
local okKey, code = pcall(function() return Enum.KeyCode[keyName] end)
if okKey and code then K.featureKeys[uiKey] = code end
end
end
if K.updateFeatureBindLabel then pcall(K.updateFeatureBindLabel) end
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

do
local sniffWindow, sniffCount = 0, 0

local function describe(v, depth)
depth = depth or 0
local tv = type(v)
if tv == "number" then
if v ~= v then return "nan" end
if v == math.huge then return "inf" end
if v == -math.huge then return "-inf" end
if v % 1 == 0 then return tostring(v) end
return string.format("%.3f", v)
elseif tv == "string" then
return string.format("%q", #v > 120 and (v:sub(1, 117) .. "...") or v)
elseif tv == "boolean" or tv == "nil" then
return tostring(v)
elseif typeof and typeof(v) == "Vector3" then
return string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z)
elseif typeof and typeof(v) == "Vector2" then
return string.format("(%.2f, %.2f)", v.X, v.Y)
elseif tv == "table" then
if depth >= 2 then return "{...}" end
local parts = {}
local n = 0
for k, val in pairs(v) do
if type(k) ~= "function" then
n = n + 1
if n > 24 then parts[#parts + 1] = "..." break end
parts[#parts + 1] = tostring(k) .. "=" .. describe(val, depth + 1)
end
end
table.sort(parts)
return "{" .. table.concat(parts, ", ") .. "}"
elseif tv == "function" then
return "<function>"
end
return "<" .. tv .. ">"
end
K.describe = describe

local function sniffLog(kind, payload)
local now = os.clock()
if now - sniffWindow >= 1 then
sniffWindow, sniffCount = now, 0
end
if sniffCount >= math.max(1, tonumber(K.sniffRate) or 8) then return end
sniffCount = sniffCount + 1
Log("SNIFF", kind .. " " .. describe(payload))
end

K.sniffLog = sniffLog

if type(Net.send) == "function" and not K.netWrap then
local previous = Net.send
local ok = pcall(function()
Net.send = function(message, ...)
if type(message) == "table" then
K.netOutCount = (tonumber(K.netOutCount) or 0) + 1
if K.antiFallOn and message.a == "land" then return end
if K.stripForeignFlag then message.q = nil end
if Net.tickOf then
local tOk, tickVal = pcall(Net.tickOf)
if tOk and tickVal ~= nil then message.k = tickVal end
end
if K.sniffOut then sniffLog("out", message) end
end
return previous(message, ...)
end
end)
if ok then
K.netWrap = previous
Log("INFO", "net wrapper installed")
else
Log("WARN", "net wrapper could not be installed")
end
end

do
local okR, remotes = pcall(function()
return ReplicatedStorage:WaitForChild("GameShared", 3):WaitForChild("Remotes", 3)
end)
if okR and remotes then
local eventRemote = remotes:FindFirstChild("Event")
if eventRemote and eventRemote:IsA("RemoteEvent") then
local conn = eventRemote.OnClientEvent:Connect(function(eventName, data)
K.netInCount = (tonumber(K.netInCount) or 0) + 1
if K.sniffIn then sniffLog("in", {event = eventName, data = data}) end
end)
if type(track) == "function" then track(conn) else K.inSniffConn = conn end
end
end
end

function K.setAntiKick(on)
if on and not K.kickRestore then
local hooked = false
if type(hookfunction) == "function" then
pcall(function()
local originalKick = LP.Kick
local hook = hookfunction(originalKick, function(self, ...)
if self == LP then
Log("WARN", "blocked local kick call")
return nil
end
return originalKick(self, ...)
end)
local function restore()
if K.kickRestore == nil then return end
K.kickRestore = nil
pcall(function() hookfunction(hook, originalKick) end)
end
K.kickRestore = restore
K.akRestore = restore
hooked = true
end)
end
if not hooked then Log("WARN", "anti-kick hook unavailable") end
elseif not on and K.kickRestore then
pcall(K.kickRestore)
end
end

local AUTO_KINDS = {sword = true, axe = true, spear = true, mace = true, trident = true}
local lastAuraSwing = 0
local triggerId, triggerSince = nil, 0
local lastAuraScan, lastTriggerScan = 0, 0
local function auraScanGap()
return math.min(0.1, 1 / math.max(1, tonumber(K.killAuraCps) or 8))
end

local function weaponCooling(held)
if type(Hands.cooldownFraction) ~= "function" or not (held and held.id) then return false end
local ok, frac = pcall(Hands.cooldownFraction, held.id)
return ok and type(frac) == "number" and frac > 0.05
end

local function targetIsAlive(t)
local alive = t.model:GetAttribute("Alive")
if alive == false then return false end
local hp = t.model:GetAttribute("Health")
if type(hp) == "number" then return hp > 0 end
local hum = t.model:FindFirstChildOfClass("Humanoid")
return hum == nil or hum.Health > 0
end

local function pickAutoTarget(eye, look, maxReach, fovDeg, mode)
if type(World.targets) ~= "function" then return nil end
local bestT, bestScore, bestYaw, bestPitch, bestPoint = nil, math.huge, nil, nil, nil
for _, t in ipairs(World.targets()) do
local allowed = type(t) == "table" and t.model ~= nil and t.feet ~= nil and not K.isOwnerModel(t.model)
if allowed and targetIsAlive(t) then
local dir, yaw, pitch = K.getTargetAim(eye, t)
if dir then
local angle = math.deg(math.acos(math.clamp(look:Dot(dir), -1, 1)))
if angle <= fovDeg then
local hit = World.rayBox(eye, dir, t.feet, t.height, 0, t.width)
if hit and hit <= maxReach then
local clear = true
if K.auraRequireLos then
local wall = World.blockRay(eye, dir, hit, {"Solid"})
clear = not wall or wall.dist >= hit - 0.05
end
if clear then
local score = hit
if mode == "Crosshair" then
score = angle + hit * 0.05
elseif mode == "Lowest Health" then
local hp = tonumber(t.model:GetAttribute("Health"))
if not hp then
local hum = t.model:FindFirstChildOfClass("Humanoid")
hp = hum and hum.Health or 20
end
score = hp + hit * 0.05
end
if score < bestScore then
bestT, bestScore, bestYaw, bestPitch, bestPoint = t, score, yaw, pitch, eye + dir * hit
end
end
end
end
end
end
end
if bestT then return bestT, bestPoint, bestYaw, bestPitch end
return nil
end

local function queueAutoSwing(target, yaw, pitch)
if K.pendingRestore then return false end
local jYaw, jPitch = K.aimJitterAngles(yaw, pitch)
if K.isMobile then
silentLook(jYaw, jPitch)
if virtualTap("attack") then
if u116_queue then
local attacks = tonumber(rawget(u116_queue, "attacks")) or 0
if attacks > 0 then return true end
else
return true
end
end
end
if not u116_queue then return false end
if u116_queue.select then return false end
silentLook(jYaw, jPitch)
K.forceTarget(target)
u116_queue.attacks = (u116_queue.attacks or 0) + 1
return true
end

local auraStunJob = nil
K.auraStunActive = false

local function restoreAuraStunSlot(job)
if not job or not job.prevSlot then return end
if Hands.inv.selected == job.prevSlot then return end
if K.isMobile then
if type(Hands.select) == "function" then pcall(Hands.select, job.prevSlot) end
elseif u116_queue and not u116_queue.select then
u116_queue.select = job.prevSlot
end
end

local function clearAuraStun(restore)
local job = auraStunJob
auraStunJob = nil
K.auraStunActive = false
if K.extraActive then K.extraActive.auraStun = nil end
if restore and job then restoreAuraStunSlot(job) end
end

if K.extraCancel then
K.extraCancel.auraStun = function() clearAuraStun(true) end
end

local function selectAuraSlot(job, slot)
if Hands.inv.selected == slot then return true end
if K.isMobile then
if type(Hands.select) == "function" then pcall(Hands.select, slot) end
elseif u116_queue and not u116_queue.select then
u116_queue.select = slot
end
job.at = Controller.tickCount + 1
return false
end

local function aimAuraStun(job)
local model = job.target and job.target.model
if not (model and model.Parent ~= nil and targetIsAlive(job.target)) then return false end
local eye = Controller.eye()
if not eye then return false end
local dir, yaw, pitch = K.getTargetAim(eye, job.target)
if not dir then return false end
if type(yaw) ~= "number" then yaw = math.atan2(-dir.X, -dir.Z) end
if type(pitch) ~= "number" then pitch = math.asin(math.clamp(dir.Y, -0.999, 0.999)) end
local jYaw, jPitch = K.aimJitterAngles(yaw, pitch)
silentLook(jYaw, jPitch)
return true
end

local function stunSlamForAura(target, yaw, pitch)
if K.stunSlamOn ~= true or not target or not target.model then return false end
if K.slam or K.auraStunActive then return false end
local model = target.model
if not K.isShielding(model) then return false end
local tick = Controller.tickCount
local id = target.id or model.Name
if (K.stunLock[id] or 0) > tick then return false end
local axeSlot = K.getShieldBreakSlot and K.getShieldBreakSlot()
local maceSlot = nil
if K.maceSwitch and K.getBestMaceSlot then maceSlot = K.getBestMaceSlot(tonumber((Controller.state or {}).fallDistance) or 0) end
if not maceSlot then
for i = 1, 9 do
local it = hotbarAt(i)
if type(it) == "table" and it.id == "mace" then maceSlot = i break end
end
end
if not axeSlot or not maceSlot then return false end
if not Controller.eye() then return false end
auraStunJob = {
target = target,
prevSlot = Hands.inv.selected,
axeSlot = axeSlot,
maceSlot = maceSlot,
phase = Hands.inv.selected == axeSlot and "axe" or "axeSelect",
at = tick + 1,
expires = tick + 40,
}
K.auraStunActive = true
if K.extraActive then K.extraActive.auraStun = true end
K.stunLock[id] = tick + 40
return true
end

local function stepAuraStun()
local job = auraStunJob
if not job then return end
if not K.stunSlamOn or not isAlive() or not Controller.state then clearAuraStun(true) return end
local tick = Controller.tickCount
if tick > job.expires then clearAuraStun(true) return end
if job.phase == "axeSelect" or job.phase == "maceSelect" then
if tick < job.at then return end
local slot = job.phase == "axeSelect" and job.axeSlot or job.maceSlot
if Hands.inv.selected ~= slot then
if not selectAuraSlot(job, slot) then return end
end
job.phase = job.phase == "axeSelect" and "axe" or "mace"
return
end
if job.phase == "axe" or job.phase == "mace" then
if not aimAuraStun(job) then clearAuraStun(true) return end
if K.isMobile then
virtualTap("attack")
elseif u116_queue then
u116_queue.attacks = (u116_queue.attacks or 0) + 1
if K.forceTarget then K.forceTarget(job.target) end
end
if job.phase == "axe" then
job.phase = "maceSelect"
job.at = tick + 2
else
job.phase = "restore"
job.doneAt = tick + 2
end
return
end
if job.phase == "restore" then
if tick >= job.doneAt then clearAuraStun(true) end
end
end

local function onAutoAttackTick(state)
if auraStunJob then
stepAuraStun()
return
end
if not K.killAuraOn and not K.triggerBotOn then
triggerId = nil
return
end
if not isAlive() or not state or (not u116_queue and not K.isMobile) then return end
if Hands.using or K.sideJob() or K.pendingRestore then triggerId = nil return end
if K.extraBusy and K.extraBusy() then triggerId = nil return end
local held = hotbarAt(Hands.inv.selected)
local okDef, def = false, nil
if held then okDef, def = pcall(Items.def, held) end
local kind = (okDef and type(def) == "table" and def.kind) or (held and held.id) or nil
if K.auraRequireWeapon and not AUTO_KINDS[kind or ""] then triggerId = nil return end
local eye = Controller.eye()
if not eye then return end
local look = Controller.look()
local now = os.clock()

if K.triggerBotOn and not weaponCooling(held) then
if now - lastTriggerScan >= 0.08 then
lastTriggerScan = now
local t, point, yaw, pitch = pickAutoTarget(eye, look, math.min(tonumber(K.reachRange) or 3.5, 6), math.max(1, tonumber(K.triggerBotFov) or 12), "Crosshair")
if t then
local id = t.id or (t.model and t.model.Name)
if triggerId ~= id then
triggerId, triggerSince = id, now
elseif now - triggerSince >= math.max(0, tonumber(K.triggerBotDelay) or 0.12) then
if now - lastAuraSwing >= 1 / math.max(1, tonumber(K.killAuraCps) or 8) then
if stunSlamForAura(t, yaw, pitch) or queueAutoSwing(t, yaw, pitch) then
lastAuraSwing = now
triggerId = nil
end
end
end
else
triggerId = nil
end
end
end

if K.killAuraOn and K.auraAutoHit and not weaponCooling(held) then
local cps = math.max(1, tonumber(K.killAuraCps) or 8)
if now - lastAuraSwing >= 1 / cps and now - lastAuraScan >= auraScanGap() then
lastAuraScan = now
local mode = K.killAuraMode or "Nearest"
local reach = math.min(tonumber(K.killAuraRange) or 3.4, 6)
local auraFov = math.clamp(tonumber(K.auraFov) or 360, 30, 360)
local t, point, yaw, pitch = pickAutoTarget(eye, look, reach, mode == "Crosshair" and math.min(90, auraFov) or auraFov, mode)
if t and (stunSlamForAura(t, yaw, pitch) or queueAutoSwing(t, yaw, pitch)) then
lastAuraSwing = now
end
end
end
end

table.insert(Controller.beforeTick, 1, K.guard("Auto Attack", onAutoAttackTick))

do
K.autoSpearOn = K.autoSpearOn == true
K.autoSpearRange = math.clamp(tonumber(K.autoSpearRange) or 8, 4.5, 30)
K.autoSpearCooldownUntil = tonumber(K.autoSpearCooldownUntil) or 0
local spearJob = nil

local function spearDefOf(item)
local ok, def = pcall(Items.def, item)
return ok and def or nil
end

local function isSpearItem(item)
local def = spearDefOf(item)
return def ~= nil and def.kind == "spear"
end

local function releaseSpear(job)
if Hands.using and Hands.using.kind == "spear" then pcall(Hands.stopUsing, false) end
if job and job.prevSlot and job.prevSlot ~= job.slot and Hands.inv.selected ~= job.prevSlot then
if K.isMobile then
if type(Hands.select) == "function" then pcall(Hands.select, job.prevSlot) end
elseif u116_queue and not u116_queue.select then
u116_queue.select = job.prevSlot
end
end
spearJob = nil
if K.extraActive then K.extraActive.spear = nil end
end

if K.extraCancel then
K.extraCancel.spear = function()
if spearJob then releaseSpear(spearJob) end
end
end

local function pickSpearTarget(eye, look, range)
local okTargets, targets = pcall(World.targets)
if not okTargets or type(targets) ~= "table" then return nil end
local best, bestScore = nil, math.huge
for _, t in ipairs(targets) do
local m = t.model
if m and t.feet and not K.isOwnerModel(m) then
local alive = m:GetAttribute("Alive")
local hp = m:GetAttribute("Health")
local okHp = true
if type(hp) == "number" then okHp = hp > 0 else
local hum = m:FindFirstChildOfClass("Humanoid")
okHp = hum == nil or hum.Health > 0
end
if alive ~= false and okHp then
local dir, yaw, pitch = K.getTargetAim(eye, t)
if dir then
local hit = World.rayBox(eye, dir, t.feet, t.height, 0, t.width)
if hit and hit <= range then
local wall = World.blockRay(eye, dir, hit, {"Solid"})
if not wall or wall.dist >= hit - 0.05 then
local angle = math.deg(math.acos(math.clamp(look:Dot(dir), -1, 1)))
if angle <= 120 then
local score = angle + hit * 2
if score < bestScore then best, bestScore = t, score end
end
end
end
end
end
end
end
return best, bestScore
end

local function onAutoSpearTick(state)
local job = spearJob
local tick = Controller.tickCount
if job then
if not K.autoSpearOn or not state or not isAlive() or not u116_queue then releaseSpear(job) return end
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or K.auraStunActive or K.pendingRestore or (K.extraBusy and K.extraBusy("spear")) then releaseSpear(job) return end
if job.phase == "select" then
if tick < job.at then return end
if Hands.inv.selected ~= job.slot then
if Hands.using then releaseSpear(job) return end
if not u116_queue.select then u116_queue.select = job.slot end
job.at = tick + 1
return
end
if u116_queue.select then return end
if Hands.using then releaseSpear(job) return end
local item = hotbarAt(job.slot)
if not item then releaseSpear(job) return end
job.phase = "charge"
job.started = tick
u116_queue.uses = (u116_queue.uses or 0) + 1
return
elseif job.phase == "charge" then
local using = Hands.using
if not using then
if tick - job.started > 3 then
releaseSpear(job)
K.autoSpearCooldownUntil = tick + 10
end
return
end
if using.kind ~= "spear" then releaseSpear(job) return end
job.usingStart = job.usingStart or tonumber(using.start) or tick
local eye = Controller.eye()
if eye then
local target = pickSpearTarget(eye, Controller.look(), job.range or tonumber(K.autoSpearRange) or 8)
if target then
local dir, yaw, pitch = K.getTargetAim(eye, target)
if dir then
if type(yaw) ~= "number" then yaw = math.atan2(-dir.X, -dir.Z) end
if type(pitch) ~= "number" then pitch = math.asin(math.clamp(dir.Y, -0.999, 0.999)) end
local jYaw, jPitch = K.aimJitterAngles(yaw, pitch)
silentLook(jYaw, jPitch)
end
end
end
local item = hotbarAt(job.slot)
local def = spearDefOf(item)
local delayTicks = math.ceil(((def and tonumber(def.chargeDelay)) or 0.4) * 20)
if tick - job.usingStart >= delayTicks + 1 then
releaseSpear(job)
K.autoSpearCooldownUntil = tick + 16
end
return
end
end
if not K.autoSpearOn or not state or not isAlive() or not u116_queue then return end
if tick < (K.autoSpearCooldownUntil or 0) then return end
if Hands.using or K.pendingRestore or K.auraStunActive then return end
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() then return end
if K.extraBusy and K.extraBusy() then return end
if state.gliding then return end
local spearSlot = findHotbarSlot(isSpearItem)
if not spearSlot then return end
local eye = Controller.eye()
if not eye then return end
local target = pickSpearTarget(eye, Controller.look(), tonumber(K.autoSpearRange) or 8)
if not target then return end
spearJob = {phase = "select", slot = spearSlot, prevSlot = (Hands.inv.selected ~= spearSlot) and Hands.inv.selected or nil, at = tick, range = tonumber(K.autoSpearRange) or 8}
if K.extraActive then K.extraActive.spear = true end
if Hands.inv.selected ~= spearSlot then
if not u116_queue.select then u116_queue.select = spearSlot end
spearJob.at = tick + 1
end
end

table.insert(Controller.beforeTick, 1, K.guard("Auto Charged Spear", onAutoSpearTick))
Log("INFO", "feature registered: Auto Charged Spear")
end

do
K.autoWindOn = K.autoWindOn == true
K.windSetupRange = math.clamp(tonumber(K.windSetupRange) or 6, 2, 12)
K.windSetupCooldownUntil = tonumber(K.windSetupCooldownUntil) or 0
local windSetupJob = nil

local function cancelWindSetup()
local job = windSetupJob
if job and job.restoreSlot and Hands.inv.selected ~= job.restoreSlot then
if K.isMobile then
if type(Hands.select) == "function" then pcall(Hands.select, job.restoreSlot) end
elseif u116_queue and not u116_queue.select then
u116_queue.select = job.restoreSlot
end
end
windSetupJob = nil
if K.extraActive then K.extraActive.wind = nil end
end

if K.extraCancel then
K.extraCancel.wind = cancelWindSetup
end

local function windSetupTarget(state, range)
local okTargets, targets = pcall(World.targets)
if not okTargets or type(targets) ~= "table" then return nil end
local best, bestDist = nil, range + 1
for _, t in ipairs(targets) do
local m = t.model
if m and t.feet and not K.isOwnerModel(m) then
local alive = m:GetAttribute("Alive")
local hp = m:GetAttribute("Health")
local okHp = true
if type(hp) == "number" then okHp = hp > 0 else
local hum = m:FindFirstChildOfClass("Humanoid")
okHp = hum == nil or hum.Health > 0
end
if alive ~= false and okHp then
local dx = t.feet.X - state.pos.X
local dz = t.feet.Z - state.pos.Z
local hd = math.sqrt(dx * dx + dz * dz)
local dy = t.feet.Y - state.pos.Y
if hd <= range and dy >= -3 and dy <= 2.5 and hd < bestDist then
best, bestDist = t, hd
end
end
end
end
return best, bestDist
end

local function onWindSetupTick(state)
local job = windSetupJob
local tick = Controller.tickCount
if job then
if not K.autoWindOn or not state or not isAlive() or not u116_queue then cancelWindSetup() return end
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or K.auraStunActive or K.pendingRestore then cancelWindSetup() return end
if tick < job.at then return end
if job.phase == "select" then
if Hands.inv.selected ~= job.windSlot then
if not u116_queue.select then u116_queue.select = job.windSlot end
job.at = tick + 1
return
end
if u116_queue.select then return end
if Hands.using then cancelWindSetup() return end
if not windSetupTarget(state, tonumber(K.windSetupRange) or 6) then cancelWindSetup() return end
silentLook(Controller.yaw, -math.rad(89.5))
u116_queue.uses = (u116_queue.uses or 0) + 1
if state.onGround and not state.inWater then
K.jumpOwner = "windsetup"
virtualSet("jump", true)
task.delay(0.08, function()
if K.jumpOwner == "windsetup" then
virtualSet("jump", false)
K.jumpOwner = nil
end
end)
end
job.phase = "restore"
job.at = tick + 1
return
elseif job.phase == "restore" then
if job.restoreSlot and job.restoreSlot ~= job.windSlot and Hands.inv.selected ~= job.restoreSlot and not u116_queue.select then
u116_queue.select = job.restoreSlot
end
cancelWindSetup()
K.windSetupCooldownUntil = tick + 16
return
end
end
if not K.autoWindOn or not state or not isAlive() or not u116_queue then return end
if not K.maceOn then return end
if tick < (K.windSetupCooldownUntil or 0) then return end
if Hands.using or K.pendingRestore or K.auraStunActive or K.slam or maceJob then return end
if xbowJob or shieldJob or gapJob or clutchJob or webJob or pearlJob or K.sideJob() then return end
if K.extraBusy and K.extraBusy() then return end
if state.gliding or state.inWater or not state.onGround then return end
if (tonumber(state.fallDistance) or 0) > 0 then return end
local windSlot = findHotbarSlot(function(it) return type(it) == "table" and it.id == "wind_charge" end)
if not windSlot then return end
local maceSlot = findHotbarSlot(function(it) return type(it) == "table" and it.id == "mace" end)
if not maceSlot then return end
if type(Hands.cooldownFraction) == "function" then
local ok, frac = pcall(Hands.cooldownFraction, "wind_charge")
if ok and type(frac) == "number" and frac > 0.05 then return end
end
if not windSetupTarget(state, tonumber(K.windSetupRange) or 6) then return end
local restoreSlot = Hands.inv.selected
if K.maceSwitch == false then restoreSlot = maceSlot end
windSetupJob = {phase = "select", windSlot = windSlot, prevSlot = Hands.inv.selected, restoreSlot = restoreSlot, at = tick}
if K.extraActive then K.extraActive.wind = true end
if Hands.inv.selected ~= windSlot then
if not u116_queue.select then u116_queue.select = windSlot end
windSetupJob.at = tick + 1
end
end

table.insert(Controller.beforeTick, 1, K.guard("Auto Wind Charge Setup", onWindSetupTick))
Log("INFO", "feature registered: Auto Wind Charge Setup")
end

do
K.blockOn = K.blockOn == true
K.blockRange = math.clamp(tonumber(K.blockRange) or 3.5, 2, 5)
K.blockHoldTicks = math.clamp(math.floor(tonumber(K.blockHoldTicks) or 5), 2, 12)
K.blockCooldownUntil = tonumber(K.blockCooldownUntil) or 0
local blockJob = nil

local function isShieldItem(it)
local ok, def = pcall(Items.def, it)
if ok and type(def) == "table" and def.kind == "shield" then return true end
return type(it) == "table" and it.id == "shield"
end

local function restoreBlockSlot(job)
if not job or not job.prevSlot then return end
if Hands.inv.selected == job.prevSlot then return end
if K.isMobile then
if type(Hands.select) == "function" then pcall(Hands.select, job.prevSlot) end
elseif u116_queue and not u116_queue.select then
u116_queue.select = job.prevSlot
end
end

local function finishBlock(restore)
if Hands.using and Hands.using.kind == "shield" then pcall(Hands.stopUsing, false) end
if restore and blockJob then restoreBlockSlot(blockJob) end
blockJob = nil
if K.extraActive then K.extraActive.block = nil end
end

if K.extraCancel then
K.extraCancel.block = function() if blockJob then finishBlock(true) end end
end

local function pickBlockThreat(eye, range)
local okTargets, targets = pcall(World.targets)
if not okTargets or type(targets) ~= "table" then return nil end
local best, bestDist = nil, range + 1
for _, t in ipairs(targets) do
local m = t.model
if m and t.feet and not K.isOwnerModel(m) then
local alive = m:GetAttribute("Alive")
local hp = m:GetAttribute("Health")
local okHp = true
if type(hp) == "number" then okHp = hp > 0 else
local hum = m:FindFirstChildOfClass("Humanoid")
okHp = hum == nil or hum.Health > 0
end
if alive ~= false and okHp then
local center = t.feet + Vector3.new(0, (tonumber(t.height) or 1.8) * 0.5, 0)
local delta = center - eye
local dist = delta.Magnitude
if dist > 0.05 and dist <= range then
local dir = delta / dist
local wall = World.blockRay(eye, dir, dist, {"Solid"})
if not wall or wall.dist >= dist - 0.2 then
local facing = Controller.look():Dot(dir)
if dist < bestDist and facing > -0.35 then best, bestDist = t, dist end
end
end
end
end
end
return best
end

local function blockWeaponSlot(skipSlot)
for _, kind in ipairs({"sword", "axe", "mace", "spear", "trident"}) do
local slot = findHotbarSlot(function(it)
if not it then return false end
local ok, def = pcall(Items.def, it)
return ok and type(def) == "table" and def.kind == kind
end)
if slot and slot ~= skipSlot then return slot end
end
return nil
end

local function onBlockTick(state)
local job = blockJob
local tick = Controller.tickCount
if job then
if not K.blockOn or not state or not isAlive() or not u116_queue then finishBlock(true) return end
if job.phase == "select" then
if tick < job.at then return end
if Hands.inv.selected ~= job.shieldSlot then
if not u116_queue.select then u116_queue.select = job.shieldSlot end
job.at = tick + 1
return
end
if u116_queue.select then return end
if Hands.using then finishBlock(true) return end
u116_queue.uses = (u116_queue.uses or 0) + 1
job.phase = "blocking"
job.startedAt = tick
job.holdUntil = tick + math.max(2, K.blockHoldTicks or 5) + 1
return
elseif job.phase == "blocking" then
local using = Hands.using
if not using then
if tick - job.startedAt > 3 then finishBlock(true) end
return
end
if using.kind ~= "shield" then finishBlock(true) return end
if tick >= job.holdUntil then
pcall(Hands.stopUsing, false)
job.phase = "hit"
job.at = tick + 1
end
return
elseif job.phase == "hit" then
if tick < job.at then return end
if not job.prevSlot or job.prevSlot == job.shieldSlot then
finishBlock(true)
return
end
if Hands.inv.selected ~= job.prevSlot then
if not u116_queue.select then u116_queue.select = job.prevSlot end
job.at = tick + 1
return
end
if u116_queue.select then return end
local eye = Controller.eye()
local target = job.target
local alive = target and target.model and target.model.Parent ~= nil
if alive then
if target.model:GetAttribute("Alive") == false then alive = false end
local hp = target.model:GetAttribute("Health")
if type(hp) == "number" and hp <= 0 then alive = false end
end
if alive and eye then
local center = target.feet + Vector3.new(0, (tonumber(target.height) or 1.8) * 0.5, 0)
local dist = (center - eye).Magnitude
if dist <= (tonumber(K.blockRange) or 3.5) + 2 then
local dir, yaw, pitch = K.getTargetAim(eye, target)
if dir then
if type(yaw) ~= "number" then yaw = math.atan2(-dir.X, -dir.Z) end
if type(pitch) ~= "number" then pitch = math.asin(math.clamp(dir.Y, -0.999, 0.999)) end
local jYaw, jPitch = K.aimJitterAngles(yaw, pitch)
silentLook(jYaw, jPitch)
u116_queue.attacks = (u116_queue.attacks or 0) + 1
if K.forceTarget then K.forceTarget(target) end
end
end
end
blockJob = nil
if K.extraActive then K.extraActive.block = nil end
K.blockCooldownUntil = tick + 10
return
end
end
if not K.blockOn or not state or not isAlive() or not u116_queue then return end
if tick < (K.blockCooldownUntil or 0) then return end
if Hands.using or K.pendingRestore or K.auraStunActive then return end
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() then return end
if K.extraBusy and K.extraBusy() then return end
local eye = Controller.eye()
if not eye then return end
local range = tonumber(K.blockRange) or 3.5
local target = pickBlockThreat(eye, range)
if not target then return end
local shieldSlot = findHotbarSlot(isShieldItem)
if not shieldSlot then return end
local prevSlot = Hands.inv.selected
if prevSlot == shieldSlot then
local weapon = blockWeaponSlot(shieldSlot)
if weapon then prevSlot = weapon end
end
blockJob = {phase = "select", target = target, prevSlot = prevSlot, shieldSlot = shieldSlot, at = tick}
if K.extraActive then K.extraActive.block = true end
if Hands.inv.selected ~= shieldSlot then
if not u116_queue.select then u116_queue.select = shieldSlot end
blockJob.at = tick + 1
end
end

table.insert(Controller.beforeTick, 1, K.guard("Auto Block Hit", onBlockTick))
Log("INFO", "feature registered: Auto Block Hit")
end

do
K.autoThrowOn = K.autoThrowOn == true
K.throwItem = K.throwItem or "Ender Pearl"
K.throwRange = math.clamp(tonumber(K.throwRange) or 20, 4, 40)
K.throwFov = math.clamp(tonumber(K.throwFov) or 45, 10, 180)
K.throwCooldownUntil = tonumber(K.throwCooldownUntil) or 0
local throwJob = nil

local THROW_SPECS = {
["Ender Pearl"] = {id = "ender_pearl", kind = "pearl", speed = 1.5, drag = 0.99, g = 0.03, cooldown = 24, hold = 0, maxSteps = 55},
["Trident"] = {id = "trident", kind = "trident", speed = 2.2, drag = 0.99, g = 0.05, cooldown = 16, hold = 2, maxSteps = 45},
["Throwing Disc"] = {kind = "disc", speed = 1.6, drag = 0.99, g = 0.03, cooldown = 14, hold = 0, maxSteps = 45},
}

local function throwSpec()
return THROW_SPECS[K.throwItem] or THROW_SPECS["Ender Pearl"]
end

local function isThrowItem(it, spec)
if type(it) ~= "table" then return false end
if spec.kind == "pearl" then return it.id == "ender_pearl" end
if spec.kind == "trident" then return it.id == "trident" end
local ok, def = pcall(Items.def, it)
return (ok and type(def) == "table" and def.kind == "disc") or (type(it.id) == "string" and it.id:match("_throwing_disc$") ~= nil)
end

local function finishThrow(restore)
if Hands.using and Hands.using.kind == "trident" then pcall(Hands.stopUsing, false) end
local job = throwJob
if restore and job and job.prevSlot and job.prevSlot ~= job.slot and Hands.inv.selected ~= job.prevSlot then
if K.isMobile then
if type(Hands.select) == "function" then pcall(Hands.select, job.prevSlot) end
elseif u116_queue and not u116_queue.select then
u116_queue.select = job.prevSlot
end
end
throwJob = nil
if K.extraActive then K.extraActive.throw = nil end
end

if K.extraCancel then
K.extraCancel.throw = function() if throwJob then finishThrow(true) end end
end

local function pickThrowTarget(eye, look, range, fovDeg)
local okTargets, targets = pcall(World.targets)
if not okTargets or type(targets) ~= "table" then return nil end
local best, bestScore = nil, math.huge
for _, t in ipairs(targets) do
local m = t.model
if m and t.feet and not K.isOwnerModel(m) then
local alive = m:GetAttribute("Alive")
local hp = m:GetAttribute("Health")
local okHp = true
if type(hp) == "number" then okHp = hp > 0 else
local hum = m:FindFirstChildOfClass("Humanoid")
okHp = hum == nil or hum.Health > 0
end
if alive ~= false and okHp then
local center = t.feet + Vector3.new(0, (tonumber(t.height) or 1.8) * 0.55, 0)
local delta = center - eye
local dist = delta.Magnitude
if dist > 0.5 and dist <= range then
local angle = math.deg(math.acos(math.clamp(look:Dot(delta.Unit), -1, 1)))
if angle <= fovDeg then
local score = angle + dist * 0.05
if score < bestScore then best, bestScore = t, score end
end
end
end
end
end
return best
end

local function throw_dir(yaw, pitch)
local c = math.cos(pitch)
return Vector3.new(-math.sin(yaw) * c, math.sin(pitch), -math.cos(yaw) * c)
end

local function solveThrow(eye, aimPoint, baseVel, spec)
local dx, dz = aimPoint.X - eye.X, aimPoint.Z - eye.Z
local yaw = math.atan2(-dx, -dz)
local bestPitch, bestMiss = 0, math.huge
for deg = -55, 85, 2 do
local pitch = math.rad(deg)
local dir = throw_dir(yaw, pitch)
local pos = eye
local vel = dir * spec.speed + baseVel
local miss = math.huge
for _ = 1, spec.maxSteps do
pos = pos + vel
vel = Vector3.new(vel.X * spec.drag, vel.Y * spec.drag - spec.g, vel.Z * spec.drag)
local d = (pos - aimPoint).Magnitude
if d < miss then miss = d end
if pos.Y < aimPoint.Y - 6 and vel.Y < 0 then break end
end
if miss < bestMiss then bestMiss, bestPitch = miss, pitch end
end
return yaw, bestPitch, bestMiss
end

local function aimForThrow(job, state)
local eye = Controller.eye()
if not eye then return false end
local target = job.target
local center
if target and target.model and target.model.Parent ~= nil and target.feet then
local alive = target.model:GetAttribute("Alive")
local hp = target.model:GetAttribute("Health")
local okAlive = alive ~= false and not (type(hp) == "number" and hp <= 0)
if okAlive then
center = target.feet + Vector3.new(0, (tonumber(target.height) or 1.8) * 0.55, 0)
job.aimPoint = center
elseif job.aimPoint then
center = job.aimPoint
end
end
if not center then return false end
local vel = state.vel or Vector3.new(0, 0, 0)
local airborne = state.onGround ~= true
local baseVel = Vector3.new(vel.X, airborne and vel.Y or 0, vel.Z)
local yaw, pitch = solveThrow(eye, center, baseVel, job.spec)
job.yaw, job.pitch = yaw, pitch
silentLook(yaw, pitch)
return true
end

local function onAutoThrowTick(state)
local job = throwJob
local tick = Controller.tickCount
if job then
if not K.autoThrowOn or not state or not isAlive() or not u116_queue then finishThrow(true) return end
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or K.auraStunActive or K.pendingRestore then finishThrow(true) return end
if job.phase == "select" then
if tick < job.at then return end
if Hands.inv.selected ~= job.slot then
if Hands.using then finishThrow(true) return end
if not u116_queue.select then u116_queue.select = job.slot end
job.at = tick + 1
return
end
if u116_queue.select then return end
if Hands.using then finishThrow(true) return end
if not aimForThrow(job, state) then finishThrow(true) return end
if job.spec.kind == "trident" then
u116_queue.uses = (u116_queue.uses or 0) + 1
job.phase = "charging"
job.startedAt = tick
return
end
if type(Hands.cooldownFraction) == "function" and job.spec.id then
local ok, frac = pcall(Hands.cooldownFraction, job.spec.id)
if ok and type(frac) == "number" and frac > 0.02 then finishThrow(true) return end
end
u116_queue.uses = (u116_queue.uses or 0) + 1
K.throwCooldownUntil = tick + job.spec.cooldown
job.phase = "restore"
job.at = tick + 2
return
elseif job.phase == "charging" then
local using = Hands.using
if not using then
if tick - job.startedAt > 3 then finishThrow(true) end
return
end
if using.kind ~= "trident" then finishThrow(true) return end
aimForThrow(job, state)
if tick - job.startedAt >= math.max(1, job.spec.hold or 2) then
pcall(Hands.stopUsing, false)
K.throwCooldownUntil = tick + job.spec.cooldown
job.phase = "restore"
job.at = tick + 2
end
return
elseif job.phase == "restore" then
if tick < job.at then return end
if job.prevSlot and Hands.inv.selected ~= job.prevSlot and not u116_queue.select then
u116_queue.select = job.prevSlot
end
throwJob = nil
if K.extraActive then K.extraActive.throw = nil end
return
end
end
if not K.autoThrowOn or not state or not isAlive() or not u116_queue then return end
if tick < (K.throwCooldownUntil or 0) then return end
if Hands.using or K.pendingRestore or K.auraStunActive then return end
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() then return end
if K.extraBusy and K.extraBusy() then return end
local spec = throwSpec()
local throwSlot = findHotbarSlot(function(it) return isThrowItem(it, spec) end)
if not throwSlot then return end
if type(Hands.cooldownFraction) == "function" and spec.id then
local ok, frac = pcall(Hands.cooldownFraction, spec.id)
if ok and type(frac) == "number" and frac > 0.05 then return end
end
local eye = Controller.eye()
if not eye then return end
local target = pickThrowTarget(eye, Controller.look(), tonumber(K.throwRange) or 20, tonumber(K.throwFov) or 45)
if not target then return end
throwJob = {phase = "select", spec = spec, slot = throwSlot, prevSlot = (Hands.inv.selected ~= throwSlot) and Hands.inv.selected or nil, target = target, at = tick}
if K.extraActive then K.extraActive.throw = true end
if Hands.inv.selected ~= throwSlot then
if not u116_queue.select then u116_queue.select = throwSlot end
throwJob.at = tick + 1
end
end

table.insert(Controller.beforeTick, 1, K.guard("Auto Throw", onAutoThrowTick))
Log("INFO", "feature registered: Auto Throw")
end

do
K.tridentMaceOn = K.tridentMaceOn == true
K.tridentMaceRange = math.clamp(tonumber(K.tridentMaceRange) or 12, 4, 30)
K.tridentMaceCooldownUntil = tonumber(K.tridentMaceCooldownUntil) or 0
local tmaceJob = nil

local function isTridentItem(it)
if type(it) ~= "table" then return false end
if it.id == "trident" then return true end
local ok, def = pcall(Items.def, it)
return ok and type(def) == "table" and def.kind == "trident"
end

local function tmaceMobileSelect()
return K.isMobile and type(Hands.select) == "function"
end

local function tmaceCanRun()
return u116_queue ~= nil or tmaceMobileSelect()
end

local function tmaceRequestSelect(slot)
if tmaceMobileSelect() then
if Hands.inv.selected ~= slot then pcall(Hands.select, slot) end
return true
end
if u116_queue then
if not u116_queue.select then u116_queue.select = slot end
return true
end
return false
end

local function tmaceSelectBusy()
return u116_queue ~= nil and u116_queue.select ~= nil
end

local function tmaceMaceSlot(fall)
local slot = nil
if K.maceSwitch and K.getBestMaceSlot then slot = K.getBestMaceSlot(tonumber(fall) or 0) end
if not slot then
for i = 1, 9 do
local it = hotbarAt(i)
if type(it) == "table" and it.id == "mace" then slot = i break end
end
end
return slot
end

local function finishTmace(restore)
local job = tmaceJob
if job and job.mobileUse then
pcall(virtualSet, "use", false)
job.mobileUse = false
end
if Hands.using and Hands.using.kind == "trident" then pcall(Hands.stopUsing, false) end
if restore and job and job.prevSlot and Hands.inv.selected ~= job.prevSlot then
if tmaceMobileSelect() then
pcall(Hands.select, job.prevSlot)
elseif u116_queue and not u116_queue.select then
u116_queue.select = job.prevSlot
end
end
tmaceJob = nil
if K.extraActive then K.extraActive.tmace = nil end
end

if K.extraCancel then
K.extraCancel.tmace = function() if tmaceJob then finishTmace(true) end end
end

local function tmaceThrowDir(yaw, pitch)
local c = math.cos(pitch)
return Vector3.new(-math.sin(yaw) * c, math.sin(pitch), -math.cos(yaw) * c)
end

local function solveTmaceThrow(eye, aimPoint, baseVel)
local dx, dz = aimPoint.X - eye.X, aimPoint.Z - eye.Z
local yaw = math.atan2(-dx, -dz)
local bestPitch, bestMiss = 0, math.huge
for deg = -55, 85, 2 do
local pitch = math.rad(deg)
local dir = tmaceThrowDir(yaw, pitch)
local pos = eye
local vel = dir * 2.2 + baseVel
local miss = math.huge
for _ = 1, 45 do
pos = pos + vel
vel = Vector3.new(vel.X * 0.99, vel.Y * 0.99 - 0.05, vel.Z * 0.99)
local d = (pos - aimPoint).Magnitude
if d < miss then miss = d end
if pos.Y < aimPoint.Y - 6 and vel.Y < 0 then break end
end
if miss < bestMiss then bestMiss, bestPitch = miss, pitch end
end
return yaw, bestPitch
end

local function tmaceTargetPos(t)
if not (t and t.model and t.model.Parent ~= nil and t.feet) then return nil end
local alive = t.model:GetAttribute("Alive")
local hp = t.model:GetAttribute("Health")
if alive == false or (type(hp) == "number" and hp <= 0) then return nil end
if type(hp) ~= "number" then
local okHum, hum = pcall(function() return t.model:FindFirstChildOfClass("Humanoid") end)
if okHum and hum and hum.Health <= 0 then return nil end
end
return t.feet + Vector3.new(0, (tonumber(t.height) or 1.8) * 0.55, 0)
end

local function pickTmaceTarget(eye, look, range)
local okTargets, targets = pcall(World.targets)
if not okTargets or type(targets) ~= "table" then return nil end
local best, bestScore = nil, math.huge
for _, t in ipairs(targets) do
local m = t.model
if m and t.feet and not K.isOwnerModel(m) then
local center = tmaceTargetPos(t)
if center then
local delta = center - eye
local dist = delta.Magnitude
if dist > 0.5 and dist <= range then
local dirUnit = delta / dist
local angle = math.deg(math.acos(math.clamp(look:Dot(dirUnit), -1, 1)))
if angle <= 60 then
local hit = World.rayBox(eye, dirUnit, t.feet, t.height, 0, t.width)
if hit and hit <= range then
local wall = World.blockRay(eye, dirUnit, hit, {"Solid"})
if not wall or wall.dist >= hit - 0.05 then
local score = angle + dist * 0.5
if score < bestScore then best, bestScore = t, score end
end
end
end
end
end
end
end
return best
end

local function tmaceAimTrident(job, state)
local eye = Controller.eye()
local center = tmaceTargetPos(job.target)
if not (eye and center) then return false end
local vel = state.vel or Vector3.new(0, 0, 0)
local airborne = state.onGround ~= true
local baseVel = Vector3.new(vel.X, airborne and vel.Y or 0, vel.Z)
local yaw, pitch = solveTmaceThrow(eye, center, baseVel)
silentLook(yaw, pitch)
return true
end

local function tmaceMaceReach()
return math.clamp((tonumber(K.MACE_REACH) or 4.9) - 0.4, 3, 6)
end

local function onTridentMaceTick(state)
local job = tmaceJob
local tick = Controller.tickCount
if job then
if not K.tridentMaceOn or not state or not isAlive() or not tmaceCanRun() then finishTmace(true) return end
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() or K.auraStunActive or K.pendingRestore or (K.extraBusy and K.extraBusy("tmace")) then finishTmace(true) return end
if tick > job.expires then finishTmace(true) return end
if job.phase == "tridentSelect" then
if tick < job.at then return end
if Hands.inv.selected ~= job.tridentSlot then
if Hands.using then finishTmace(true) return end
if not isTridentItem(hotbarAt(job.tridentSlot)) then finishTmace(true) return end
tmaceRequestSelect(job.tridentSlot)
job.at = tick + 1
return
end
if tmaceSelectBusy() then return end
if Hands.using then finishTmace(true) return end
if not tmaceAimTrident(job, state) then finishTmace(true) return end
if u116_queue then
u116_queue.uses = (u116_queue.uses or 0) + 1
else
if not virtualSet("use", true) then finishTmace(true) return end
job.mobileUse = true
end
job.phase = "charging"
job.startedAt = tick
job.expires = tick + 80
return
elseif job.phase == "charging" then
local using = Hands.using
if not using then
if tick - job.startedAt > 4 then
finishTmace(true)
K.tridentMaceCooldownUntil = tick + 20
end
return
end
if using.kind ~= "trident" then finishTmace(true) return end
tmaceAimTrident(job, state)
if tick - job.startedAt >= 2 then
if job.mobileUse then
pcall(virtualSet, "use", false)
job.mobileUse = false
end
pcall(Hands.stopUsing, false)
local maceSlot = tmaceMaceSlot(state.fallDistance)
if not maceSlot then
finishTmace(true)
K.tridentMaceCooldownUntil = tick + 20
return
end
job.maceSlot = maceSlot
job.maceAt = tick + 1
job.phase = "maceSelect"
end
return
elseif job.phase == "maceSelect" then
if Hands.using then
if Hands.using.kind == "trident" then pcall(Hands.stopUsing, false) end
return
end
if tick < job.maceAt then return end
if Hands.inv.selected ~= job.maceSlot then
tmaceRequestSelect(job.maceSlot)
job.maceAt = tick + 1
return
end
if tmaceSelectBusy() then return end
job.phase = "mace"
job.maceAt = tick
return
elseif job.phase == "mace" then
if tick < job.maceAt then return end
local eye = Controller.eye()
local t = job.target
if not (eye and t and t.model and t.model.Parent ~= nil) then finishTmace(true) return end
local center = tmaceTargetPos(t)
if not center then finishTmace(true) return end
if (center - eye).Magnitude > tmaceMaceReach() then return end
local dir, yaw, pitch = K.getTargetAim(eye, t)
if not dir then finishTmace(true) return end
if type(yaw) ~= "number" then yaw = math.atan2(-dir.X, -dir.Z) end
if type(pitch) ~= "number" then pitch = math.asin(math.clamp(dir.Y, -0.999, 0.999)) end
local jYaw, jPitch = K.aimJitterAngles(yaw, pitch)
silentLook(jYaw, jPitch)
if K.isMobile then
virtualTap("attack")
else
u116_queue.attacks = (u116_queue.attacks or 0) + 1
if K.forceTarget then K.forceTarget(t) end
end
job.phase = "restore"
job.at = tick + 2
return
elseif job.phase == "restore" then
if tick < job.at then return end
K.tridentMaceCooldownUntil = tick + 16
finishTmace(true)
return
end
end
if not K.tridentMaceOn or not state or not isAlive() or not tmaceCanRun() then return end
if tick < (K.tridentMaceCooldownUntil or 0) then return end
if Hands.using or K.pendingRestore or K.auraStunActive then return end
if xbowJob or shieldJob or gapJob or clutchJob or webJob or maceJob or pearlJob or K.sideJob() then return end
if K.extraBusy and K.extraBusy() then return end
if state.gliding then return end
if type(Hands.cooldownFraction) == "function" then
local ok, frac = pcall(Hands.cooldownFraction, "trident")
if ok and type(frac) == "number" and frac > 0.05 then return end
end
local tridentSlot = findHotbarSlot(isTridentItem)
if not tridentSlot then return end
if not tmaceMaceSlot(state.fallDistance) then return end
local eye = Controller.eye()
if not eye then return end
local target = pickTmaceTarget(eye, Controller.look(), tonumber(K.tridentMaceRange) or 12)
if not target then return end
tmaceJob = {phase = "tridentSelect", tridentSlot = tridentSlot, prevSlot = Hands.inv.selected, target = target, at = tick, expires = tick + 80}
if K.extraActive then K.extraActive.tmace = true end
if Hands.inv.selected ~= tridentSlot then
tmaceRequestSelect(tridentSlot)
tmaceJob.at = tick + 1
end
end

table.insert(Controller.beforeTick, 1, K.guard("Trident Mace", onTridentMaceTick))
Log("INFO", "feature registered: Trident Mace")
end

local function copyText(text, label)
text = tostring(text or "")
if type(setclipboard) == "function" then
local ok = pcall(setclipboard, text)
notify("Testing", ok and (label .. " copied to clipboard") or "Clipboard copy failed")
else
notify("Testing", "Clipboard is not available in this executor")
end
end

function K.testDiagnostics()
local lines = {}
local executor = "unknown"
pcall(function()
if type(identifyexecutor) == "function" then
local a, b = identifyexecutor()
executor = tostring(a) .. (b and (" " .. tostring(b)) or "")
end
end)
table.insert(lines, "== Cysense Diagnostics ==")
table.insert(lines, "time=" .. os.date("%Y-%m-%d %H:%M:%S") .. " clock=" .. string.format("%.2f", os.clock()))
table.insert(lines, "executor=" .. executor)
table.insert(lines, "place=" .. tostring(game.PlaceId) .. " job=" .. tostring(game.JobId))
table.insert(lines, "ownerUsers=" .. "unanchoredchaos, idif_soldler, compyshiro")
local owner = nil
for _, plr in ipairs(Players:GetPlayers()) do
if IsOwnerPlayer(plr) then owner = plr end
end
table.insert(lines, "ownerPresent=" .. tostring(owner ~= nil) .. " iAmOwner=" .. tostring(K.iAmOwner == true))
table.insert(lines, "alive=" .. tostring(isAlive()))
table.insert(lines, "hitboxOn=" .. tostring(K.hitboxOn == true) .. " reachOn=" .. tostring(K.reachOn == true) .. " reachRange=" .. tostring(K.reachRange))
table.insert(lines, "killAura=" .. tostring(K.killAuraOn == true) .. " triggerBot=" .. tostring(K.triggerBotOn == true) .. " lastSwing=" .. string.format("%.2f", lastAuraSwing))
for _, label in ipairs({"Net", "Controller", "Hands", "World", "Input", "Items", "Config", "queue"}) do
table.insert(lines, "module " .. label .. "=" .. tostring(K.resolvedBy[label] or "MISSING"))
end
table.insert(lines, "netWrap=" .. tostring(K.netWrap ~= nil) .. " ownerGuard=" .. tostring(K.ownerGuardOriginal ~= nil) .. " stripFlag=" .. tostring(K.stripForeignFlag == true))
local state = Controller and Controller.state
table.insert(lines, "tick=" .. tostring(Controller and Controller.tickCount))
table.insert(lines, "state=" .. (state and describe(state) or "nil"))
table.insert(lines, "hands=" .. describe({selected = Hands.inv and Hands.inv.selected, using = Hands.using, offhand = Hands.inv and Hands.inv.offhand}))
local text = table.concat(lines, "\n")
Log("INFO", "diagnostics:\n" .. text)
copyText(text, "Diagnostics")
end

function K.testPlayerList()
local lines = {"== Players (" .. #Players:GetPlayers() .. ") =="}
local myPos = nil
if Controller and Controller.state and Controller.state.pos and BLOCK then
myPos = Controller.state.pos * BLOCK
end
for _, plr in ipairs(Players:GetPlayers()) do
local parts = {plr.Name, "display=" .. tostring(plr.DisplayName), "owner=" .. tostring(IsOwnerPlayer(plr))}
local char = plr.Character
if char then
local hum = char:FindFirstChildOfClass("Humanoid")
local hrp = char:FindFirstChild("HumanoidRootPart")
if hum then table.insert(parts, "hp=" .. string.format("%.1f/%d", hum.Health, hum.MaxHealth)) end
if hrp and myPos then table.insert(parts, "dist=" .. string.format("%.1f", (hrp.Position - myPos).Magnitude)) end
parts[#parts + 1] = "alive=" .. tostring(char:GetAttribute("Alive"))
for _, attr in ipairs({"Mode", "Roster", "EntityId"}) do
local val = char:GetAttribute(attr)
if val ~= nil then parts[#parts + 1] = attr .. "=" .. tostring(val) end
end
end
table.insert(lines, table.concat(parts, " | "))
end
local text = table.concat(lines, "\n")
Log("INFO", text)
copyText(text, "Player list")
end

function K.testStateQueue()
local lines = {"== State & Queue =="}
table.insert(lines, "tick=" .. tostring(Controller and Controller.tickCount))
table.insert(lines, "state=" .. describe(Controller and Controller.state))
table.insert(lines, "queue=" .. describe(u116_queue))
table.insert(lines, "selected=" .. tostring(Hands.inv and Hands.inv.selected) .. " using=" .. tostring(Hands.using))
table.insert(lines, "pendingRestore=" .. describe(K.pendingRestore))
table.insert(lines, "maceMinFall=" .. tostring(K.maceMinFall) .. " maceCooldown=" .. tostring(K.maceCooldown) .. " maceMode=" .. tostring(K.maceTargetMode))
table.insert(lines, "timers lastSmashTick=" .. tostring(K.lastSmashTick) .. " lastAuraSwing=" .. string.format("%.2f", lastAuraSwing) .. " triggerId=" .. tostring(triggerId))
local text = table.concat(lines, "\n")
Log("INFO", text)
copyText(text, "State & queue")
end

function K.testDumpTargets()
local lines = {"== World.targets =="}
if type(World.targets) == "function" then
local myPos = (Controller and Controller.state and Controller.state.pos and BLOCK) and (Controller.state.pos * BLOCK) or nil
for i, t in ipairs(World.targets()) do
local name = t.model and t.model.Name or "?"
local hp = nil
if t.model then
local hum = t.model:FindFirstChildOfClass("Humanoid")
hp = hum and hum.Health or t.model:GetAttribute("Health")
end
local distTxt = "?"
if myPos and t.feet then distTxt = string.format("%.2f", (t.feet - myPos).Magnitude) end
table.insert(lines, string.format("#%d name=%s id=%s dist=%s hp=%s width=%s height=%s owner=%s",
i, tostring(name), tostring(t.id), distTxt, tostring(hp), tostring(t.width), tostring(t.height), tostring(t.model and K.isOwnerModel(t.model))))
end
else
table.insert(lines, "World.targets is not available")
end
local text = table.concat(lines, "\n")
Log("INFO", text)
copyText(text, "World targets")
end

function K.testRemotes()
local lines = {"== GameShared.Remotes =="}
local ok, remotes = pcall(function()
return ReplicatedStorage:WaitForChild("GameShared", 2):WaitForChild("Remotes", 2)
end)
if ok and remotes then
for _, inst in ipairs(remotes:GetDescendants()) do
table.insert(lines, inst:GetFullName() .. " [" .. inst.ClassName .. "]")
end
else
table.insert(lines, "Remotes folder not found")
end
local text = table.concat(lines, "\n")
Log("INFO", text)
copyText(text, "Remote list")
end

function K.testAttributes()
local lines = {"== Local Attributes =="}
local function dump(label, inst)
if not inst then return end
local ok, attrs = pcall(function() return inst:GetAttributes() end)
if ok and type(attrs) == "table" then
for name, val in pairs(attrs) do
table.insert(lines, label .. "." .. tostring(name) .. " = " .. describe(val))
end
end
end
dump("LocalPlayer", LP)
dump("Character", LP.Character)
dump("Workspace", workspace)
local text = table.concat(lines, "\n")
Log("INFO", text)
copyText(text, "Attributes")
end

function K.testBenchmark()
notify("Testing", "Benchmarking FPS for 2 seconds...")
task.spawn(function()
local frames, worst, lastFrame = 0, 0, os.clock()
local started = lastFrame
local conn
conn = RunService.RenderStepped:Connect(function()
local now = os.clock()
local dt = now - lastFrame
if dt > worst then worst = dt end
lastFrame = now
frames = frames + 1
end)
task.wait(2)
local elapsed = os.clock() - started
if conn then pcall(function() conn:Disconnect() end) end
local avg = frames / math.max(elapsed, 0.001)
local text = string.format("frames=%d elapsed=%.2fs avgFPS=%.1f worstFrame=%.1fms lowestFPS~%.1f",
frames, elapsed, avg, worst * 1000, worst > 0 and (1 / worst) or 0)
Log("INFO", "benchmark: " .. text)
notify("Testing", text)
end)
end

-- ============================================================
-- MODULE: PANIC & CLEANUP
-- ============================================================

function K.panicStop()
K.killAuraOn = false
K.triggerBotOn = false
K.aimAssistOn = false
K.maceOn = false
K.autoPotionOn = false
K.autoSpearOn = false
K.autoWindOn = false
K.blockOn = false
K.autoThrowOn = false
K.tridentMaceOn = false
K.shieldOn = false
if K.extraStopAll then pcall(K.extraStopAll) end
if K.elyStop then pcall(K.elyStop) end
if u116_queue then
u116_queue.attacks = 0
u116_queue.uses = 0
if K.pendingRestore and K.pendingRestore.slot and Hands.inv.selected ~= K.pendingRestore.slot then
u116_queue.select = K.pendingRestore.slot
end
K.pendingRestore = nil
end
if K.hitboxApply then pcall(K.hitboxApply, false) end
if K.reachOn ~= nil then
K.reachOn = false
pcall(K.applyReach)
end
if K.newVisualsCleanup then pcall(K.newVisualsCleanup) end
onPostTick()
notify("Panic", "Automations stopped and hooks restored")
Log("WARN", "panic stop executed")
end

if K.antiKick then K.setAntiKick(true) end
Log("INFO", "extended combat, bypass and testing modules loaded")

-- ============================================================
-- 13  EXPLOIT MODULES
-- ============================================================

do
K.autoSprintOn = K.autoSprintOn == true
K.speedOn = K.speedOn == true
K.speedMult = tonumber(K.speedMult) or 2
K.highJumpOn = K.highJumpOn == true
K.autoJumpOn = K.autoJumpOn == true
K.flyOn = K.flyOn == true
K.airBoostOn = K.airBoostOn == true
K.webEscapeOn = K.webEscapeOn == true
K.fastFallOn = K.fastFallOn == true
K.exploitTargetMode = K.exploitTargetMode == "Nearest" and "Nearest" or "Crosshair"
K.antiFallOn = K.antiFallOn == true
K.exploitSavedPos = K.exploitSavedPos or nil

local function horizontalBonus(state, bonus)
local v = state.vel
local hx, hz = v.X, v.Z
local mag = math.sqrt(hx * hx + hz * hz)
if mag <= 0.01 then return end
state.vel = Vector3.new(v.X + (hx / mag) * bonus, v.Y, v.Z + (hz / mag) * bonus)
end

local function onExploitMovementTick(state)
if not state or not isAlive() then return end
local mult = math.clamp(tonumber(K.speedMult) or 2, 1.1, 5)
if K.autoSprintOn and not state.sneaking and not state.gliding and not state.inWater then
state.sprinting = true
end
if K.speedOn and state.onGround and not state.inWater then
horizontalBonus(state, 0.08 * (mult - 1))
end
if K.airBoostOn and not state.onGround and not state.gliding and not state.inWater then
horizontalBonus(state, 0.02 * (mult - 1))
end
if K.highJumpOn and state.jumped and state.vel.Y > 0.05 then
state.vel = Vector3.new(state.vel.X, state.vel.Y + 0.26, state.vel.Z)
end
if K.autoJumpOn and state.onGround and not state.sneaking and not state.gliding and not state.inWater then
local v = state.vel
if v.X * v.X + v.Z * v.Z > 0.0025 then
state.vel = Vector3.new(v.X, math.max(v.Y, 0.42), v.Z)
end
end
if K.webEscapeOn and (state.inWeb or state.inLava) then
state.gliding = false
state.vel = Vector3.new(state.vel.X, math.max(state.vel.Y, 0.55), state.vel.Z)
end
if K.fastFallOn and not state.onGround and not state.gliding and not state.inWater and state.vel.Y < -0.05 then
state.vel = Vector3.new(state.vel.X, state.vel.Y - 0.12, state.vel.Z)
end
if K.flyOn then
local up, down = false, false
pcall(function()
if type(Input.isDown) == "function" then
up = Input.isDown("jump") == true
down = Input.isDown("sneak") == true
end
end)
local vy = up and 0.16 or (down and -0.12 or 0)
state.gliding = false
state.vel = Vector3.new(state.vel.X, vy, state.vel.Z)
end
end
table.insert(Controller.beforeTick, K.guard("Exploit Movement", onExploitMovementTick))

local function exploitTarget()
local eye = Controller.eye()
if not eye then return nil end
local look = Controller.look()
local mode = K.exploitTargetMode or "Crosshair"
local best, bestScore = nil, math.huge
for _, t in ipairs(World.targets()) do
if t.model and t.feet and not K.isOwnerModel(t.model) then
local alive = t.model:GetAttribute("Alive")
local hp = t.model:GetAttribute("Health")
if alive ~= false and (type(hp) ~= "number" or hp > 0) then
local center = t.feet + Vector3.new(0, (tonumber(t.height) or 1.8) * 0.5, 0)
local delta = center - eye
local dist = delta.Magnitude
if dist > 0.01 and dist <= 800 then
local score = dist
local allowed = true
if mode == "Crosshair" then
local dir = delta / dist
score = math.acos(math.clamp(look:Dot(dir), -1, 1))
allowed = score <= math.rad(60)
end
if allowed and score < bestScore then
best, bestScore = t, score
end
end
end
end
end
return best
end

local function setExploitPos(state, dest)
state.pos = dest
state.prev = dest
state.vel = Vector3.new(0, 0, 0)
state.fallDistance = 0
state.gliding = false
state.onGround = false
end

function K.exploitTeleport()
local t = exploitTarget()
if not t then
notify("Exploits", "No player target found")
return
end
local state = Controller.state
if not state or not isAlive() then
notify("Exploits", "You are not alive")
return
end
local delta = state.pos - t.feet
local flat = Vector3.new(delta.X, 0, delta.Z)
flat = flat.Magnitude > 0.05 and flat.Unit or Vector3.new(1, 0, 0)
local dest = Vector3.new(t.feet.X + flat.X * 1.6, t.feet.Y, t.feet.Z + flat.Z * 1.6)
state.pos = dest
state.prev = dest
state.vel = Vector3.new(0, 0, 0)
state.fallDistance = 0
state.gliding = false
state.onGround = false
notify("Exploits", "Teleported to target")
end

function K.exploitSavePos()
local state = Controller.state
if not state or not isAlive() then
notify("Exploits", "You are not alive")
return
end
K.exploitSavedPos = state.pos
notify("Exploits", "Position saved")
end

function K.exploitReturnPos()
local state = Controller.state
if not state or not isAlive() then
notify("Exploits", "You are not alive")
return
end
if not K.exploitSavedPos then
notify("Exploits", "Save a position first")
return
end
setExploitPos(state, K.exploitSavedPos)
notify("Exploits", "Teleported to saved position")
end

function K.exploitTeleportUp()
local state = Controller.state
if not state or not isAlive() then
notify("Exploits", "You are not alive")
return
end
setExploitPos(state, state.pos + Vector3.new(0, 20, 0))
notify("Exploits", "Teleported up 20 blocks")
end

function K.exploitResetFall()
local state = Controller.state
if not state then return end
state.fallDistance = 0
notify("Exploits", "Fall distance reset")
end

ExploitsTab:Section({ Title = "Movement Exploits" })

ExploitsTab:Toggle({
Title = "Auto Sprint",
Desc = "Keeps sprinting whenever you are moving on the ground.",
Default = false,
Callback = function(val)
K.autoSprintOn = val and true or false
end,
})

ExploitsTab:Toggle({
Title = "Speed Boost",
Desc = "Adds extra ground velocity while moving.",
Default = false,
Callback = function(val)
K.speedOn = val and true or false
end,
})

ExploitsTab:Slider({
Title = "Speed Multiplier",
Desc = "How much faster you move with Speed Boost, Air Boost and Fly.",
Step = 0.1,
Value = {Min = 1.1, Max = 4.0, Default = 2.0},
Callback = function(val)
K.speedMult = math.clamp(tonumber(val) or 2, 1.1, 5)
end,
})

ExploitsTab:Toggle({
Title = "High Jump",
Desc = "Adds extra upward velocity to every jump.",
Default = false,
Callback = function(val)
K.highJumpOn = val and true or false
end,
})

ExploitsTab:Toggle({
Title = "Auto Jump",
Desc = "Bunny hops automatically while you are moving on the ground.",
Default = false,
Callback = function(val)
K.autoJumpOn = val and true or false
end,
})

ExploitsTab:Toggle({
Title = "Fly",
Desc = "Hold Space to rise, Shift to descend, release both to hover. Uses your normal WASD movement.",
Default = false,
Callback = function(val)
K.flyOn = val and true or false
end,
})

ExploitsTab:Toggle({
Title = "Air Boost",
Desc = "Adds horizontal speed while airborne. Works with Fly.",
Default = false,
Callback = function(val)
K.airBoostOn = val and true or false
end,
})

ExploitsTab:Toggle({
Title = "Web / Lava Escape",
Desc = "Pushes you upward while stuck in webs or lava.",
Default = false,
Callback = function(val)
K.webEscapeOn = val and true or false
end,
})

ExploitsTab:Toggle({
Title = "Fast Fall",
Desc = "Pulls you downward faster while airborne. Pair with Anti Fall Damage.",
Default = false,
Callback = function(val)
K.fastFallOn = val and true or false
end,
})

ExploitsTab:Section({ Title = "Teleport & Waypoints" })

ExploitsTab:Dropdown({
Title = "Target Mode",
Desc = "How Teleport To Target picks a player.",
Values = {"Crosshair", "Nearest"},
Value = "Crosshair",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.exploitTargetMode = option end
end,
})

ExploitsTab:Button({
Title = "Teleport To Target",
Desc = "Instantly moves you next to the target picked by Target Mode.",
Icon = "map-pin",
Callback = function()
K.exploitTeleport()
end,
})

ExploitsTab:Button({
Title = "Save Position",
Desc = "Stores your current position for Return To Saved Position.",
Icon = "bookmark",
Callback = function()
K.exploitSavePos()
end,
})

ExploitsTab:Button({
Title = "Return To Saved Position",
Desc = "Teleports you back to the last saved position.",
Icon = "undo-2",
Callback = function()
K.exploitReturnPos()
end,
})

ExploitsTab:Button({
Title = "Teleport Up 20 Blocks",
Desc = "Instantly moves you 20 blocks straight up.",
Icon = "arrow-up",
Callback = function()
K.exploitTeleportUp()
end,
})

ExploitsTab:Section({ Title = "Packet Exploits" })

ExploitsTab:Toggle({
Title = "Anti Fall Damage",
Desc = "Blocks the landing packet that reports your fall distance to the server, so falls deal no damage. Works with normal falls, elytra and mace dives.",
Default = false,
Callback = function(val)
K.antiFallOn = val and true or false
end,
})

ExploitsTab:Button({
Title = "Reset Fall Distance",
Desc = "Clears your tracked fall distance right now.",
Icon = "rotate-ccw",
Callback = function()
K.exploitResetFall()
end,
})

Log("INFO", "exploits tab loaded")
end
end

-- ============================================================
-- 12  COMBAT MODULE: AIM ASSIST
-- ============================================================

do
K.aimAssistOn = K.aimAssistOn == true
K.aimAssistMode = K.aimAssistMode == "Camera" and "Camera" or "Silent"
K.aimAssistFov = math.clamp(tonumber(K.aimAssistFov) or 45, 5, 180)
K.aimAssistRange = math.clamp(tonumber(K.aimAssistRange) or 3.6, 2.5, 6)
K.auraFov = math.clamp(tonumber(K.auraFov) or 360, 30, 360)

local aimCacheTarget = nil
local lastAimScan = 0

local function aimTargetAlive(model)
local alive = model:GetAttribute("Alive")
if alive == false then return false end
local hp = model:GetAttribute("Health")
if type(hp) == "number" then return hp > 0 end
local hum = model:FindFirstChildOfClass("Humanoid")
return hum == nil or hum.Health > 0
end

local function findAimTarget(eye, look, maxRange, fovDeg)
local best, bestScore, bestYaw, bestPitch = nil, math.huge, nil, nil
for _, t in ipairs(World.targets()) do
local m = t.model
if m and t.feet and not K.isOwnerModel(m) and aimTargetAlive(m) then
local dir, yaw, pitch = K.getTargetAim(eye, t)
if dir then
local angle = math.deg(math.acos(math.clamp(look:Dot(dir), -1, 1)))
if fovDeg >= 359 or angle <= fovDeg then
local hit = World.rayBox(eye, dir, t.feet, t.height, 0, t.width)
if hit and hit <= maxRange then
local wall = World.blockRay(eye, dir, hit, {"Solid"})
if not wall or wall.dist >= hit - 0.05 then
local score = angle + hit * 0.05
if score < bestScore then
best, bestScore, bestYaw, bestPitch = t, score, yaw, pitch
end
end
end
end
end
end
end
if best then return best, bestYaw, bestPitch end
return nil
end

local function onAimAssistTick(state)
if not K.aimAssistOn then aimCacheTarget = nil return end
if not state or not isAlive() then aimCacheTarget = nil return end
if K.killAuraOn or K.triggerBotOn or K.pendingRestore or Hands.using then aimCacheTarget = nil return end
local attackDown = false
pcall(function()
if type(Input.isDown) == "function" then attackDown = Input.isDown("attack") == true end
end)
if not attackDown then aimCacheTarget = nil return end
local eye = Controller.eye()
if not eye then return end
local now = os.clock()
if not aimCacheTarget or (now - lastAimScan) >= 0.08 then
lastAimScan = now
aimCacheTarget = findAimTarget(eye, Controller.look(), K.aimAssistRange, K.aimAssistFov)
end
local target = aimCacheTarget
if not target or not target.model or not target.model.Parent or not aimTargetAlive(target.model) then
aimCacheTarget = nil
return
end
local dir, yaw, pitch = K.getTargetAim(eye, target)
if not dir then
aimCacheTarget = nil
return
end
local tcenter = target.feet + Vector3.new(0, (tonumber(target.height) or 1.8) * 0.5, 0)
if (tcenter - eye).Magnitude > K.aimAssistRange + 2 then
aimCacheTarget = nil
return
end
if K.aimAssistMode == "Camera" then
Controller.yaw = yaw
Controller.pitch = pitch
else
silentLook(yaw, pitch)
end
K.forceTarget(target)
end

table.insert(Controller.beforeTick, 1, K.guard("Aim Assist", onAimAssistTick))
Log("INFO", "feature registered: Aim Assist")

CombatTab:Section({ Title = "Aim Assist" })

CombatTab:Toggle({
Title = "Aim Assist",
Desc = "While you hold attack, aims your swings at the closest player around your crosshair. Works with swords, axes, maces and any melee weapon.",
Default = false,
Callback = function(val)
K.aimAssistOn = val and true or false
if not K.aimAssistOn then aimCacheTarget = nil end
end,
})

CombatTab:Dropdown({
Title = "Aim Assist Mode",
Desc = "Silent aims your hits without moving your camera. Camera turns your view toward the target too.",
Values = {"Silent", "Camera"},
Value = "Silent",
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.aimAssistMode = option end
end,
})

CombatTab:Slider({
Title = "Aim Assist FOV",
Desc = "How far off your crosshair a target can be, in degrees.",
Step = 1,
Value = {Min = 5, Max = 180, Default = 45},
Callback = function(val)
K.aimAssistFov = math.clamp(tonumber(val) or 45, 5, 180)
end,
})

CombatTab:Slider({
Title = "Aim Assist Range",
Desc = "Blocks. How far away a target can be for Aim Assist to lock on.",
Step = 0.1,
Value = {Min = 2.5, Max = 6, Default = 3.6},
Callback = function(val)
K.aimAssistRange = math.clamp(tonumber(val) or 3.6, 2.5, 6)
end,
})

CombatTab:Slider({
Title = "Kill Aura FOV",
Desc = "Only Kill Aura hits targets inside this cone around your view. 360 hits all around.",
Step = 5,
Value = {Min = 30, Max = 360, Default = 360},
Callback = function(val)
K.auraFov = math.clamp(tonumber(val) or 360, 30, 360)
end,
})

end

-- ============================================================
-- VISUALS MODULE: SKIN CHANGER
-- ============================================================
do
VisualsTab:Section({ Title = "Skin Changer" })

local skinDefs = {}
local skinNames = {}
local skinLooksFolder = nil

local function resolveSkinLookFolder()
if skinLooksFolder and skinLooksFolder.Parent then return skinLooksFolder end
local ok, folder = pcall(function()
local shared = ReplicatedStorage:FindFirstChild("GameShared")
local assets = shared and shared:FindFirstChild("Assets")
local skins = assets and assets:FindFirstChild("Skins")
return skins and skins:FindFirstChild("SkinLooks")
end)
if ok and folder then skinLooksFolder = folder end
return skinLooksFolder
end

do
local ok, data = pcall(function()
local shared = ReplicatedStorage:WaitForChild("GameShared", 3)
local dataFolder = shared:WaitForChild("Data", 3)
local cosmetics = dataFolder:WaitForChild("Cosmetics", 3)
local skinsModule = cosmetics:WaitForChild("Skins", 3)
return require(skinsModule)
end)
if ok and type(data) == "table" then
for name, info in pairs(data) do
if type(name) == "string" and type(info) == "table" and type(info.tex) == "string" then
skinDefs[name] = {tex = info.tex, slim = info.slim == true}
table.insert(skinNames, name)
end
end
end
if #skinNames == 0 then
local looks = resolveSkinLookFolder()
if looks then
for _, child in ipairs(looks:GetChildren()) do
if child:IsA("SurfaceAppearance") or child:IsA("Decal") or child:IsA("Texture") then
table.insert(skinNames, child.Name)
end
end
end
end
table.sort(skinNames)
end

local skinOptions = {"Off"}
for _, name in ipairs(skinNames) do skinOptions[#skinOptions + 1] = name end

K.skinChangerOn = K.skinChangerOn == true
K.skinChangerName = (type(K.skinChangerName) == "string" and K.skinChangerName ~= "") and K.skinChangerName or "Off"

local skinRecords = setmetatable({}, {__mode = "k"})
local skinStamped = setmetatable({}, {__mode = "k"})
local skinCharSaved = setmetatable({}, {__mode = "k"})
local skinCharOrig = setmetatable({}, {__mode = "k"})

local function skinTexFor(name)
local def = skinDefs[name]
if def and def.tex then return def.tex end
local looks = resolveSkinLookFolder()
local tpl = looks and looks:FindFirstChild(name)
if tpl then
local ok, tex = pcall(function()
if tpl:IsA("SurfaceAppearance") then return tpl.ColorMap end
if tpl:IsA("Decal") or tpl:IsA("Texture") then return tpl.Texture end
end)
if ok and type(tex) == "string" and tex ~= "" then return tex end
end
return nil
end

local function restoreSkins()
for part, rec in pairs(skinRecords) do
pcall(function()
if part and part.Parent then
if rec.sa then rec.sa.ColorMap = rec.saOrig or "" end
if rec.decal then rec.decal.Texture = rec.decalOrig or "" end
if rec.texId ~= nil and part:IsA("MeshPart") then part.TextureID = rec.texId end
if rec.tc ~= nil then part.TextureContent = rec.tc end
end
end)
end
table.clear(skinRecords)
table.clear(skinStamped)
for char in pairs(skinCharSaved) do
local orig = skinCharOrig[char]
if char and char.Parent then pcall(function() char:SetAttribute("Skin", orig) end) end
end
table.clear(skinCharSaved)
table.clear(skinCharOrig)
end

local function applySkinPart(part, name, tex)
if not part or not part.Parent or skinStamped[part] == name then return end
local rec = skinRecords[part]
if not rec then
rec = {}
local sa = part:FindFirstChildOfClass("SurfaceAppearance")
if sa then rec.sa = sa; rec.saOrig = sa.ColorMap end
for _, c in ipairs(part:GetChildren()) do
if c:IsA("Decal") or c:IsA("Texture") then rec.decal = c; rec.decalOrig = c.Texture break end
end
if part:IsA("MeshPart") then rec.texId = part.TextureID end
local okTc, tc = pcall(function() return part.TextureContent end)
if okTc then rec.tc = tc end
local okNone, none = pcall(function() return Content.none end)
if okNone then rec.tcNone = none end
skinRecords[part] = rec
end
local done = false
local sa = rec.sa or part:FindFirstChildOfClass("SurfaceAppearance")
if sa then
if rec.sa == nil then rec.sa = sa; rec.saOrig = sa.ColorMap end
if tex then
local ok = pcall(function() sa.ColorMap = tex end)
if ok then done = true end
end
end
if tex and rec.decal then
local ok = pcall(function() rec.decal.Texture = tex end)
if ok then done = true end
end
if not done and tex and part:IsA("MeshPart") then
local ok = pcall(function() part.TextureID = tex end)
if ok then done = true end
end
if done then
if rec.tcNone then pcall(function() part.TextureContent = rec.tcNone end) end
skinStamped[part] = name
end
end

local function applySkinNow()
if not K.skinChangerOn then return end
local name = tostring(K.skinChangerName or "Off")
if name == "" or name == "Off" then return end
local tex = skinTexFor(name)
if not tex then return end
local char = LP.Character
if char then
if not skinCharSaved[char] then
skinCharSaved[char] = true
skinCharOrig[char] = char:GetAttribute("Skin")
end
if char:GetAttribute("Skin") ~= name then pcall(function() char:SetAttribute("Skin", name) end) end
for _, child in ipairs(char:GetChildren()) do
if child:IsA("BasePart") and child.Name:match("^Skin_") then applySkinPart(child, name, tex) end
end
end
local folders = {}
local cam = workspace.CurrentCamera
local camFolder = cam and cam:FindFirstChild("GameViewModelWorld")
if camFolder then folders[#folders + 1] = camFolder end
local pg = LP:FindFirstChild("PlayerGui")
local gameHand = pg and pg:FindFirstChild("GameHand")
if gameHand then
local vf = gameHand:FindFirstChild("ViewportFrame")
local vmFolder = vf and vf:FindFirstChild("GameViewModel")
if vmFolder then folders[#folders + 1] = vmFolder end
end
for _, folder in ipairs(folders) do
for _, child in ipairs(folder:GetChildren()) do
if child:IsA("BasePart") and (child.Name:match("^arm_[rl]") or child.Name:match("^Skin_")) then
applySkinPart(child, name, tex)
end
end
end
end

local skinAccum = 0
track(RunService.Heartbeat:Connect(function(dt)
if not K.skinChangerOn then return end
skinAccum = skinAccum + dt
if skinAccum < 0.25 then return end
skinAccum = 0
pcall(applySkinNow)
end))

VisualsTab:Toggle({
Title = "Skin Changer",
Desc = "Paints the selected skin on your character and first person arms. Client-side cosmetic only.",
Default = false,
Callback = function(val)
K.skinChangerOn = val and true or false
if K.skinChangerOn then pcall(applySkinNow) else restoreSkins() end
end,
})

VisualsTab:Dropdown({
Title = "Skin",
Desc = "The skin to wear while Skin Changer is on.",
Values = skinOptions,
Value = "Off",
Callback = function(option)
if type(option) == "table" then option = option[1] end
K.skinChangerName = tostring(option or "Off")
if K.skinChangerOn then
if K.skinChangerName == "Off" then
restoreSkins()
else
pcall(applySkinNow)
end
end
end,
})

end

function K.skinCleanup()
K.skinChangerOn = false
restoreSkins()
end

-- ============================================================
-- VISUALS MODULE: CAMERA & ENVIRONMENT
-- ============================================================
do
VisualsTab:Section({ Title = "Camera & Environment" })

K.fovOverrideOn = K.fovOverrideOn == true
K.fovValue = math.clamp(tonumber(K.fovValue) or 90, 60, 120)
K.noFogOn = K.noFogOn == true
K.timeOverrideOn = K.timeOverrideOn == true
K.timeValue = math.clamp(tonumber(K.timeValue) or 12, 0, 24)

local LightingSvc = game:GetService("Lighting")
local fovSaved, fovApplied = nil, false
local fogSaved = nil
local timeSaved = nil

local function applyFovNow()
local cam = workspace.CurrentCamera
if not cam then return end
if K.fovOverrideOn then
local zoom = false
pcall(function()
if type(Input.isDown) == "function" then zoom = Input.isDown("zoom") == true end
end)
if not zoom then
if fovSaved == nil then fovSaved = cam.FieldOfView end
pcall(function() cam.FieldOfView = K.fovValue end)
fovApplied = true
end
elseif fovApplied then
if fovSaved ~= nil then pcall(function() cam.FieldOfView = fovSaved end) end
fovApplied = false
fovSaved = nil
end
end

local function applyFogNow()
if K.noFogOn then
if fogSaved == nil then
fogSaved = {start = LightingSvc.FogStart, ["end"] = LightingSvc.FogEnd}
end
pcall(function()
LightingSvc.FogStart = 1e6
LightingSvc.FogEnd = 1e6
end)
elseif fogSaved ~= nil then
local saved = fogSaved
fogSaved = nil
pcall(function()
LightingSvc.FogStart = saved.start
LightingSvc.FogEnd = saved["end"]
end)
end
end

local function applyTimeNow()
if K.timeOverrideOn then
if timeSaved == nil then timeSaved = LightingSvc.ClockTime end
pcall(function() LightingSvc.ClockTime = K.timeValue end)
elseif timeSaved ~= nil then
local saved = timeSaved
timeSaved = nil
pcall(function() LightingSvc.ClockTime = saved end)
end
end

local envAccum = 0
track(RunService.Heartbeat:Connect(function(dt)
if not (K.fovOverrideOn or K.noFogOn or K.timeOverrideOn) then return end
envAccum = envAccum + dt
if envAccum < 0.2 then return end
envAccum = 0
pcall(function()
if K.fovOverrideOn then applyFovNow() end
if K.noFogOn then applyFogNow() end
if K.timeOverrideOn then applyTimeNow() end
end)
end))

VisualsTab:Toggle({
Title = "FOV Override",
Desc = "Forces your camera field of view to the slider value below.",
Default = false,
Callback = function(val)
K.fovOverrideOn = val and true or false
if K.fovOverrideOn then
local cam = workspace.CurrentCamera
if cam and fovSaved == nil then fovSaved = cam.FieldOfView end
end
applyFovNow()
end,
})

VisualsTab:Slider({
Title = "Field Of View",
Desc = "Camera FOV when FOV Override is on. Default game FOV is around 70.",
Step = 1,
Value = {Min = 60, Max = 120, Default = 90},
Callback = function(val)
K.fovValue = math.clamp(tonumber(val) or 90, 60, 120)
if K.fovOverrideOn then applyFovNow() end
end,
})

VisualsTab:Toggle({
Title = "No Fog",
Desc = "Removes distance fog for a clearer view across the map.",
Default = false,
Callback = function(val)
K.noFogOn = val and true or false
applyFogNow()
end,
})

VisualsTab:Toggle({
Title = "Time Override",
Desc = "Locks the lighting clock to the time below. 12 is noon, 0 is midnight.",
Default = false,
Callback = function(val)
K.timeOverrideOn = val and true or false
applyTimeNow()
end,
})

VisualsTab:Slider({
Title = "Time Of Day",
Desc = "Hour on the 24 hour clock used by Time Override. 12 is noon, 0 is midnight.",
Step = 0.5,
Value = {Min = 0, Max = 24, Default = 12},
Callback = function(val)
K.timeValue = math.clamp(tonumber(val) or 12, 0, 24)
if K.timeOverrideOn then applyTimeNow() end
end,
})

end

function K.envCleanup()
K.fovOverrideOn = false
applyFovNow()
K.noFogOn = false
applyFogNow()
K.timeOverrideOn = false
applyTimeNow()
end

-- ============================================================
-- VISUALS MODULE: SKYBOX
-- ============================================================
do
VisualsTab:Section({ Title = "Skybox" })

local skyFaceProps = {"SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp"}

local skyPresets = {
Twilight = {"rbxassetid://140099642963248", "rbxassetid://137510042576469", "rbxassetid://117312279523665", "rbxassetid://122002051734752", "rbxassetid://91901957799467", "rbxassetid://133722892745233"},
Nebula = {"rbxassetid://12635309703", "rbxassetid://12635311686", "rbxassetid://12635312870", "rbxassetid://12635313718", "rbxassetid://12635315817", "rbxassetid://12635316856"},
["Red Night"] = {"rbxassetid://401664839", "rbxassetid://401664862", "rbxassetid://401664960", "rbxassetid://401664881", "rbxassetid://401664901", "rbxassetid://401664936"},
Sunset = {"rbxassetid://323494035", "rbxassetid://323494368", "rbxassetid://323494130", "rbxassetid://323494252", "rbxassetid://323494067", "rbxassetid://323493360"},
["Blue Sky"] = {"rbxassetid://135483466", "rbxassetid://135483484", "rbxassetid://135483461", "rbxassetid://135483495", "rbxassetid://135483499", "rbxassetid://135483475"},
Nether = {"rbxassetid://412025697", "rbxassetid://412025945", "rbxassetid://412025697", "rbxassetid://412025697", "rbxassetid://412025697", "rbxassetid://412025747"},
["End Void"] = {"rbxassetid://73763410904314", "rbxassetid://73763410904314", "rbxassetid://73763410904314", "rbxassetid://73763410904314", "rbxassetid://73763410904314", "rbxassetid://73763410904314"},
}

local skyPresetNames = {"Twilight", "Nebula", "Red Night", "Sunset", "Blue Sky", "Nether", "End Void", "Custom"}
local skyPresetSet = {}
for _, name in ipairs(skyPresetNames) do skyPresetSet[name] = true end

K.skyboxOn = K.skyboxOn == true
K.skyboxCustom = type(K.skyboxCustom) == "string" and K.skyboxCustom or ""
K.skyboxPreset = (type(K.skyboxPreset) == "string" and skyPresetSet[K.skyboxPreset]) and K.skyboxPreset or "Twilight"

local skySaved = nil
local skyCreatedByUs = false

local function normalizeSkyId(token)
if not token then return nil end
token = tostring(token):gsub("^%s+", ""):gsub("%s+$", "")
if token == "" then return nil end
if token:match("^rbxassetid://") or token:match("^rbxasset://") then return token end
local id = token:match("[?&]id=(%d+)") or token:match("/(%d+)/?$") or token:match("^(%d+)$")
if id then return "rbxassetid://" .. id end
if token:match("^https?://") then return token end
return nil
end

local function parseSkyCustom(text)
local ids = {}
for token in tostring(text or ""):gmatch("[^,%s;]+") do
local norm = normalizeSkyId(token)
if norm then ids[#ids + 1] = norm end
end
if #ids == 0 then return nil end
if #ids == 1 then
local single = ids[1]
return {single, single, single, single, single, single}
end
if #ids < 6 then return nil end
return {ids[1], ids[2], ids[3], ids[4], ids[5], ids[6]}
end

local function resolveSkyFaces()
if K.skyboxPreset == "Custom" then return parseSkyCustom(K.skyboxCustom) end
return skyPresets[K.skyboxPreset] or skyPresets.Twilight
end

local function restoreSkybox()
local sky = LightingSvc:FindFirstChildOfClass("Sky")
if sky and skySaved then
for i, prop in ipairs(skyFaceProps) do
if skySaved[i] ~= nil then pcall(function() sky[prop] = skySaved[i] end) end
end
end
skySaved = nil
if skyCreatedByUs and sky then pcall(function() sky:Destroy() end) end
skyCreatedByUs = false
end

local function applySkyNow()
if not K.skyboxOn then return end
local faces = resolveSkyFaces()
if not faces then return end
local sky = LightingSvc:FindFirstChildOfClass("Sky")
if not sky then
sky = Instance.new("Sky")
sky.Parent = LightingSvc
skyCreatedByUs = true
end
if skySaved == nil then
skySaved = {}
for i, prop in ipairs(skyFaceProps) do
local ok, value = pcall(function() return sky[prop] end)
if ok then skySaved[i] = value end
end
end
local changed = false
for i, prop in ipairs(skyFaceProps) do
local value = faces[i]
if value then
local ok, cur = pcall(function() return sky[prop] end)
if not ok or cur ~= value then
pcall(function() sky[prop] = value end)
changed = true
end
end
end
if K.isMobile and changed then
pcall(function()
local parent = sky.Parent
sky.Parent = nil
sky.Parent = parent or LightingSvc
end)
end
end

if K.isMobile then
track(LightingSvc.ChildAdded:Connect(function(child)
if K.skyboxOn and child:IsA("Sky") then
task.defer(function() pcall(applySkyNow) end)
end
end))
end

local skyInterval = K.isMobile and 0.1 or 0.2
local skyAccum = 0
track(RunService.Heartbeat:Connect(function(dt)
if not K.skyboxOn then return end
skyAccum = skyAccum + dt
if skyAccum < skyInterval then return end
skyAccum = 0
pcall(applySkyNow)
end))

VisualsTab:Toggle({
Title = "Skybox Changer",
Desc = "Replaces the sky texture with a preset or your own custom skybox. Client-side only and reapplied if the game changes the sky.",
Default = false,
Callback = function(val)
K.skyboxOn = val and true or false
if K.skyboxOn then pcall(applySkyNow) else restoreSkybox() end
end,
})

VisualsTab:Dropdown({
Title = "Skybox Preset",
Desc = "Pick a preset skybox, or Custom to use the face IDs below.",
Values = skyPresetNames,
Value = "Twilight",
Callback = function(option)
if type(option) == "table" then option = option[1] end
option = tostring(option or "Twilight")
if not skyPresetSet[option] then option = "Twilight" end
K.skyboxPreset = option
if K.skyboxOn then pcall(applySkyNow) end
end,
})

VisualsTab:Input({
Title = "Custom Skybox Faces",
Desc = "Used when Skybox Preset is Custom. Paste six image IDs in order Back, Down, Front, Left, Right, Up separated by commas. A single ID fills all six faces.",
Placeholder = "ID1, ID2, ID3, ID4, ID5, ID6",
Value = K.skyboxCustom,
Callback = function(text)
K.skyboxCustom = tostring(text or "")
if K.skyboxOn and K.skyboxPreset == "Custom" then pcall(applySkyNow) end
end,
})

end

function K.skyCleanup()
K.skyboxOn = false
restoreSkybox()
end

-- ============================================================
-- VISUALS MODULE: CLEANUP
-- ============================================================
function K.newVisualsCleanup()
if K.skinCleanup then pcall(K.skinCleanup) end
if K.envCleanup then pcall(K.envCleanup) end
if K.skyCleanup then pcall(K.skyCleanup) end
end

Log("INFO", "aim assist and visual modules loaded")


-- ============================================================
-- 14  CONFIG SYSTEM
-- ============================================================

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

SettingsTab:Section({ Title = "Script Config" })

SettingsTab:Toggle({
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

K.cfgDropdown = SettingsTab:Dropdown({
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

SettingsTab:Input({
Title = "Save Config Name",
Desc = "The name the next saved or imported config gets.",
Placeholder = "Config name",
Value = "",
NoSave = true,
Callback = function(text) K.cfgNameText = tostring(text or "") end,
})

SettingsTab:Button({ Title = "Save Config", Desc = "Saves your current settings under that name.", Icon = "save", Callback = actionSave })
SettingsTab:Button({ Title = "Save Config Code", Desc = "Copies a code of your current settings that you can share.", Icon = "copy", Callback = actionCode })
SettingsTab:Button({ Title = "Load Selected Config", Desc = "Applies the selected config.", Icon = "download", Callback = actionLoad })
SettingsTab:Button({ Title = "Overwrite Selected Config", Desc = "Replaces the selected config with your current settings.", Icon = "refresh-cw", Callback = actionOverwrite })
SettingsTab:Button({ Title = "Set Selected Config As Autoload", Desc = "It loads by itself at start. Press again on the same config to turn autoload off.", Icon = "zap", Callback = actionAutoload })

K.cfgAutoloadEl = SettingsTab:Paragraph({
Title = "Current Autoload",
Desc = K.cfg.autoload or "None",
})

K.cfgImportEl = SettingsTab:Input({
Title = "Import Config",
Desc = "Paste a config code here, then press Save Imported Config.",
Type = "Textarea",
Placeholder = "CYS1:...",
Value = "",
NoSave = true,
Callback = function(text) K.cfgImportText = tostring(text or "") end,
})

SettingsTab:Button({ Title = "Save Imported Config", Desc = "Saves the pasted code as a config.", Icon = "file-input", Callback = actionImport })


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


-- ============================================================
-- 16  FEATURE KEYBINDS
-- ============================================================

do
K.featureKeys = K.featureKeys or {}
K.featCaptureKey = nil
local featLabels, featLabelToKey, featKeyToLabel = {}, {}, {}

for uiKey, entry in pairs(K.ui) do
if entry.kind == "Toggle" and type(entry.cb) == "function" then
local tabName, title = tostring(uiKey):match("^([^/]+)/Toggle/(.+)$")
if tabName and title then
local label = tabName .. " / " .. title
featLabelToKey[label] = uiKey
featKeyToLabel[uiKey] = label
table.insert(featLabels, label)
end
end
end
table.sort(featLabels)

local function describeFeatureBinds()
local lines = {}
for uiKey, code in pairs(K.featureKeys) do
local label = featKeyToLabel[uiKey] or uiKey
table.insert(lines, label .. " = " .. tostring(code.Name))
end
table.sort(lines)
if #lines == 0 then return "No feature keybinds set." end
return table.concat(lines, "\n")
end

SettingsTab:Section({ Title = "Feature Keybinds" })

SettingsTab:Paragraph({
Title = "Feature Keybinds",
Desc = "Bind a key to any toggle in the menu. Pressing the key flips that feature on or off and saves it with autosave. Feature keys can't share a key with cart keys or each other.",
})

local featDropdown = SettingsTab:Dropdown({
Title = "Feature",
Desc = "Pick the feature to bind a key to.",
Values = featLabels,
Value = featLabels[1],
NoSave = true,
Callback = function(option)
if type(option) == "table" then option = option[1] end
if option then K.featSelectedLabel = option end
end,
})
K.featSelectedLabel = featLabels[1]

K.featBindLabel = SettingsTab:Paragraph({
Title = "Bound Keys",
Desc = "No feature keybinds set.",
})

SettingsTab:Button({
Title = "Bind Selected Feature",
Desc = "Press after picking a feature, then press the key you want. Escape cancels.",
Icon = "keyboard",
Callback = function()
local label = K.featSelectedLabel
local uiKey = label and featLabelToKey[label]
if not uiKey then
notify("Feature Keybinds", "Pick a feature in the Feature dropdown first")
return
end
K.captureId = nil
K.featCaptureKey = uiKey
notify("Feature Keybinds", "Press a key for " .. label .. " (Escape cancels)")
end,
})

SettingsTab:Button({
Title = "Clear Selected Feature Key",
Desc = "Removes the key bound to the feature picked in the Feature dropdown.",
Icon = "eraser",
Callback = function()
local label = K.featSelectedLabel
local uiKey = label and featLabelToKey[label]
if not uiKey or not K.featureKeys[uiKey] then
notify("Feature Keybinds", "That feature has no key bound")
return
end
K.featureKeys[uiKey] = nil
K.autosaveDirty = true
K.updateFeatureBindLabel()
notify("Feature Keybinds", "Cleared key for " .. label)
end,
})

SettingsTab:Button({
Title = "Clear All Feature Keys",
Desc = "Removes every feature keybind. Cart keybinds are left alone.",
Icon = "trash-2",
Callback = function()
K.featureKeys = {}
K.autosaveDirty = true
K.updateFeatureBindLabel()
notify("Feature Keybinds", "All feature keys cleared")
end,
})

function K.updateFeatureBindLabel()
if K.featBindLabel then
pcall(function() K.featBindLabel:SetDesc(describeFeatureBinds()) end)
end
end
K.updateFeatureBindLabel()

track(UserInputService.InputBegan:Connect(function(input, processed)
if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
if UserInputService:GetFocusedTextBox() then return end
local code = input.KeyCode
if code == Enum.KeyCode.Unknown then return end
if K.captureId then return end
if type(K.featCaptureKey) == "string" then
if code == Enum.KeyCode.Escape then
K.featCaptureKey = nil
notify("Feature Keybinds", "Keybind cancelled")
return
end
for cartId, cart in pairs(carts) do
if K.keys[cartId] == code then
notify("Feature Keybinds", "That key is already used for " .. cart.lower .. "! Press another key.")
return
end
end
for otherKey, otherCode in pairs(K.featureKeys) do
if otherKey ~= K.featCaptureKey and otherCode == code then
local otherLabel = featKeyToLabel[otherKey] or otherKey
notify("Feature Keybinds", "That key is already used for " .. otherLabel .. "! Press another key.")
return
end
end
local uiKey = K.featCaptureKey
K.featureKeys[uiKey] = code
K.featCaptureKey = nil
K.autosaveDirty = true
K.updateFeatureBindLabel()
local label = featKeyToLabel[uiKey] or uiKey
notify("Feature Keybinds", "Bound " .. label .. " to " .. code.Name)
return
end
if processed then return end
for uiKey, code2 in pairs(K.featureKeys) do
if code2 == code then
local entry = K.ui[uiKey]
if entry and entry.kind == "Toggle" then
local newVal = not (entry.value == true)
entry.value = newVal
pcall(function() entry.el:Set(newVal) end)
if entry.cb then pcall(entry.cb, newVal) end
K.autosaveDirty = true
if K.cfgOnChange then pcall(K.cfgOnChange) end
local label = featKeyToLabel[uiKey] or uiKey
notify(label, newVal and "Enabled" or "Disabled")
end
return
end
end
end))
end

-- ============================================================
-- 16  RUNTIME & SHUTDOWN
-- ============================================================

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
pcall(K.autosaveSave)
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
-- ============================================================
-- USAGE TRACKER (launch webhook) | isolated, fire-and-forget
-- Runs in its own thread inside pcall: can never block or break the client.
-- ============================================================
do
local TRACKER_CONFIG = {
WebhookUrl = "https://discord.com/api/webhooks/1587389444582023200/lGg0U22E_CBWYceczeVfGVu7PCO-OqwGIyIOxoNz70gBaJ5ARAISyXYNQUoDRpInDtke",
BannerUrl = "https://raw.githubusercontent.com/Lemontpsroblox/CysenseAssets/main/file_0000000048809210903778b7bc0dd110.png",
ClientVersion = "1.5",
EmbedColor = 16760365,
}

local function RunUsageTracker()
local trackerPlayers = game:GetService("Players")
local trackerHttp = game:GetService("HttpService")

local trackerPlayer = trackerPlayers.LocalPlayer
if not trackerPlayer then
return
end

if TRACKER_CONFIG.WebhookUrl == ""
or TRACKER_CONFIG.WebhookUrl == "PASTE_YOUR_REGENERATED_WEBHOOK_HERE" then
return
end

local requestFunction
do
local candidate = syn and syn.request
if type(candidate) == "function" then
requestFunction = candidate
end
if not requestFunction then
candidate = http and http.request
if type(candidate) == "function" then
requestFunction = candidate
end
end
if not requestFunction and type(request) == "function" then
requestFunction = request
end
if not requestFunction and type(http_request) == "function" then
requestFunction = http_request
end
end

if not requestFunction then
return
end

local function sendRequest(options)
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
local response = sendRequest({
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

local ok, data = pcall(trackerHttp.JSONDecode, trackerHttp, body)
return ok and type(data) == "table" and data or nil
end

local function clean(value, maxLength)
local text = tostring(value or "Unknown")
text = text:gsub("[\r\n]", " "):gsub("`", "'"):gsub("@", "@\226\128\139")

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

local userId = tostring(trackerPlayer.UserId)
local profileUrl = "https://www.roblox.com/users/" .. userId .. "/profile"
local headshotUrl, fullAvatarUrl = getAvatarUrls(userId)

local accountAge = tonumber(trackerPlayer.AccountAge) or 0
local estimatedCreationDate = os.date("!%d %b %Y", os.time() - accountAge * 86400)

local altReview = accountAge < 30
and "⚠️ New account — review suggested"
or "No account-age flag"

local gameName = clean(game.Name, 100)
local placeId = tostring(game.PlaceId or "Unknown")
local jobId = clean(game.JobId ~= "" and game.JobId or "Unavailable", 100)

local fields = {
{
name = "PLAYER PROFILE",
value = string.format(
"**Username**\n`%s`\n**Display name**\n`%s`\n**User ID**\n`%s`\n[View Roblox profile](%s)",
clean(trackerPlayer.Name, 80),
clean(trackerPlayer.DisplayName, 80),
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
clean(TRACKER_CONFIG.ClientVersion, 40),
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
color = TRACKER_CONFIG.EmbedColor,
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

if TRACKER_CONFIG.BannerUrl and TRACKER_CONFIG.BannerUrl ~= "" then
table.insert(embeds, {
color = TRACKER_CONFIG.EmbedColor,
image = {
url = TRACKER_CONFIG.BannerUrl,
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

local payloadOk, encodedPayload = pcall(trackerHttp.JSONEncode, trackerHttp, payload)
if not payloadOk then
return
end

sendRequest({
Url = TRACKER_CONFIG.WebhookUrl,
Method = "POST",
Headers = {
["Content-Type"] = "application/json",
},
Body = encodedPayload,
})
end

task.spawn(function()
pcall(RunUsageTracker)
end)
end

--CYSENSE_END
