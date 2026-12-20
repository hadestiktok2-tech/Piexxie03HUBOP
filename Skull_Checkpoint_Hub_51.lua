-- SKULL CHECKPOINT HUB 51
-- SINGLE LOCAL SCRIPT
-- CONFIG FILE SAVE / LOAD

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local DEFAULT_CONFIG_NAME = "Config1"
local ConfigName = DEFAULT_CONFIG_NAME

local function GetConfigFile()
    -- Hanya izinkan huruf, angka, garis bawah, dan tanda minus.
    local safeName = tostring(ConfigName or DEFAULT_CONFIG_NAME)
    safeName = safeName:gsub("[^%w_%-]", "_"):sub(1, 32)
    if safeName == "" then safeName = DEFAULT_CONFIG_NAME end
    return "SkullConfig_" .. safeName .. ".json", safeName
end
local Checkpoints = {}
local Selected = 1
local Running = false
local AutoLoop = true
local Delay = 2

-- FILE SAVE
local function SaveConfig()
    if type(writefile) ~= "function" then
        return false, "writefile tidak tersedia"
    end

    local data = {
        Delay = Delay,
        AutoLoop = AutoLoop,
        Checkpoints = {}
    }

    for slot, cf in pairs(Checkpoints) do
        data.Checkpoints[tostring(slot)] = {cf:GetComponents()}
    end

    local fileName = GetConfigFile()
    local ok, err = pcall(function()
        writefile(fileName, HttpService:JSONEncode(data))
    end)

    return ok, err
end

-- FILE LOAD
local function LoadConfig()
    if type(readfile) ~= "function" or type(isfile) ~= "function" then
        return false, "Fungsi file tidak tersedia"
    end

    local fileName = GetConfigFile()
    if not isfile(fileName) then
        return false, "Config tidak ditemukan: " .. fileName
    end

    local ok, data = pcall(function()
        return HttpService:JSONDecode(readfile(fileName))
    end)

    if not ok or type(data) ~= "table" then
        return false, "Config tidak valid"
    end

    local restored = {}

    for slot, values in pairs(data.Checkpoints or {}) do
        local n = tonumber(slot)

        if n and n >= 1 and n <= 51 and type(values) == "table" and #values == 12 then
            restored[n] = CFrame.new(table.unpack(values))
        end
    end

    Checkpoints = restored
    Delay = math.clamp(tonumber(data.Delay) or 2, 1, 10)
    AutoLoop = data.AutoLoop ~= false

    return true
end

-- REMOVE OLD GUI
local old = PlayerGui:FindFirstChild("SkullCheckpointHub")
if old then old:Destroy() end

-- GUI
local Gui = Instance.new("ScreenGui")
Gui.Name = "SkullCheckpointHub"
Gui.ResetOnSpawn = false
Gui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(285, 370)
Main.Position = UDim2.new(0.5, -142, 0.5, -185)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
Main.BorderSizePixel = 0
Main.Parent = Gui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 38)
Header.BackgroundColor3 = Color3.fromRGB(35, 20, 25)
Header.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -110, 1, 0)
Title.Position = UDim2.fromOffset(10, 0)
Title.BackgroundTransparency = 1
Title.Text = "SKULL CHECKPOINT HUB"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.Parent = Header

local function HeaderBtn(text, x, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(30, 27)
    b.Position = UDim2.new(1, x, 0, 5)
    b.BackgroundColor3 = color
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.Parent = Header
    return b
end

local Minimize = HeaderBtn("-", -105, Color3.fromRGB(70, 70, 80))
local Maximize = HeaderBtn("□", -70, Color3.fromRGB(70, 70, 80))
local Close = HeaderBtn("X", -35, Color3.fromRGB(150, 35, 35))

local Scroll = Instance.new("ScrollingFrame")
Scroll.Position = UDim2.fromOffset(8, 45)
Scroll.Size = UDim2.new(1, -16, 1, -53)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 4
Scroll.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 7)
Layout.Parent = Scroll

Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Scroll.CanvasSize = UDim2.fromOffset(0, Layout.AbsoluteContentSize.Y + 10)
end)

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -4, 0, 25)
Status.BackgroundTransparency = 1
Status.Text = "STATUS: READY"
Status.TextColor3 = Color3.fromRGB(100, 220, 130)
Status.TextSize = 12
Status.Font = Enum.Font.GothamBold
Status.Parent = Scroll

local function SetStatus(text)
    Status.Text = "STATUS: " .. text
end

local function Label(text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -4, 0, 23)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.new(1, 1, 1)
    l.TextSize = 12
    l.Font = Enum.Font.Gotham
    l.Parent = Scroll
    return l
end

local function Button(text, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -4, 0, 32)
    b.BackgroundColor3 = color or Color3.fromRGB(65, 35, 40)
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.TextSize = 12
    b.Font = Enum.Font.GothamBold
    b.Parent = Scroll
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

-- NAMA CONFIG (bisa membuat banyak file config berbeda)
Label("NAMA CONFIG")
local ConfigNameBox = Instance.new("TextBox")
ConfigNameBox.Size = UDim2.new(1, -4, 0, 32)
ConfigNameBox.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
ConfigNameBox.TextColor3 = Color3.new(1, 1, 1)
ConfigNameBox.PlaceholderText = "Contoh: Map1, Rumah, Obby"
ConfigNameBox.Text = ConfigName
ConfigNameBox.TextSize = 13
ConfigNameBox.ClearTextOnFocus = false
ConfigNameBox.Parent = Scroll

ConfigNameBox.FocusLost:Connect(function()
    ConfigName = ConfigNameBox.Text
    local _, safeName = GetConfigFile()
    ConfigName = safeName
    ConfigNameBox.Text = safeName
end)

-- SLOT
Label("PILIH CHECKPOINT 1 - 51")

local Input = Instance.new("TextBox")
Input.Size = UDim2.new(1, -4, 0, 32)
Input.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
Input.TextColor3 = Color3.new(1, 1, 1)
Input.Text = "1"
Input.TextSize = 13
Input.ClearTextOnFocus = false
Input.Parent = Scroll

Input.FocusLost:Connect(function()
    Selected = math.clamp(math.floor(tonumber(Input.Text) or Selected), 1, 51)
    Input.Text = tostring(Selected)
end)

local function GetRoot()
    local character = Player.Character or Player.CharacterAdded:Wait()
    return character:WaitForChild("HumanoidRootPart", 5)
end

local function GoTo(slot)
    if not Checkpoints[slot] then return false end
    local root = GetRoot()
    if not root then return false end
    root.CFrame = Checkpoints[slot]
    return true
end

-- SAVE POSITION
Button("SAVE POSITION", Color3.fromRGB(35, 110, 65)).MouseButton1Click:Connect(function()
    local root = GetRoot()
    if root then
        Checkpoints[Selected] = root.CFrame
        SetStatus("CHECKPOINT " .. Selected .. " TERSIMPAN")
    else
        SetStatus("KARAKTER TIDAK DITEMUKAN")
    end
end)

-- TELEPORT
Button("TELEPORT", Color3.fromRGB(45, 80, 140)).MouseButton1Click:Connect(function()
    SetStatus(GoTo(Selected) and "TELEPORT BERHASIL" or "CHECKPOINT KOSONG")
end)

-- AUTO LOOP
local LoopButton = Button("AUTO LOOP: ON")
LoopButton.MouseButton1Click:Connect(function()
    AutoLoop = not AutoLoop
    LoopButton.Text = AutoLoop and "AUTO LOOP: ON" or "AUTO LOOP: OFF"
end)

-- INTERVAL
Label("INTERVAL TELEPORT")

local DelayButton = Button("INTERVAL: 2 DETIK")
DelayButton.MouseButton1Click:Connect(function()
    Delay = Delay >= 10 and 1 or Delay + 1
    DelayButton.Text = "INTERVAL: " .. Delay .. " DETIK"
end)

-- START / STOP
local Start = Button("START", Color3.fromRGB(35, 120, 65))
local Stop = Button("STOP", Color3.fromRGB(150, 40, 40))

Start.MouseButton1Click:Connect(function()
    if Running then return end

    local slots = {}
    for i = 1, 51 do
        if Checkpoints[i] then
            table.insert(slots, i)
        end
    end

    local index = table.find(slots, Selected)
    if not index then
        SetStatus("SLOT PILIHAN BELUM TERSIMPAN")
        return
    end

    Running = true
    SetStatus("RUNNING")

    task.spawn(function()
        while Running do
            local slot = slots[index]
            if not GoTo(slot) then break end

            Selected = slot
            Input.Text = tostring(slot)

            if not AutoLoop then break end

            index = index % #slots + 1

            local elapsed = 0
            while Running and elapsed < Delay do
                task.wait(0.1)
                elapsed += 0.1
            end
        end

        Running = false
        SetStatus("STOPPED")
    end)
end)

Stop.MouseButton1Click:Connect(function()
    Running = false
    SetStatus("STOPPED")
end)

-- SAVE CONFIG
local SaveButton = Button("SAVE CONFIG", Color3.fromRGB(75, 65, 120))
SaveButton.MouseButton1Click:Connect(function()
    ConfigName = ConfigNameBox.Text
    local _, safeName = GetConfigFile()
    ConfigName = safeName
    ConfigNameBox.Text = safeName
    local ok, err = SaveConfig()
    SetStatus(ok and ("TERSIMPAN: " .. safeName) or tostring(err))
end)

-- LOAD CONFIG
local LoadButton = Button("LOAD CONFIG", Color3.fromRGB(75, 65, 120))
LoadButton.MouseButton1Click:Connect(function()
    ConfigName = ConfigNameBox.Text
    local _, safeName = GetConfigFile()
    ConfigName = safeName
    ConfigNameBox.Text = safeName
    local ok, err = LoadConfig()

    if ok then
        LoopButton.Text = AutoLoop and "AUTO LOOP: ON" or "AUTO LOOP: OFF"
        DelayButton.Text = "INTERVAL: " .. Delay .. " DETIK"
        SetStatus("DIMUAT: " .. safeName)
    else
        SetStatus(tostring(err))
    end
end)

-- MINIMIZE LOGO
local Logo = Instance.new("TextButton")
Logo.Size = UDim2.fromOffset(50, 50)
Logo.Position = UDim2.new(0.8, 0, 0.5, 0)
Logo.BackgroundColor3 = Color3.fromRGB(120, 25, 30)
Logo.Text = "S"
Logo.TextColor3 = Color3.new(1, 1, 1)
Logo.TextSize = 22
Logo.Font = Enum.Font.GothamBlack
Logo.Visible = false
Logo.Parent = Gui
Instance.new("UICorner", Logo).CornerRadius = UDim.new(1, 0)

Minimize.MouseButton1Click:Connect(function()
    Main.Visible = false
    Logo.Visible = true
end)

Logo.MouseButton1Click:Connect(function()
    Main.Visible = true
    Logo.Visible = false
end)

-- MAXIMIZE
local maximized = false
local normalSize = Main.Size
local normalPosition = Main.Position

Maximize.MouseButton1Click:Connect(function()
    if not maximized then
        normalSize = Main.Size
        normalPosition = Main.Position
        Main.Size = UDim2.new(0.94, 0, 0.9, 0)
        Main.Position = UDim2.new(0.03, 0, 0.05, 0)
    else
        Main.Size = normalSize
        Main.Position = normalPosition
    end
    maximized = not maximized
end)

Close.MouseButton1Click:Connect(function()
    Running = false
    Gui:Destroy()
end)

-- DRAG PANEL / LOGO
local function MakeDraggable(object, handle)
    local dragging = false
    local startPos
    local startInput

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input.Position
            startPos = object.Position
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - startInput
            object.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

MakeDraggable(Main, Header)
MakeDraggable(Logo, Logo)

DelayButton.Text = "INTERVAL: " .. Delay .. " DETIK"
SetStatus("READY")
