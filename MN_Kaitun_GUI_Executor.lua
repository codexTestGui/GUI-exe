-- MN Kaitun Noel GUI - recreation adjusted against the supplied screenshot
-- Executor-ready client script. Paste/run this whole file in your executor.
-- Visual GUI only: toggles update local UI state; no game automation/remotes.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer or Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
player = Players.LocalPlayer
if not player then
    error("MN GUI: LocalPlayer is unavailable. Run this as a client script.")
end

local function getGuiParent()
    -- gethui is available in many executors; CoreGui is the fallback.
    if typeof(gethui) == "function" then
        local ok, hidden = pcall(gethui)
        if ok and hidden then return hidden end
    end
    local ok, core = pcall(function() return game:GetService("CoreGui") end)
    if ok and core then return core end
    return player:WaitForChild("PlayerGui")
end

local guiParent = getGuiParent()
local oldGui = guiParent:FindFirstChild("MN_Kaitun_GUI")
if oldGui then
    oldGui:Destroy()
end

local C = {
    Gold = Color3.fromRGB(232, 211, 65),
    Main = Color3.fromRGB(20, 20, 22),
    Section = Color3.fromRGB(27, 27, 30),
    Card = Color3.fromRGB(49, 49, 53),
    Tab = Color3.fromRGB(43, 43, 46),
    TabSelected = Color3.fromRGB(72, 72, 76),
    Search = Color3.fromRGB(151, 151, 156),
    Close = Color3.fromRGB(64, 64, 69),
    Line = Color3.fromRGB(95, 95, 100),
    Text = Color3.fromRGB(231, 231, 234),
    Muted = Color3.fromRGB(167, 167, 173),
    Blue = Color3.fromRGB(69, 165, 255),
    ToggleOff = Color3.fromRGB(58, 58, 63),
    Dropdown = Color3.fromRGB(24, 24, 27),
}

local function addCorner(obj, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 6)
    corner.Parent = obj
    return corner
end

local function addStroke(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or C.Line
    s.Thickness = thickness or 1
    s.Parent = obj
    return s
end

local function label(parent, text, pos, size, textSize, color, font, xAlign, yAlign)
    local obj = Instance.new("TextLabel")
    obj.BackgroundTransparency = 1
    obj.BorderSizePixel = 0
    obj.Position = pos
    obj.Size = size
    obj.Font = font or Enum.Font.Gotham
    obj.Text = text
    obj.TextColor3 = color or C.Text
    obj.TextSize = textSize or 8
    obj.TextXAlignment = xAlign or Enum.TextXAlignment.Left
    obj.TextYAlignment = yAlign or Enum.TextYAlignment.Center
    obj.TextWrapped = false
    obj.Parent = parent
    return obj
end

local function button(parent, text, pos, size, opts)
    opts = opts or {}
    local obj = Instance.new("TextButton")
    obj.AutoButtonColor = false
    obj.BackgroundColor3 = opts.Background or C.Tab
    obj.BorderSizePixel = 0
    obj.Position = pos
    obj.Size = size
    obj.Font = opts.Font or Enum.Font.GothamSemibold
    obj.Text = text
    obj.TextColor3 = opts.TextColor or C.Text
    obj.TextSize = opts.TextSize or 8
    obj.TextXAlignment = opts.TextXAlignment or Enum.TextXAlignment.Center
    obj.TextYAlignment = Enum.TextYAlignment.Center
    obj.Parent = parent
    addCorner(obj, opts.Radius or 6)
    return obj
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MN_Kaitun_GUI"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 50
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = guiParent

local configurationChanged = Instance.new("BindableEvent")
configurationChanged.Name = "ConfigurationChanged"
configurationChanged.Parent = screenGui

local uiScale = Instance.new("UIScale")
uiScale.Parent = screenGui

-- The screenshot's panel is approximately 590 x 340 pixels.
local outer = Instance.new("Frame")
outer.Name = "GoldBorder"
outer.AnchorPoint = Vector2.new(0.5, 0.5)
outer.Position = UDim2.fromScale(0.5, 0.515)
outer.Size = UDim2.fromOffset(590, 340)
outer.BackgroundColor3 = C.Gold
outer.BorderSizePixel = 0
outer.Parent = screenGui
addCorner(outer, 9)

local main = Instance.new("Frame")
main.Name = "Main"
main.Position = UDim2.fromOffset(2, 2)
main.Size = UDim2.new(1, -4, 1, -4)
main.BackgroundColor3 = C.Main
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = outer
addCorner(main, 7)

local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    uiScale.Scale = math.min(1, (viewport.X - 20) / 590, (viewport.Y - 32) / 340)
end
updateScale()
local camera = workspace.CurrentCamera
if camera then
    camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    local newCamera = workspace.CurrentCamera
    if newCamera then
        newCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
        updateScale()
    end
end)

-- HEADER: positions corrected to match the screenshot's right-shifted tabs.
local logo = label(
    main, "MN",
    UDim2.fromOffset(28, 6), UDim2.fromOffset(50, 36),
    21, C.Gold, Enum.Font.GothamBlack
)
logo.Name = "MNLogo"

local tabNames = {"Kaitun Noel", "Noel Event", "Server Status"}
local tabX = {96, 214, 332}
local tabs = {}
local activeTab = "Kaitun Noel"

for i, tabName in ipairs(tabNames) do
    local tab = button(
        main, tabName,
        UDim2.fromOffset(tabX[i], 15), UDim2.fromOffset(112, 27),
        {
            Background = (i == 1) and C.TabSelected or C.Tab,
            TextSize = 8,
            Radius = 6,
        }
    )
    tab.Name = tabName:gsub("%s", "") .. "Tab"
    tabs[tabName] = tab
end

-- Small active-tab underline visible in the reference image.
local tabUnderline = Instance.new("Frame")
tabUnderline.Name = "ActiveTabUnderline"
tabUnderline.Position = UDim2.fromOffset(96, 44)
tabUnderline.Size = UDim2.fromOffset(112, 2)
tabUnderline.BackgroundColor3 = C.Line
tabUnderline.BorderSizePixel = 0
tabUnderline.Parent = main

local search = Instance.new("TextBox")
search.Name = "SearchFunctions"
search.Position = UDim2.fromOffset(455, 15)
search.Size = UDim2.fromOffset(95, 27)
search.BackgroundColor3 = C.Search
search.BorderSizePixel = 0
search.ClearTextOnFocus = false
search.Font = Enum.Font.Gotham
search.PlaceholderText = "Search functions..."
search.PlaceholderColor3 = Color3.fromRGB(225, 225, 228)
search.Text = ""
search.TextColor3 = Color3.fromRGB(35, 35, 38)
search.TextSize = 8
search.TextXAlignment = Enum.TextXAlignment.Center
search.Parent = main
addCorner(search, 6)

local close = button(
    main, "×", UDim2.fromOffset(557, 15), UDim2.fromOffset(22, 27),
    {Background = C.Close, TextColor = C.Muted, TextSize = 16, Radius = 6}
)
close.Name = "Close"
close.MouseButton1Click:Connect(function()
    screenGui.Enabled = false
end)

-- LEFT UPPER SECTION. In the reference, the farm panel is a separate card
-- below this section, with a visible dark gap between the two cards.
local left = Instance.new("Frame")
left.Name = "LeftColumn"
left.Position = UDim2.fromOffset(17, 56)
left.Size = UDim2.fromOffset(266, 177)
left.BackgroundColor3 = C.Section
left.BorderSizePixel = 0
left.Parent = main
addCorner(left, 6)

-- RIGHT SECTION.
local right = Instance.new("Frame")
right.Name = "RightColumn"
right.Position = UDim2.fromOffset(294, 56)
right.Size = UDim2.fromOffset(278, 265)
right.BackgroundColor3 = C.Section
right.BorderSizePixel = 0
right.ClipsDescendants = true
right.Parent = main
addCorner(right, 6)

label(left, "⚙ Kaitun Noel ⚙", UDim2.fromOffset(8, 5), UDim2.new(1, -16, 0, 22), 10, C.Muted, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
local leftRule = Instance.new("Frame")
leftRule.Position = UDim2.fromOffset(7, 32)
leftRule.Size = UDim2.new(1, -14, 0, 3)
leftRule.BackgroundColor3 = C.Line
leftRule.BorderSizePixel = 0
leftRule.Parent = left

local rightHeader = label(right, "⚙ Việc kaitun sẽ làm ⚙", UDim2.fromOffset(8, 5), UDim2.new(1, -16, 0, 22), 10, C.Muted, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
local rightRule = Instance.new("Frame")
rightRule.Position = UDim2.fromOffset(7, 32)
rightRule.Size = UDim2.new(1, -14, 0, 3)
rightRule.BackgroundColor3 = C.Line
rightRule.BorderSizePixel = 0
rightRule.Parent = right

-- Status card: exact two-line status block shown in the reference.
local status = Instance.new("Frame")
status.Name = "StatusCard"
status.Position = UDim2.fromOffset(7, 41)
status.Size = UDim2.new(1, -14, 0, 44)
status.BackgroundColor3 = C.Card
status.BorderSizePixel = 0
status.Parent = left
addCorner(status, 6)
label(status, "Trạng thái", UDim2.fromOffset(9, 3), UDim2.new(1, -18, 0, 12), 8, C.Text, Enum.Font.GothamSemibold)
label(status, "Kaitun: TẮT\nEvent Giáng sinh đang tắt.", UDim2.fromOffset(9, 16), UDim2.new(1, -18, 0, 25), 8, C.Text, Enum.Font.Gotham, Enum.TextXAlignment.Left, Enum.TextYAlignment.Top)

local function makeToggle(parent, name, initial, pos, size, titleText, subText)
    local row = Instance.new("Frame")
    row.Name = name .. "Row"
    row.Position = pos
    row.Size = size
    row.BackgroundColor3 = C.Card
    row.BorderSizePixel = 0
    row.Parent = parent
    addCorner(row, 6)

    label(
        row, titleText,
        UDim2.fromOffset(9, subText and 3 or 0),
        UDim2.new(1, -48, 0, subText and 13 or size.Y.Offset),
        8, C.Text, Enum.Font.GothamSemibold
    )
    if subText then
        label(row, subText, UDim2.fromOffset(9, 17), UDim2.new(1, -48, 0, 14), 7, C.Muted, Enum.Font.Gotham)
    end

    local toggle = Instance.new("TextButton")
    toggle.Name = "Toggle"
    toggle.AnchorPoint = Vector2.new(1, 0.5)
    toggle.Position = UDim2.new(1, -8, 0.5, 0)
    toggle.Size = UDim2.fromOffset(24, 24)
    toggle.BackgroundColor3 = initial and C.Blue or C.ToggleOff
    toggle.BorderSizePixel = 0
    toggle.Text = initial and "✓" or ""
    toggle.TextColor3 = Color3.fromRGB(8, 24, 40)
    toggle.TextSize = 17
    toggle.Font = Enum.Font.GothamBlack
    toggle.Parent = row
    addCorner(toggle, 50)

    local enabled = initial
    toggle.MouseButton1Click:Connect(function()
        enabled = not enabled
        toggle.BackgroundColor3 = enabled and C.Blue or C.ToggleOff
        toggle.Text = enabled and "✓" or ""
        configurationChanged:Fire(name, enabled)
    end)

    return row, function() return enabled end
end

makeToggle(
    left, "BatKaitunNoel", false,
    UDim2.fromOffset(7, 90), UDim2.new(1, -14, 0, 38),
    "BẬT KAITUN NOEL", "Tự bật mọi việc đã chọn bên dưới"
)
makeToggle(
    left, "TuSangSea3", false,
    UDim2.fromOffset(7, 133), UDim2.new(1, -14, 0, 38),
    "Tự sang Sea 3", "Cần đủ điều kiện qua Sea 3"
)

-- FARM CARD: separate sibling, aligned with the left column.
local farm = Instance.new("Frame")
farm.Name = "FarmSettings"
farm.Position = UDim2.fromOffset(17, 243)
farm.Size = UDim2.fromOffset(266, 78)
farm.BackgroundColor3 = C.Section
farm.BorderSizePixel = 0
farm.Parent = main
addCorner(farm, 6)

label(farm, "⚙ Cài đặt farm ⚙", UDim2.fromOffset(8, 9), UDim2.new(1, -16, 0, 20), 10, C.Muted, Enum.Font.GothamBold, Enum.TextXAlignment.Center)
local farmRule = Instance.new("Frame")
farmRule.Position = UDim2.fromOffset(7, 32)
farmRule.Size = UDim2.new(1, -14, 0, 3)
farmRule.BackgroundColor3 = C.Line
farmRule.BorderSizePixel = 0
farmRule.Parent = farm

local weaponRow = Instance.new("Frame")
weaponRow.Name = "WeaponRow"
weaponRow.Position = UDim2.fromOffset(7, 39)
weaponRow.Size = UDim2.new(1, -14, 0, 34)
weaponRow.BackgroundColor3 = C.Card
weaponRow.BorderSizePixel = 0
weaponRow.Parent = farm
addCorner(weaponRow, 6)

label(weaponRow, "Choose Weapon", UDim2.fromOffset(8, 3), UDim2.fromOffset(111, 28), 8, C.Text, Enum.Font.GothamSemibold)
local weaponButton = button(
    weaponRow, "Melee  ⌄", UDim2.fromOffset(126, 4), UDim2.new(1, -134, 0, 26),
    {Background = C.Dropdown, TextSize = 8, Radius = 6}
)
weaponButton.Name = "WeaponDropdown"

local weaponMenu = Instance.new("Frame")
weaponMenu.Name = "WeaponOptions"
weaponMenu.Visible = false
weaponMenu.Position = UDim2.new(0, 126, 0, 4)
weaponMenu.Size = UDim2.new(1, -134, 0, 90)
weaponMenu.BackgroundColor3 = C.Dropdown
weaponMenu.BorderSizePixel = 0
weaponMenu.ZIndex = 8
weaponMenu.Parent = weaponRow
addCorner(weaponMenu, 5)
addStroke(weaponMenu, C.Line, 1)

local selectedWeapon = "Melee"
for i, weapon in ipairs({"Melee", "Sword", "Fruit", "Gun"}) do
    local option = button(
        weaponMenu, weapon,
        UDim2.fromOffset(3, 3 + (i - 1) * 21),
        UDim2.new(1, -6, 0, 20),
        {Background = C.Tab, TextSize = 8, Radius = 3}
    )
    option.ZIndex = 9
    option.MouseButton1Click:Connect(function()
        selectedWeapon = weapon
        weaponButton.Text = weapon .. "  ⌄"
        weaponMenu.Visible = false
        configurationChanged:Fire("Weapon", selectedWeapon)
    end)
end
weaponButton.MouseButton1Click:Connect(function()
    weaponMenu.Visible = not weaponMenu.Visible
end)

-- RIGHT TASK LIST.
local taskScroll = Instance.new("ScrollingFrame")
taskScroll.Name = "TaskList"
taskScroll.Position = UDim2.fromOffset(7, 41)
taskScroll.Size = UDim2.new(1, -14, 1, -42)
taskScroll.BackgroundTransparency = 1
taskScroll.BorderSizePixel = 0
taskScroll.ScrollBarThickness = 4
taskScroll.ScrollBarImageColor3 = C.Line
taskScroll.CanvasSize = UDim2.fromOffset(0, 0)
taskScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
taskScroll.ScrollingDirection = Enum.ScrollingDirection.Y
taskScroll.Parent = right

local taskPadding = Instance.new("UIPadding")
taskPadding.PaddingBottom = UDim.new(0, 4)
taskPadding.PaddingRight = UDim.new(0, 3)
taskPadding.Parent = taskScroll

local taskLayout = Instance.new("UIListLayout")
taskLayout.Padding = UDim.new(0, 4)
taskLayout.SortOrder = Enum.SortOrder.LayoutOrder
taskLayout.Parent = taskScroll

local taskRows = {}
local taskStates = {}
local taskSets = {
    ["Kaitun Noel"] = {
        {"NhatQuaMoiGio", "Nhặt quà mỗi giờ", true},
        {"MoHolidayGift", "Mở Holiday Gift", true},
        {"CatHolidayGift", "Cất Holiday Gift (ưu tiên hòm mở)", false},
        {"GiaoQuaOngKhoi", "Giao quà ống khói", true},
        {"DoiStocking", "Đổi Stocking lấy lượt giao", true},
        {"SinhHopQua", "Sinh hộp quà", true},
        {"NhatTatNoel", "Nhặt tất Noel", false},
        {"NhanThuongEvent", "Nhận thưởng sự kiện", false},
    },
    ["Noel Event"] = {
        {"EventGift", "Nhặt quà sự kiện", true},
        {"EventStocking", "Thu thập Stocking", true},
        {"EventDelivery", "Giao quà ống khói", true},
        {"EventHolidayGift", "Mở Holiday Gift", true},
        {"EventReward", "Nhận thưởng Noel", false},
        {"EventAutoClaim", "Tự nhận phần thưởng", false},
    },
    ["Server Status"] = {
        {"ShowPlayerCount", "Hiển thị số người chơi", true},
        {"ShowServerRegion", "Hiển thị khu vực server", true},
        {"ShowPing", "Hiển thị ping", true},
        {"NotifyServerHop", "Thông báo khi đổi server", false},
    },
}

local function clearTaskRows()
    for _, row in ipairs(taskRows) do
        row:Destroy()
    end
    table.clear(taskRows)
    table.clear(taskStates)
end

local function makeTaskRow(data, order)
    local key, titleText, initial = data[1], data[2], data[3]
    local row = Instance.new("Frame")
    row.Name = key .. "Row"
    row.LayoutOrder = order
    row.Size = UDim2.new(1, -2, 0, 36)
    row.BackgroundColor3 = C.Card
    row.BorderSizePixel = 0
    row.Parent = taskScroll
    addCorner(row, 6)

    label(row, titleText, UDim2.fromOffset(9, 0), UDim2.new(1, -48, 1, 0), 8, C.Text, Enum.Font.GothamSemibold)

    local toggle = Instance.new("TextButton")
    toggle.Name = "Toggle"
    toggle.AnchorPoint = Vector2.new(1, 0.5)
    toggle.Position = UDim2.new(1, -8, 0.5, 0)
    toggle.Size = UDim2.fromOffset(24, 24)
    toggle.BackgroundColor3 = initial and C.Blue or C.ToggleOff
    toggle.BorderSizePixel = 0
    toggle.Text = initial and "✓" or ""
    toggle.TextColor3 = Color3.fromRGB(8, 24, 40)
    toggle.TextSize = 17
    toggle.Font = Enum.Font.GothamBlack
    toggle.Parent = row
    addCorner(toggle, 50)

    taskStates[key] = initial
    toggle.MouseButton1Click:Connect(function()
        taskStates[key] = not taskStates[key]
        local enabled = taskStates[key]
        toggle.BackgroundColor3 = enabled and C.Blue or C.ToggleOff
        toggle.Text = enabled and "✓" or ""
        configurationChanged:Fire(key, enabled)
    end)

    table.insert(taskRows, row)
end

local function refreshTasks()
    clearTaskRows()
    for index, data in ipairs(taskSets[activeTab] or taskSets["Kaitun Noel"]) do
        makeTaskRow(data, index)
    end
    taskScroll.CanvasPosition = Vector2.new(0, 0)

    if activeTab == "Kaitun Noel" then
        rightHeader.Text = "⚙ Việc kaitun sẽ làm ⚙"
    elseif activeTab == "Noel Event" then
        rightHeader.Text = "⚙ Noel Event ⚙"
    else
        rightHeader.Text = "⚙ Server Status ⚙"
    end
end

local function applySearch()
    local query = string.lower(search.Text)
    for _, row in ipairs(taskRows) do
        local textLabel = row:FindFirstChildWhichIsA("TextLabel")
        local matched = query == "" or (textLabel and string.find(string.lower(textLabel.Text), query, 1, true) ~= nil)
        row.Visible = matched
    end
end

search:GetPropertyChangedSignal("Text"):Connect(applySearch)

for tabName, tab in pairs(tabs) do
    tab.MouseButton1Click:Connect(function()
        activeTab = tabName
        for name, other in pairs(tabs) do
            other.BackgroundColor3 = (name == activeTab) and C.TabSelected or C.Tab
        end
        local selectedIndex = table.find(tabNames, activeTab) or 1
        TweenService:Create(
            tabUnderline,
            TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {Position = UDim2.fromOffset(tabX[selectedIndex], 44)}
        ):Play()
        refreshTasks()
        applySearch()
    end)
end

refreshTasks()

-- Drag using the blank header strip, without interfering with tab/search clicks.
local dragging = false
local dragInput
local dragStart
local startPosition

main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        local localPos = input.Position - main.AbsolutePosition
        local overHeaderBlank = localPos.Y <= 48
            and localPos.X < 90
            and localPos.X > 4
        if overHeaderBlank then
            dragging = true
            dragStart = input.Position
            startPosition = outer.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end
end)

main.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        outer.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.RightShift then
        screenGui.Enabled = not screenGui.Enabled
    end
end)
